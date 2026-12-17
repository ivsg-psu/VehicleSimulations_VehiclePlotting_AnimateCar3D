%% script_demo_AnimateCar3D_confederate
% Demo: a confederate with branches, and the ego vehicle's responses. A
% confederate van may stop, cross the road, or turn onto it; the ego
% answers each with its own response (carry on, brake hard, or slow and
% move left). All six futures play at once, each pair in one color. It
% shows the full pipeline underneath the examples: scene list and motions
% -> object catalog -> selector (with display criteria) -> scene player.
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_confederate
% To open it at a chosen panel (as the explanation file may ask), set
% demoStartPanel first (panel 4 is the animation after the splits):
%       demoStartPanel = 4; script_demo_AnimateCar3D_confederate
%
% It shows its work as panels in one figure, played by
% fcn_AnimateCar3D_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. Each animation step is 0.1 s of the scene. It may play slower
% than real time: after the splits a step takes about 0.2 to 0.35 s to
% draw (measured in a hidden run).
% It prints one line to the Command Window while it loads the meshes. It
% ends when the reader presses Close (or q, or Escape) or closes the
% figure.
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 5 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.0 (2026-12-16)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Step 5 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 5, for the demo menu
%   % (template v1.4 migration, W001). What it draws is unchanged. It
%   % loads its own meshes; files are found from the repo root, not the
%   % current folder; GIF saving is off by default (flagSaveGifs)
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The cars are the demo car from fcn_AnimateCar3D_fillDemoMeshIDs (the
%   % 2009 Honda Fit Sport) instead of the 2013 Prius (W016, D018)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Demo script v2.0 (template v1.6, AnimateCar3D D023, D024): the demo
%   % is a list of panels played by fcn_AnimateCar3D_demoPanels: a goal
%   % panel (every path from above, each pair in its color), a setup panel
%   % (the scene list, catalog and criteria, and the scene at 0 s), the
%   % animation in two panels (before the splits; after them), a panel of
%   % the gaps between each ego response and the van maneuver it answers,
%   % and a summary panel (the speeds). The narration states a claim per
%   % panel; the numbers in the claims are computed from the motions.
% - The animation panels keep their axes (KeepAxes): the scene is set up
%   % when a panel is entered, and each step runs the selector and moves
%   % the vehicles, so the reader can step back and forward or jump (the
%   % selector's memory after each frame is kept, so a jump gives the same
%   % picture as playing forward). Events (brake lights, a stop, steering,
%   % the crossing van in the ego's lane) are Marks on the progress bar.
% - The motions, scene list and criteria are unchanged. The panels'
%   % camera stands farther back, behind and to the left of the ego, so
%   % the wide, short plot box holds every path (the old camera left the
%   % ego's start out of view there); the GIF keeps the old camera. The
%   % animation's steps are 0.1 s apart (the GIF's frames); the GIF is
%   % still made from 0.05 s steps, every second one saved, as before
% - GIF saving (flagSaveGifs) plays the old animation once, into its own
%   % figure, before the panels; the catalog is no longer drawn from above
%   % in a second figure (the goal panel shows the paths instead)
% - Checked again: a vehicle counts as stopped from the first pose it no
%   % longer moves from (ego_brake at 4.7 s, not 4.65 s, when it still
%   % crept at 0.1 m/s); the narration no longer says the animation plays
%   % at real time (a step after the splits takes 0.2 to 0.35 s to draw)

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell in the narrated, assertion-evidence style: one figure, titled
%   % with the menu option (W002) (done 2026_12_17)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - ego_swerve's lane change is a curvature over time while its speed
%   % falls, so it does not end straight: it ends heading 2 degrees left,
%   % still drifting (4.4 m left of its start at 9 s, the left lane's
%   % center is 3.6 m). Doing the lane change at a steady 8 m/s (from 4.4 s)
%   % would end it straight in the lane's center; the README's GIF would
%   % then need remaking


%% Settings for this demo
secondsPerStill = 6;     % how long each still panel shows while playing

% Save the animation as a GIF in the Images folder? (true rewrites the
% README's committed GIF; it plays the animation once, into its own
% figure, before the panels)
flagSaveGifs = false;
% (a script that remakes all the README's GIFs turns saving on by setting
% the environment variable MATLABFLAG_ANIMATECAR3D_SAVE_GIFS to '1')
if strcmp(getenv('MATLABFLAG_ANIMATECAR3D_SAVE_GIFS'), '1')
    flagSaveGifs = true;
end

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AnimateCar3D_demoPanels','file') || ~exist('fcn_AnimateCar3D_playScene','file') ...
        || ~exist('fcn_AnimateCar3D_selectObjects','file') || ~exist('fcn_AnimateCar3D_buildCatalog','file') ...
        || ~exist('fcn_AnimateCar3D_loadSceneList','file') || ~exist('fcn_AnimateCar3D_fillDisplayCriteria','file') ...
        || ~exist('fcn_CarMesh3D_plotVehicle','file')
    error('Run script_demo_AnimateCar3D first, from the repo root: it installs CarMesh3D and puts this repo''s folders on the path.');
end
repoRoot = fileparts(fileparts(mfilename('fullpath')));   % this script is in <repo>/DemoScripts

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
    demoLabel = sprintf('Demo %s', demoMenuChoice);
    clear demoMenuChoice
else
    demoLabel = 'Demo';
end
goalText = sprintf('%s: a confederate with branches, and the ego''s responses', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
fprintf(1, 'Loading the meshes and building the catalog (about 5 s)...\n');

% The vehicle meshes, with their detail levels
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
carID = demoMeshIDs.Car;
vanID = demoMeshIDs.Van;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, vanID, 'box'}, FigNum=-1);
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;
vanSpec = meshSet.(matlab.lang.makeValidName(vanID)).Full.VehicleSpec;

% The motions (simple kinematics: speed and curvature over time). A
% confederate van comes toward the ego's road, square to it. At 2.5 s it
% splits into three possible maneuvers: (1) it stops, (2) it crosses the
% road, (3) it turns right onto the road, ahead of the ego. At 3 s the ego
% splits into three responses: (1) carry on, (2) brake hard, (3) slow and
% change lanes to the left.
dt = 0.05;
egoMotion  = fcn_INTERNAL_integrateMotion('ego', (0:dt:3)', [0 0 0], 0, @(t) 10+0*t, @(t) 0*t, carSpec);
egoEnd = [egoMotion.Pose(end,:), egoMotion.WheelSpin(end,1)];
responseTime = (3:dt:9)';
laneChange = @(t) (t>=3.3 & t<=5.3) .* (2*pi*3.6/(9*2)^2) .* sin(2*pi*(t-3.3)/2);
egoResponses = [ ...
    fcn_INTERNAL_integrateMotion('ego_carryOn', responseTime, egoEnd(1:3), egoEnd(4), @(t) 10+0*t, @(t) 0*t, carSpec); ...
    fcn_INTERNAL_integrateMotion('ego_brake',   responseTime, egoEnd(1:3), egoEnd(4), @(t) max(0, 10-6*(t-3)), @(t) 0*t, carSpec); ...
    fcn_INTERNAL_integrateMotion('ego_swerve',  responseTime, egoEnd(1:3), egoEnd(4), @(t) max(8, 10-1.5*(t-3)), laneChange, carSpec)];
vanMotion = fcn_INTERNAL_integrateMotion('van', (0:dt:2.5)', [70 -45 pi/2], 0, @(t) 8+0*t, @(t) 0*t, vanSpec);
vanEnd = [vanMotion.Pose(end,:), vanMotion.WheelSpin(end,1)];
maneuverTime = (2.5:dt:9)';
rightTurn = @(t) -(1/10) * (t >= 2.5+15/8 & t < 2.5+15/8+(pi*10/2)/8);
vanManeuvers = [ ...
    fcn_INTERNAL_integrateMotion('van_stops',   maneuverTime, vanEnd(1:3), vanEnd(4), @(t) max(0, 8-5*(t-2.5)), @(t) 0*t, vanSpec); ...
    fcn_INTERNAL_integrateMotion('van_crosses', maneuverTime, vanEnd(1:3), vanEnd(4), @(t) 8+0*t, @(t) 0*t, vanSpec); ...
    fcn_INTERNAL_integrateMotion('van_turns',   maneuverTime, vanEnd(1:3), vanEnd(4), @(t) 8+0*t, rightTurn, vanSpec)];
motions = [egoMotion; egoResponses; vanMotion; vanManeuvers];

% The scene list (in memory here; it could equally be a CSV file read
% with fcn_AnimateCar3D_loadSceneList). Each ego response is linked
% (respondsTo) to the van maneuver it answers; each pair shares a color.
pairColors = [0.20 0.65 0.25; 0.95 0.55 0.10; 0.55 0.30 0.80];   % green, orange, purple
sceneRows = struct('instance', {'ego','ego_carryOn','ego_brake','ego_swerve','van','van_stops','van_crosses','van_turns'}, ...
    'role', {'ego','ego','ego','ego','confederate','confederate','confederate','confederate'}, ...
    'meshID', {carID, carID, carID, carID, vanID, vanID, vanID, vanID}, ...
    'branchOf', {'','ego','ego','ego','','van','van','van'}, 'branchID', {0,1,2,3,0,1,2,3}, ...
    'respondsTo', {'','van_stops','van_crosses','van_turns','','','',''}, ...
    'color', {[],pairColors(1,:),pairColors(2,:),pairColors(3,:),[],pairColors(1,:),pairColors(2,:),pairColors(3,:)});
sceneList = fcn_AnimateCar3D_loadSceneList(sceneRows);

% The catalog, with the cube grid as the static scene
staticScene = fcn_AnimateCar3D_loadStaticScene(fullfile(repoRoot,'Data','staticScene_cubeGrid.csv'));
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=motions, StaticScene=staticScene, FigNum=-1);

% Display criteria: the camera's view (the default), out to 250 m; each
% object's detail is set by its size on screen. Confederates are drawn
% in full, like the ego. Path lines are on by default: each branch's
% trail, in its color, from the split point (and each parent's, up to it).
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=250, ...
    FixedTiers={'ego','near'; 'confederate','near'}, BranchAlpha=0.55);

% Everything the panels draw, in one structure. The animation's frames
% are 0.1 s apart (the GIF's frames); the ego's and the van's family names
% and the pairs, in pair order (green, orange, purple)
sceneData.MeshSet = meshSet;
sceneData.Catalog = catalog;
sceneData.Criteria = criteria;
sceneData.Motions = motions;
sceneData.PairColors = pairColors;
sceneData.FrameTimes = (0:0.1:9)';
sceneData.Dt = dt;
sceneData.GroundExtent = [-60 200 -80 80];
sceneData.RoadEdgesY = [-1.8 5.4];
% The camera stands still. In the panels it stands higher and farther
% back than the old one, behind and to the left of the ego's start, so
% the panels' plot box (wide and short) holds every path, the ego's start
% and the van's included. The GIF keeps the old camera (an 800 x 450
% figure).
sceneData.Camera = struct('Position', [-10 40 70], 'Target', [52 -8 0], 'ViewAngle', 28);
sceneData.GifCamera = struct('Position', [42 34 21], 'Target', [70 -10 0], 'ViewAngle', 44);
sceneData.EgoBranches = {'ego_carryOn','ego_brake','ego_swerve'};
sceneData.VanBranches = {'van_stops','van_crosses','van_turns'};
sceneData.Speeds = fcn_INTERNAL_speeds(motions);
sceneData.Events = fcn_INTERNAL_findEvents(motions, sceneData.FrameTimes, sceneData.RoadEdgesY);

% The gaps: the distance between each ego response and each van maneuver
% (rear axle to rear axle) from the ego's split to the end
gapTimes = (3:dt:9)';
numPairs = numel(sceneData.EgoBranches);
gapDistances = zeros(numel(gapTimes), numPairs, numPairs);   % time x ego response x van maneuver
for ith_ego = 1:numPairs
    egoXY = fcn_INTERNAL_positionAt(motions, sceneData.EgoBranches{ith_ego}, gapTimes);
    for ith_van = 1:numPairs
        vanXY = fcn_INTERNAL_positionAt(motions, sceneData.VanBranches{ith_van}, gapTimes);
        gapDistances(:, ith_ego, ith_van) = hypot(egoXY(:,1) - vanXY(:,1), egoXY(:,2) - vanXY(:,2));
    end
end
closestGaps = squeeze(min(gapDistances, [], 1));             % ego response x van maneuver
sceneData.GapTimes = gapTimes;
sceneData.GapDistances = gapDistances;
pairedClosest = diag(closestGaps);
carryOnCrossesClosest = closestGaps(1, 2);

% Numbers for the claims, from the motions
vanStopsTime = fcn_INTERNAL_eventTime(sceneData.Events, 'van_stops: stopped');
egoBrakeStopTime = fcn_INTERNAL_eventTime(sceneData.Events, 'ego_brake: stopped');
egoBrakeEnd = motions(strcmp({motions.Instance}, 'ego_brake')).Pose(end, 1:2);
swerveEnd = motions(strcmp({motions.Instance}, 'ego_swerve')).Pose(end, 1:2);
turnsEnd = motions(strcmp({motions.Instance}, 'van_turns')).Pose(end, 1:2);
crossesX = motions(strcmp({motions.Instance}, 'van_crosses')).Pose(1, 1);

% The GIF for the README (only when asked for): the animation played once
% in its own figure, as before the panels came in
if flagSaveGifs
    fprintf(1, 'Saving the animation as a GIF in Images (about 30 s)...\n');
    gifFile = fullfile(repoRoot, 'Images', 'confederate_branchesAndResponses.gif');
    fcn_INTERNAL_saveGif(sceneData, gifFile);
end

%% The panels
% A goal panel (every path from above), a setup panel (the scene at 0 s),
% the animation in two panels (before the splits, then after them; one
% step per frame, KeepAxes so each step only moves the vehicles), a panel
% of the gaps, and a summary panel (the speeds).
frameTimes = sceneData.FrameTimes;
framesBefore = find(frameTimes < 2.5 - 1e-9);               % 0 to 2.4 s
framesAfter = find(frameTimes >= 2.5 - 1e-9);               % 2.5 to 9 s
eventFrames = unique([sceneData.Events.Frame]);
marksAfter = eventFrames(eventFrames >= framesAfter(1)) - framesAfter(1) + 1;
selectLine = ['[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, SelectorState=selectorState, Camera=demoAxes, MeshSet=meshSet);' ...
    '   playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);'];

panels = fcn_INTERNAL_makePanel({ ...
    'Goal: show that one scene can play several futures at once: a confederate van that may stop, cross the road, or turn onto it, and an ego that answers each with its own response.'; ...
    'From above: the ego''s path before it splits (dark gray) and the van''s (red); then each van maneuver (dashed) and the ego response that answers it (solid), each pair in one color.'; ...
    'The animation (panels 3 and 4) shows 9 s of the scene, one step per 0.1 s; the blue marks on the progress bar are events (brake lights, a stop, steering) a click lands on.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawTopView(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Setup: the eight objects are eight rows of one scene list: branchOf names each branch''s parent, and respondsTo pairs each ego response with the van maneuver it answers.'; ...
    'sceneList = fcn_AnimateCar3D_loadSceneList(sceneRows);   catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=motions, StaticScene=staticScene);'; ...
    'The van is drawn in full like the ego (FixedTiers); every car is a 2009 Honda Fit Sport, the van a 2014 Ford Transit Connect. Here, the scene at 0 s.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSceneStep(demoAxes, sceneData, 1, false), [], true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Until 2.5 s there is one future: the ego drives along the road at 10 m/s while the van (tinted red: the confederate) comes toward the road, square to it, at 8 m/s.'; ...
    'Each step, the selector picks what to draw and how finely, and the player moves it: the scene is set up once, and the camera stands still.'; ...
    selectLine}, ...
    numel(framesBefore), 0.1, @(demoAxes, stepIndex) fcn_INTERNAL_drawSceneStep(demoAxes, sceneData, framesBefore(stepIndex)), [], true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'From 2.5 s the van plays all three of its maneuvers at once (stop, cross, turn right onto the road), and from 3 s the ego plays its three responses (carry on, brake hard, slow and move left).'; ...
    'Pairs share a color: green van_stops and ego_carryOn, orange van_crosses and ego_brake, purple van_turns and ego_swerve; branches are see-through, with trails.'; ...
    'Speeds below: green / orange / purple. Brake lights are on while a speed falls.'}, ...
    numel(framesAfter), 0.1, @(demoAxes, stepIndex) fcn_INTERNAL_drawSceneStep(demoAxes, sceneData, framesAfter(stepIndex)), ...
    marksAfter, true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('Each ego response keeps at least %.0f m (rear axle to rear axle) from the van maneuver it answers; carrying on regardless would come within %.1f m of the crossing van.', ...
    floor(min(pairedClosest)), carryOnCrossesClosest); ...
    'The distance from each ego response to its paired van maneuver over time (solid, in the pair''s color), and from carrying on to the crossing van (dashed gray).'; ...
    sprintf('Braking (orange) stops at x = %.1f m, %.0f m before the van''s crossing line; moving left (purple) ends %.0f m behind the turned van, one lane to its left.', ...
    egoBrakeEnd(1), crossesX - egoBrakeEnd(1), turnsEnd(1) - swerveEnd(1))}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawGaps(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Summary: one scene list, one catalog, and one selector-and-player loop showed three van maneuvers and three ego responses side by side, each pair in its own color.'; ...
    sprintf(['Notice the speeds: the van stops by %.1f s (green) or holds 8 m/s; the ego carries on at 10 m/s (green), brakes to a stop by %.1f s (orange), ' ...
    'or slows to 8 m/s while it moves left (purple).'], vanStopsTime, egoBrakeStopTime); ...
    ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSpeeds(demoAxes, sceneData));

%% Play the panels
fcn_AnimateCar3D_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnimateCar3D_confederate', StartPanel=startPanel);


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_integrateMotion
function motion = fcn_INTERNAL_integrateMotion(instanceName, timeSteps, startPose, startSpin, speedFunction, curvatureFunction, vehicleSpec)
% A simple kinematic motion: the rear axle follows speed(t) and
% curvature(t) from startPose; tires roll without slipping; the front
% tires steer by Ackermann; brake lights are on while slowing
timeSteps = timeSteps(:);
speed = speedFunction(timeSteps);
curvature = curvatureFunction(timeSteps);
stepDistance = [0; (speed(2:end)+speed(1:end-1))/2 .* diff(timeSteps)];
yaw = startPose(3) + cumsum(stepDistance .* [curvature(1); (curvature(2:end)+curvature(1:end-1))/2]);
meanYaw = [yaw(1); (yaw(2:end)+yaw(1:end-1))/2];
x = startPose(1) + cumsum(stepDistance.*cos(meanYaw));
y = startPose(2) + cumsum(stepDistance.*sin(meanYaw));
wheelSpin = startSpin + repmat(cumsum(stepDistance)/(vehicleSpec.TireDiameter/2), 1, 4);
steerAngle = fcn_CarMesh3D_calcAckermannSteering(atan(vehicleSpec.Wheelbase*curvature), vehicleSpec.Wheelbase, ...
    vehicleSpec.TrackFront, FigNum=-1);
flagBraking = [diff(speed); 0] < -1e-6;
signals = repmat(struct('LowBeam',true, 'TurnLeft',false, 'TurnRight',false, 'Running',false, ...
    'Tail',true, 'Brake',false, 'Backup',false), numel(timeSteps), 1);
[signals(flagBraking).Brake] = deal(true);
motion = struct('Instance',instanceName, 'Time',timeSteps, 'Pose',[x y yaw], 'WheelSpin',wheelSpin, ...
    'SteerAngle',steerAngle, 'Signals',signals);
end % Ends fcn_INTERNAL_integrateMotion

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction, markSteps, flagKeepAxes)
% One panel, with the fields fcn_AnimateCar3D_demoPanels reads. markSteps
% (optional) lists the steps worth jumping to ([] for none); flagKeepAxes
% (optional) is true for a panel whose drawing function keeps its scene
% from step to step and only moves it (a 3D scene), false otherwise.
if nargin < 5
    markSteps = [];
end
if nargin < 6
    flagKeepAxes = false;
end
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
panel.Marks = markSteps;
panel.KeepAxes = flagKeepAxes;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawSceneStep
function stepLines = fcn_INTERNAL_drawSceneStep(demoAxes, sceneData, frameIndex, flagStepLine)
% A 3D panel's drawing function: draws frame frameIndex of the animation
% into demoAxes, and returns one narration line (the time, the speeds, and
% any event just past), or none if flagStepLine (optional, default true)
% is false.
%
% The scene's state (the player's state and a hidden anchor line) is kept
% in the axes (application data 'demoScene'). When the axes is fresh (the
% navigator cleared it on entering the panel, so the anchor is gone), the
% old player is cleaned up and the scene (ground, road edges, camera) is
% set up again. Then the selector picks the objects at this frame's time
% and the player moves them, forward, back or a jump.
%
% The selector remembers each object's tier and level from the frame
% before (so they do not flicker). So that any frame matches playing
% forward, its state after each frame, in order from frame 1, is kept
% (application data 'demoSceneHistory'), and a jump past the frames
% played so far first runs the selector, without drawing, over the frames
% skipped. (The camera never moves here, so this memory stays good when
% the scene is set up again.)
stored = getappdata(demoAxes, 'demoScene');
if isempty(stored) || ~isgraphics(stored.Anchor)
    fcn_INTERNAL_releaseScene(demoAxes);
    stored = fcn_INTERNAL_startScene(demoAxes, sceneData);
    % When the figure closes, the player's hidden scratch figure goes too
    set(demoAxes, 'DeleteFcn', @(axesHandle, ~) fcn_INTERNAL_releaseScene(axesHandle));
end
catalog = sceneData.Catalog;
frameTimes = sceneData.FrameTimes;

% The selector's memory just before this frame, as forward play leaves it
history = getappdata(demoAxes, 'demoSceneHistory');
if isempty(history)
    history = {};
end
for ith_skipped = (numel(history)+1):(frameIndex-1)
    if ith_skipped == 1
        skippedState = [];
    else
        skippedState = history{ith_skipped-1};
    end
    [~, history{ith_skipped}] = fcn_AnimateCar3D_selectObjects(catalog, frameTimes(ith_skipped), sceneData.Criteria, ...
        SelectorState=skippedState, Camera=demoAxes, MeshSet=sceneData.MeshSet);
end
if frameIndex == 1
    selectorState = [];
else
    selectorState = history{frameIndex-1};
end

% The selector, then the player
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, frameTimes(frameIndex), sceneData.Criteria, ...
    SelectorState=selectorState, Camera=demoAxes, MeshSet=sceneData.MeshSet);
if numel(history) < frameIndex
    history{frameIndex} = selectorState;
end
if isempty(stored.PlayerState)
    % (a new player draws into its figure's current axes: make that ours)
    demoFigure = ancestor(demoAxes, 'figure');
    set(groot, 'CurrentFigure', demoFigure);
    set(demoFigure, 'CurrentAxes', demoAxes);
end
stored.PlayerState = fcn_AnimateCar3D_playScene(displayList, sceneData.MeshSet, PlayerState=stored.PlayerState, FigNum=-1);
setappdata(demoAxes, 'demoScene', stored);
setappdata(demoAxes, 'demoSceneHistory', history);

if nargin < 4 || flagStepLine
    stepLines = {fcn_INTERNAL_stepText(sceneData, frameTimes(frameIndex))};
else
    stepLines = {};
end
end % Ends fcn_INTERNAL_drawSceneStep

%% fcn_INTERNAL_startScene
function stored = fcn_INTERNAL_startScene(demoAxes, sceneData)
% Sets up the 3D scene in demoAxes, as the old animation's figure did: the
% ground with grid lines, the road's two edges, and the camera. Nothing
% outside the axes changes (the figure keeps its color). Returns the state
% kept in the axes: a hidden anchor line (if it is gone, the axes was
% cleared) and an empty player state.
demoFigure = ancestor(demoAxes, 'figure');
delete(allchild(demoAxes));
set(demoAxes, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
    'CameraViewAngleMode','auto', 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'), ...
    'Color',get(groot,'DefaultAxesColor'));
% (fcn_CarMesh3D_plotScene draws into the figure's current axes)
set(groot, 'CurrentFigure', demoFigure);
set(demoFigure, 'CurrentAxes', demoAxes);
figureColor = get(demoFigure, 'Color');
fcn_CarMesh3D_plotScene(GroundExtent=sceneData.GroundExtent, GridSpacing=10, FigNum=-1);
set(demoFigure, 'Color', figureColor);
axis(demoAxes, 'off');
for ith_edge = 1:numel(sceneData.RoadEdgesY)
    line(demoAxes, sceneData.GroundExtent(1:2), sceneData.RoadEdgesY(ith_edge)*[1 1], [0.02 0.02], ...
        'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
end
set(demoAxes, 'CameraPosition', sceneData.Camera.Position, 'CameraTarget', sceneData.Camera.Target, ...
    'CameraViewAngle', sceneData.Camera.ViewAngle, 'Projection', 'perspective');
% A hidden marker: if it is gone, the axes was cleared. (No points, so it
% never shows or changes the limits.)
stored.Anchor = line(demoAxes, NaN, NaN, NaN, 'Visible', 'off', 'Tag', 'AnimateCar3D confederate anchor');
fcn_INTERNAL_drawTextMask(demoAxes);
stored.PlayerState = [];
stored.MeshSet = sceneData.MeshSet;
end % Ends fcn_INTERNAL_startScene

%% fcn_INTERNAL_drawTextMask
function fcn_INTERNAL_drawTextMask(demoAxes)
% A band of the figure's color over the 3D scene, from the top of the
% plot to the top of the figure. The ground seen from a camera above it
% spills past the top of the plot box, under the goal and narration text
% at the top of the figure; the band keeps that text on a plain
% background. It is an axes (Tag 'confederate textMask', no ticks, clicks
% pass through) above the scene's axes; the text boxes stay above it. A
% still panel deletes it (fcn_INTERNAL_resetTo2D).
demoFigure = ancestor(demoAxes, 'figure');
maskAxes = findall(demoFigure, 'Type', 'axes', 'Tag', 'confederate textMask');
if isempty(maskAxes)
    axesPosition = get(demoAxes, 'Position');           % normalized
    plotTop = axesPosition(2) + axesPosition(4);
    maskAxes = axes(demoFigure, 'Units', 'normalized', 'Position', [0 plotTop 1 1 - plotTop], ...
        'Color', get(demoFigure, 'Color'), 'XTick', [], 'YTick', [], 'XColor', 'none', 'YColor', 'none', 'Box', 'off', ...
        'Tag', 'confederate textMask', 'HitTest', 'off', 'PickableParts', 'none', 'HandleVisibility', 'off');
end
uistack(maskAxes, 'top');
% (the scene's axes stay the figure's current axes)
set(demoFigure, 'CurrentAxes', demoAxes);
end % Ends fcn_INTERNAL_drawTextMask

%% fcn_INTERNAL_releaseScene
function fcn_INTERNAL_releaseScene(demoAxes)
% Cleans up the scene kept in the axes, if any: the scene player's
% graphics and its hidden scratch figure, and the state itself. Called
% before a scene is set up again, by still panels (whose axes no longer
% hold a scene), and when the axes is deleted (the figure closed).
if ~isgraphics(demoAxes) || ~isappdata(demoAxes, 'demoScene')
    return
end
stored = getappdata(demoAxes, 'demoScene');
rmappdata(demoAxes, 'demoScene');
if ~isempty(stored.PlayerState)
    fcn_AnimateCar3D_playScene([], stored.MeshSet, PlayerState=stored.PlayerState, Action='clear', FigNum=-1);
end
if isgraphics(stored.Anchor)
    delete(stored.Anchor);
end
end % Ends fcn_INTERNAL_releaseScene

%% fcn_INTERNAL_resetTo2D
function fcn_INTERNAL_resetTo2D(demoAxes)
% A still panel after a 3D panel: cleans up the scene, and puts the axes'
% camera, projection, aspect and limits back to automatic, seen from
% above, so nothing of the 3D view carries over into a 2D plot; and
% deletes the band over the narration (fcn_INTERNAL_drawTextMask)
fcn_INTERNAL_releaseScene(demoAxes);
delete(findall(ancestor(demoAxes, 'figure'), 'Type', 'axes', 'Tag', 'confederate textMask'));
set(demoAxes, 'Projection','orthographic', 'CameraPositionMode','auto', 'CameraTargetMode','auto', ...
    'CameraUpVectorMode','auto', 'CameraViewAngleMode','auto', 'DataAspectRatioMode','auto', ...
    'PlotBoxAspectRatioMode','auto', 'XLimMode','auto', 'YLimMode','auto', 'ZLimMode','auto', ...
    'Visible','on', 'Color',get(groot,'DefaultAxesColor'), 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'));
view(demoAxes, 2);
end % Ends fcn_INTERNAL_resetTo2D

%% fcn_INTERNAL_stepText
function stepText = fcn_INTERNAL_stepText(sceneData, thisTime)
% One short line for an animation step: the time, the ego's speed (or its
% three responses' speeds, in pair order), the van's likewise, and any
% event in the last second (so a reader stepping one frame at a time
% still sees it; events here come close together, so a longer window
% would list too many at once)
stepText = sprintf('t = %.1f s;  ego %s;  van %s', thisTime, ...
    fcn_INTERNAL_familySpeeds(sceneData.Speeds, 'ego', sceneData.EgoBranches, thisTime), ...
    fcn_INTERNAL_familySpeeds(sceneData.Speeds, 'van', sceneData.VanBranches, thisTime));
events = sceneData.Events;
for ith_event = 1:numel(events)
    if thisTime >= events(ith_event).Time - 1e-9 && thisTime < events(ith_event).Time + 1 - 1e-9
        stepText = sprintf('%s;  %s', stepText, events(ith_event).Text);
    end
end
end % Ends fcn_INTERNAL_stepText

%% fcn_INTERNAL_familySpeeds
function speedText = fcn_INTERNAL_familySpeeds(speeds, parentName, branchNames, thisTime)
% The speed of a parent at this time, or, once its branches exist, the
% branches' speeds separated by slashes: '10.0 m/s' or '10.0 / 3.1 / 8.6 m/s'
parentIndex = find(strcmp({speeds.Instance}, parentName), 1);
if thisTime <= speeds(parentIndex).Time(end) - 1e-9
    speedText = sprintf('%.1f m/s', fcn_INTERNAL_speedAt(speeds(parentIndex), thisTime));
    return
end
branchSpeeds = zeros(1, numel(branchNames));
for ith_branch = 1:numel(branchNames)
    branchSpeeds(ith_branch) = fcn_INTERNAL_speedAt(speeds(strcmp({speeds.Instance}, branchNames{ith_branch})), thisTime);
end
speedText = [sprintf('%.1f / ', branchSpeeds(1:end-1)) sprintf('%.1f m/s', branchSpeeds(end))];
end % Ends fcn_INTERNAL_familySpeeds

%% fcn_INTERNAL_speedAt
function speedNow = fcn_INTERNAL_speedAt(speed, thisTime)
% The speed over the step between two poses that holds this time (the
% last step's speed at the end)
stepIndex = find(speed.Time >= thisTime - 1e-9, 1);
if isempty(stepIndex)
    stepIndex = numel(speed.Time);
end
speedNow = speed.Speed(stepIndex);
end % Ends fcn_INTERNAL_speedAt

%% fcn_INTERNAL_speeds
function speeds = fcn_INTERNAL_speeds(motions)
% Each object's speed over time, from its path: the distance between
% poses over the time between them (m/s), one structure per object. Each
% speed holds from StartTime to Time (the two poses it comes from).
speeds = struct('Instance', {}, 'StartTime', {}, 'Time', {}, 'Speed', {});
for ith_motion = 1:numel(motions)
    motion = motions(ith_motion);
    pathStepLengths = hypot(diff(motion.Pose(:,1)), diff(motion.Pose(:,2)));
    speeds(ith_motion).Instance = motion.Instance;
    speeds(ith_motion).StartTime = motion.Time(1:end-1);
    speeds(ith_motion).Time = motion.Time(2:end);
    speeds(ith_motion).Speed = pathStepLengths./diff(motion.Time);
end
end % Ends fcn_INTERNAL_speeds

%% fcn_INTERNAL_positionAt
function positionXY = fcn_INTERNAL_positionAt(motions, instanceName, times)
% An object's [x y] at the given times, between its poses
motion = motions(strcmp({motions.Instance}, instanceName));
positionXY = interp1(motion.Time, motion.Pose(:,1:2), times(:));
end % Ends fcn_INTERNAL_positionAt

%% fcn_INTERNAL_findEvents
function events = fcn_INTERNAL_findEvents(motions, frameTimes, roadEdgesY)
% The moments worth jumping to: for each object, the first time its brake
% lights come on, the first time it starts to steer, and the first time
% it stops; and the time the crossing van's rear axle enters the ego's
% lane (between the road's right edge and the middle of the road). Each
% event has its Time (s), the Frame showing it (the first frame at or
% after it), and a short Text. Sorted by time.
events = struct('Time', {}, 'Frame', {}, 'Text', {});
for ith_motion = 1:numel(motions)
    motion = motions(ith_motion);
    eventTimes = [];
    eventTexts = {};
    brakeOn = find([motion.Signals.Brake], 1);
    if ~isempty(brakeOn)
        eventTimes(end+1) = motion.Time(brakeOn); %#ok<AGROW>
        eventTexts{end+1} = sprintf('%s: brake lights on', motion.Instance); %#ok<AGROW>
    end
    steerOn = find(any(abs(motion.SteerAngle) > 1e-3, 2), 1);
    if ~isempty(steerOn)
        eventTimes(end+1) = motion.Time(steerOn); %#ok<AGROW>
        eventTexts{end+1} = sprintf('%s: starts to steer', motion.Instance); %#ok<AGROW>
    end
    % Stopped: the first pose from which it no longer moves (slower than
    % 0.01 m/s to the next pose), after moving. (A looser test, 0.05 m/s,
    % called ego_brake stopped at 4.65 s, while it still crept at 0.1 m/s
    % until 4.67 s.)
    stepSpeeds = hypot(diff(motion.Pose(:,1)), diff(motion.Pose(:,2)))./diff(motion.Time);
    stopIndex = find(stepSpeeds < 0.01, 1);
    if ~isempty(stopIndex) && stopIndex > 1
        eventTimes(end+1) = motion.Time(stopIndex); %#ok<AGROW>
        eventTexts{end+1} = sprintf('%s: stopped', motion.Instance); %#ok<AGROW>
    end
    if strcmp(motion.Instance, 'van_crosses')
        laneIndex = find(motion.Pose(:,2) >= roadEdgesY(1), 1);
        if ~isempty(laneIndex)
            eventTimes(end+1) = motion.Time(laneIndex); %#ok<AGROW>
            eventTexts{end+1} = 'van_crosses: in the ego''s lane'; %#ok<AGROW>
        end
    end
    for ith_event = 1:numel(eventTimes)
        frameIndex = find(frameTimes >= eventTimes(ith_event) - 1e-9, 1);
        if ~isempty(frameIndex)
            events(end+1) = struct('Time', eventTimes(ith_event), 'Frame', frameIndex, 'Text', eventTexts{ith_event}); %#ok<AGROW>
        end
    end
end
if ~isempty(events)
    [~, sortOrder] = sort([events.Time]);
    events = events(sortOrder);
end
end % Ends fcn_INTERNAL_findEvents

%% fcn_INTERNAL_eventTime
function eventTime = fcn_INTERNAL_eventTime(events, eventText)
% The time of the event with this text (NaN if there is none)
eventIndex = find(strcmp({events.Text}, eventText), 1);
eventTime = NaN;
if ~isempty(eventIndex)
    eventTime = events(eventIndex).Time;
end
end % Ends fcn_INTERNAL_eventTime

%% fcn_INTERNAL_objectStyle
function [lineColor, lineStyle, lineWidth] = fcn_INTERNAL_objectStyle(sceneData, instanceName)
% How an object's path or speed is drawn: the parents in dark gray (the
% ego) and red (the van, the confederate's color); each branch in its
% pair's color, the ego's responses solid and the van's maneuvers dashed
lineWidth = 1.5;
lineStyle = '-';
egoIndex = find(strcmp(sceneData.EgoBranches, instanceName), 1);
vanIndex = find(strcmp(sceneData.VanBranches, instanceName), 1);
if ~isempty(egoIndex)
    lineColor = sceneData.PairColors(egoIndex, :);
elseif ~isempty(vanIndex)
    lineColor = sceneData.PairColors(vanIndex, :);
    lineStyle = '--';
elseif strcmp(instanceName, 'van')
    lineColor = sceneData.Criteria.ConfederateColor;
else
    lineColor = [0.25 0.25 0.25];
end
end % Ends fcn_INTERNAL_objectStyle

%% fcn_INTERNAL_makeTiles
function tileAxes = fcn_INTERNAL_makeTiles(demoAxes, numTiles, numColumns)
% Hides demoAxes and makes numTiles small axes (tiles) in its place, in
% rows of numColumns, using the band under the plot too (a still panel of
% tiles has no legend). Each tile has the Tag 'demoPanels_tile', so the
% navigator deletes it before the next step, and "hold on".
demoFigure = ancestor(demoAxes, 'figure');
set(demoAxes, 'Visible', 'off');
figurePixels = getpixelposition(demoFigure);
axesPosition = get(demoAxes, 'Position');           % normalized
regionBottom = (170 + 2 + 14)/figurePixels(4);      % just above the control strip
regionTop = axesPosition(2) + axesPosition(4);
regionLeft = 0.04;
regionWidth = 0.92;
numRows = ceil(numTiles/numColumns);
cellWidth = regionWidth/numColumns;
cellHeight = (regionTop - regionBottom)/numRows;
tileAxes = gobjects(numTiles, 1);
for ith_tile = 1:numTiles
    rowNumber = ceil(ith_tile/numColumns);
    columnNumber = ith_tile - (rowNumber - 1)*numColumns;
    % (room on the left for tick labels, under for an x label, above for
    % a title)
    tilePosition = [regionLeft + (columnNumber - 1)*cellWidth + 0.14*cellWidth, ...
        regionBottom + (numRows - rowNumber)*cellHeight + 0.14*cellHeight, ...
        0.80*cellWidth, 0.74*cellHeight];
    tileAxes(ith_tile) = axes(demoFigure, 'Units', 'normalized', 'Position', tilePosition, ...
        'Tag', 'demoPanels_tile', 'Box', 'on');
    hold(tileAxes(ith_tile), 'on'); % without hold, a plot would reset the tile, Tag included
end
end % Ends fcn_INTERNAL_makeTiles

%% fcn_INTERNAL_drawTopView
function stepLines = fcn_INTERNAL_drawTopView(demoAxes, sceneData)
% The goal panel: every path from above, with the road's edges, the two
% split points, and each branch's name at its end
fcn_INTERNAL_resetTo2D(demoAxes);
stepLines = {};
extent = sceneData.GroundExtent;
for ith_edge = 1:numel(sceneData.RoadEdgesY)
    plot(demoAxes, [-10 110], sceneData.RoadEdgesY(ith_edge)*[1 1], '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 1);
end
motions = sceneData.Motions;
for ith_motion = 1:numel(motions)
    motion = motions(ith_motion);
    [lineColor, lineStyle, lineWidth] = fcn_INTERNAL_objectStyle(sceneData, motion.Instance);
    plot(demoAxes, motion.Pose(:,1), motion.Pose(:,2), lineStyle, 'Color', lineColor, 'LineWidth', lineWidth);
    if ~any(strcmp(motion.Instance, {'ego','van'}))
        % (each branch's end as a dot, and its name: the ego's above its
        % end, the van's below or beside it, so names on the road do not
        % sit on each other)
        plot(demoAxes, motion.Pose(end,1), motion.Pose(end,2), 'o', 'Color', lineColor, 'MarkerFaceColor', lineColor, 'MarkerSize', 5);
        if strcmp(motion.Instance, 'ego_brake')
            % (below: above it, ego_swerve's path crosses into the left lane)
            text(demoAxes, motion.Pose(end,1), motion.Pose(end,2) - 2.5, motion.Instance, 'Color', lineColor, ...
                'FontSize', 9, 'Interpreter', 'none', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
        elseif any(strcmp(motion.Instance, sceneData.EgoBranches))
            text(demoAxes, motion.Pose(end,1), motion.Pose(end,2) + 2.5, motion.Instance, 'Color', lineColor, ...
                'FontSize', 9, 'Interpreter', 'none', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
        elseif abs(motion.Pose(end,2)) < 3
            text(demoAxes, motion.Pose(end,1), motion.Pose(end,2) - 2.5, motion.Instance, 'Color', lineColor, ...
                'FontSize', 9, 'Interpreter', 'none', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
        else
            text(demoAxes, motion.Pose(end,1) + 2, motion.Pose(end,2), motion.Instance, 'Color', lineColor, ...
                'FontSize', 9, 'Interpreter', 'none', 'VerticalAlignment', 'middle');
        end
    end
end
% The split points: where each parent ends
for parentName = {'ego', 'van'}
    motion = motions(strcmp({motions.Instance}, parentName{1}));
    plot(demoAxes, motion.Pose(end,1), motion.Pose(end,2), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
    text(demoAxes, motion.Pose(end,1) - 2, motion.Pose(end,2) - 2.5, sprintf('%s splits, %.1f s', parentName{1}, motion.Time(end)), ...
        'FontSize', 9, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
end
text(demoAxes, motions(1).Pose(1,1), motions(1).Pose(1,2) + 2.5, 'ego start', 'FontSize', 9, 'Color', [0.25 0.25 0.25]);
vanMotion = motions(strcmp({motions.Instance}, 'van'));
text(demoAxes, vanMotion.Pose(1,1) + 2, vanMotion.Pose(1,2), 'van start', 'FontSize', 9, 'Color', sceneData.Criteria.ConfederateColor);
axis(demoAxes, 'equal');
xlim(demoAxes, [max(extent(1), -10) 125]);
ylim(demoAxes, [-50 30]);
xlabel(demoAxes, 'x (m)');
ylabel(demoAxes, 'y (m)');
grid(demoAxes, 'on');
end % Ends fcn_INTERNAL_drawTopView

%% fcn_INTERNAL_drawGaps
function stepLines = fcn_INTERNAL_drawGaps(demoAxes, sceneData)
% The gaps panel: the distance from each ego response to the van maneuver
% it answers, over time, and from carrying on to the crossing van
fcn_INTERNAL_resetTo2D(demoAxes);
stepLines = {};
gapTimes = sceneData.GapTimes;
numPairs = numel(sceneData.EgoBranches);
for ith_pair = 1:numPairs
    plot(demoAxes, gapTimes, sceneData.GapDistances(:, ith_pair, ith_pair), '-', 'Color', sceneData.PairColors(ith_pair,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%s to %s', sceneData.EgoBranches{ith_pair}, sceneData.VanBranches{ith_pair}));
end
plot(demoAxes, gapTimes, sceneData.GapDistances(:, 1, 2), '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.5, ...
    'DisplayName', sprintf('%s to %s', sceneData.EgoBranches{1}, sceneData.VanBranches{2}));
xlim(demoAxes, gapTimes([1 end]));
ylim(demoAxes, [0 max(sceneData.GapDistances(:))*1.05]);
xlabel(demoAxes, 'time (s)');
ylabel(demoAxes, 'distance between rear axles (m)');
grid(demoAxes, 'on');
legend(demoAxes, 'Interpreter', 'none');
end % Ends fcn_INTERNAL_drawGaps

%% fcn_INTERNAL_drawSpeeds
function stepLines = fcn_INTERNAL_drawSpeeds(demoAxes, sceneData)
% The summary panel: two tiles, the van's speeds and the ego's, over
% time: the parent (red or dark gray) and each branch in its pair's color
fcn_INTERNAL_resetTo2D(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 2, 2);
families = {'van', sceneData.VanBranches, 'The van (confederate): its maneuvers'; ...
    'ego', sceneData.EgoBranches, 'The ego: its responses'};
speeds = sceneData.Speeds;
for ith_family = 1:2
    thisAxes = tileAxes(ith_family);
    members = [families(ith_family,1), families{ith_family,2}];
    labelledSpeeds = [];
    for ith_member = 1:numel(members)
        speed = speeds(strcmp({speeds.Instance}, members{ith_member}));
        [lineColor, ~, lineWidth] = fcn_INTERNAL_objectStyle(sceneData, members{ith_member});
        % Each speed at the middle of the time between its two poses (the
        % poses are 0.05 s apart, so the line is smooth); the parent's
        % last speed joined to its branches' first
        if ith_member == 1
            middleTimes = [(speed.StartTime + speed.Time)/2; speed.Time(end)];
            middleSpeeds = [speed.Speed; speed.Speed(end)];
        else
            middleTimes = [speed.StartTime(1); (speed.StartTime + speed.Time)/2];
            middleSpeeds = [speed.Speed(1); speed.Speed];
        end
        % (earlier branches drawn wider, so a later one on top of it, at
        % the same speed, leaves it showing along both sides; the parent
        % at the base width)
        extraWidth = 1.2*(numel(members) - ith_member)*(ith_member > 1);
        plot(thisAxes, middleTimes, middleSpeeds, '-', 'Color', lineColor, 'LineWidth', lineWidth + 0.5 + extraWidth);
        if ith_member > 1
            % (a branch whose last speed equals one already labelled gets
            % its name under the line instead of over it)
            if any(abs(labelledSpeeds - middleSpeeds(end)) < 0.3)
                labelOffset = -0.4;
                labelAlignment = 'top';
            else
                labelOffset = 0.4;
                labelAlignment = 'bottom';
            end
            text(thisAxes, middleTimes(end) - 0.1, middleSpeeds(end) + labelOffset, members{ith_member}, 'Color', lineColor, ...
                'FontSize', 9, 'Interpreter', 'none', 'HorizontalAlignment', 'right', 'VerticalAlignment', labelAlignment);
            labelledSpeeds(end+1) = middleSpeeds(end); %#ok<AGROW>
        end
    end
    xlim(thisAxes, [0 9]);
    ylim(thisAxes, [0 12]);
    grid(thisAxes, 'on');
    title(thisAxes, families{ith_family,3}, 'FontWeight', 'normal');
    xlabel(thisAxes, 'time (s)');
    ylabel(thisAxes, 'speed (m/s)');
end
end % Ends fcn_INTERNAL_drawSpeeds

%% fcn_INTERNAL_saveGif
function fcn_INTERNAL_saveGif(sceneData, gifFile)
% The README's GIF, made as before the panels came in: the animation in
% its own figure (number 6), 800 x 450 pixels, with a caption, at 0.05 s
% steps, every second step saved (0.1 s per GIF frame, real time) with one
% fixed color map. The figure is closed at the end.
figNum = 6;
gifFigure = figure(figNum);
clf(gifFigure);
set(gifFigure, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=sceneData.GroundExtent, GridSpacing=10, FigNum=figNum);
gifAxes = get(gifFigure, 'CurrentAxes');
axis(gifAxes, 'off');
for ith_edge = 1:numel(sceneData.RoadEdgesY)
    line(gifAxes, sceneData.GroundExtent(1:2), sceneData.RoadEdgesY(ith_edge)*[1 1], [0.02 0.02], ...
        'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
end
set(gifAxes, 'CameraPosition', sceneData.GifCamera.Position, 'CameraTarget', sceneData.GifCamera.Target, ...
    'CameraViewAngle', sceneData.GifCamera.ViewAngle, 'Projection', 'perspective');
timeSteps = (0:sceneData.Dt:9)';
playerState = [];
selectorState = [];
gifFrame = 0;
gifColorMap = [];
for ith_step = 1:numel(timeSteps)
    thisTime = timeSteps(ith_step);
    [displayList, selectorState] = fcn_AnimateCar3D_selectObjects(sceneData.Catalog, thisTime, sceneData.Criteria, ...
        SelectorState=selectorState, Camera=gifAxes, MeshSet=sceneData.MeshSet);
    playerState = fcn_AnimateCar3D_playScene(displayList, sceneData.MeshSet, PlayerState=playerState, FigNum=figNum);
    fcn_INTERNAL_setCaption(gifFigure, sprintf('t = %.2f s', thisTime));
    drawnow;
    if mod(ith_step-1, 2) == 0
        gifFrame = gifFrame + 1;
        if gifFrame == 1
            firstImage = getframe(gifFigure);
            [~, firstColors] = rgb2ind(firstImage.cdata, 30, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:); sceneData.PairColors; sceneData.Criteria.ConfederateColor];
        end
        fcn_INTERNAL_saveGifFrameFixedColors(gifFigure, gifFile, gifFrame, gifColorMap, 0.1);
    end
end
fcn_AnimateCar3D_playScene([], sceneData.MeshSet, PlayerState=playerState, Action='clear', FigNum=-1);
close(gifFigure);
end % Ends fcn_INTERNAL_saveGif

%% fcn_INTERNAL_setCaption
function fcn_INTERNAL_setCaption(figureHandle, captionText)
% A caption at the top of the figure. (An axes title can fall outside the
% figure when the camera is placed by hand, as in these animations.)
caption = findall(figureHandle, 'Type','textboxshape', 'Tag','AnimateCar3D caption');
if isempty(caption)
    annotation(figureHandle, 'textbox', [0 0.88 1 0.12], 'String', captionText, 'Tag', 'AnimateCar3D caption', ...
        'EdgeColor','none', 'HorizontalAlignment','center', 'VerticalAlignment','middle', 'FontSize', 11, ...
        'Interpreter','none');
else
    set(caption(1), 'String', captionText);
end
end % Ends fcn_INTERNAL_setCaption

%% fcn_INTERNAL_saveGifFrameFixedColors
function fcn_INTERNAL_saveGifFrameFixedColors(figureHandle, fileName, frameNumber, colorMap, delayTime)
% Like fcn_CarMesh3D_saveGifFrame, but with one fixed color map for every
% frame, so that small colored details keep their colors
frame = getframe(figureHandle);
indexedImage = rgb2ind(frame.cdata, colorMap, 'nodither');
if frameNumber==1
    imwrite(indexedImage, colorMap, fileName, 'gif', 'LoopCount', Inf, 'DelayTime', delayTime);
else
    imwrite(indexedImage, colorMap, fileName, 'gif', 'WriteMode', 'append', 'DelayTime', delayTime);
end
end % Ends fcn_INTERNAL_saveGifFrameFixedColors
