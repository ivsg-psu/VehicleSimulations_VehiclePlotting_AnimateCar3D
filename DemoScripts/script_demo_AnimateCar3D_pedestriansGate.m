%% script_demo_AnimateCar3D_pedestriansGate
% Demo: pedestrians and a moving item. Seven pedestrians cross the road;
% the ego stops for them, then drives on to a parking gate whose arm
% rises before the ego reaches it. Objects with no vehicle mesh (the
% pedestrians, the gate arm, posts and buildings) are simple shapes
% (fcn_AnimateCar3D_fillSimpleShape), played through the same catalog,
% selector and scene player as the car.
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_pedestriansGate
% To open it at a chosen panel (as the explanation file may ask), set
% demoStartPanel first (panel 3 is the animation):
%       demoStartPanel = 3; script_demo_AnimateCar3D_pedestriansGate
%
% It shows its work as panels in one figure, played by
% fcn_AnimateCar3D_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. The animation plays at real time (16 s), one step per frame; the
% blue marks on the progress bar are its events (braking, the stop,
% pedestrians in the ego's lane, the gate). It prints one line to the
% Command Window while it loads the meshes. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 8 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.0 (2026-12-16)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Step 8 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 8, for the demo menu
%   % (template v1.4 migration, W001). What it draws is unchanged. It
%   % loads its own meshes; files are found from the repo root, not the
%   % current folder; GIF saving is off by default (flagSaveGifs)
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The ego is the demo car from fcn_AnimateCar3D_fillDemoMeshIDs (the
%   % 2009 Honda Fit Sport) instead of the 2013 Prius (W016, D018)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Demo script v2.0 (template v1.6, AnimateCar3D D023, D024): the demo
%   % is four panels played by fcn_AnimateCar3D_demoPanels: a goal panel
%   % (the scene and every path from above), a setup panel (the motions
%   % as written: the ego's speed, the pedestrians' walks, the gate arm's
%   % angle), the animation (one step per frame, at real time, KeepAxes
%   % so only the objects move, its events as Marks), and a summary panel
%   % (the ego's front against the crosswalk and the gate, over time).
%   % The narration states a claim per panel; its numbers (the stop's
%   % distance before the crosswalk, when the last pedestrian leaves the
%   % ego's lane, how long before the ego the gate is up) are computed
%   % from the motions, not typed in
% - The animation is drawn a frame at a time by a local function
%   % (fcn_INTERNAL_drawStep) from the catalog, the selector and the
%   % scene player, so the reader can step back and forward or jump; the
%   % selector's memory after each frame is kept, as
%   % fcn_AnimateCar3D_drawScenarioFrame does, so a jump gives the same
%   % picture as playing forward
% - The old text said the arm rises "as the ego comes near": it is a
%   % timed motion, like every motion here; nothing reacts to the ego.
%   % The narration now says so
% - GIF saving (flagSaveGifs) plays the frames once into their own
%   % figure, with the old caption and colors, before the panels

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell in the narrated, assertion-evidence style: one figure, titled
%   % with the menu option (W002) (done 2026_12_17)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStill = 6;     % how long each still panel shows while playing
dt = 0.1;                % seconds between frames (each frame shows for dt: real time)
cameraViewAngle = 30;    % degrees; the demo's plot is taller than the GIF's (which keeps 40),
                         % so a narrower view keeps the pedestrians large enough to see

% Save the animation as a GIF in the Images folder? (true rewrites the
% README's committed GIF; it plays the frames once, about 30 s, before
% the panels)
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
        || ~exist('fcn_AnimateCar3D_loadMeshes','file') || ~exist('fcn_CarMesh3D_plotVehicle','file') ...
        || ~exist('fcn_CarMesh3D_plotScene','file')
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
goalText = sprintf('%s: pedestrians at a crosswalk, and a parking gate that rises', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The meshes: the demo car (the Fit, with its detail levels) and the
% simple shapes
fprintf(1, 'Loading the meshes (about 5 s)...\n');
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit)
carID = demoMeshIDs.Car;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, 'box', 'pedestrian', 'bar', 'cylinder'}, FigNum=-1);
carMesh = meshSet.(matlab.lang.makeValidName(carID)).Full;
carSpec = carMesh.VehicleSpec;
frontOffset = max(carMesh.Vertices(:,1));            % from the car's pose point to its front bumper, m

% The places (m): the ego drives along y = -1.8 (the middle of its lane,
% y from -3.6 to 0), toward +x; the crosswalk is x from 35.5 to 39; the
% gate's post is at x = 85, beside the ego's lane
egoLaneY = [-3.6 0];
crosswalkX = [35.5 39];
gateX = 85;

% The ego: 10 m/s, then braking to a stop by 4.5 s, stopped until 6.5 s,
% then speeding up at 2.5 m/s^2 back to 10 m/s. Brake lights are on while
% it slows.
frameTimes = (0:dt:16)';
egoSpeed = @(t) 10*(t<1.5) + max(0, 10-(10/3)*(t-1.5)).*(t>=1.5 & t<4.5) + ...
    min(10, 2.5*max(0,t-6.5)).*(t>=6.5);
egoGate = fcn_INTERNAL_integrateMotion('ego', frameTimes, [0 -1.8 0], 0, egoSpeed, @(t) 0*t, carSpec);

% The pedestrians: from the south sidewalk to the north one (and one the
% other way), each starting at its own time
walkerColors = [0.80 0.20 0.20; 0.20 0.55 0.25; 0.95 0.75 0.10; 0.45 0.25 0.65; 0.10 0.45 0.75; 0.90 0.45 0.15; 0.30 0.30 0.30];
walkerStarts = [0 0.4 0.9 1.3 1.6 2.0 0.2];
walkerX = [36.4 37.6 36.9 38.2 37.2 36.6 38.0];
numWalkers = numel(walkerStarts);
gateRows = struct('instance','ego', 'role','ego', 'meshID',carID, 'color',[0.05 0.2 0.6], 'timeOffset',0, 'height',NaN);
gateMotions = {struct('Instance','ego', 'Time',egoGate.Time, 'Pose',egoGate.Pose, 'WheelSpin',egoGate.WheelSpin, ...
    'SteerAngle',egoGate.SteerAngle, 'Signals',egoGate.Signals)};      % a cell array: each motion has only its own fields
walkTime = (0:0.2:8.5)';
for ith_walker = 1:numWalkers
    if ith_walker < numWalkers
        walkY = -6.3 + 1.5*walkTime;   heading = pi/2;     % south to north
    else
        walkY = 6.3 - 1.4*walkTime;    heading = -pi/2;    % north to south
    end
    walkerName = sprintf('walker%d', ith_walker);
    gateRows(end+1) = struct('instance',walkerName, 'role','pedestrian', 'meshID','pedestrian', ...
        'color',walkerColors(ith_walker,:), 'timeOffset',walkerStarts(ith_walker), 'height',1.6+0.1*mod(ith_walker,3)); %#ok<SAGROW>
    gateMotions{end+1,1} = struct('Instance',walkerName, 'Time',walkTime, ...
        'Pose',[walkerX(ith_walker)*ones(size(walkTime)), walkY, heading*ones(size(walkTime))]); %#ok<SAGROW>
end

% The gate arm: on a post at the south edge of the ego's lane, pointing
% across it (yaw pi/2), 1 m up; its pitch goes from 0 to -1.45 rad (up)
% between 11.2 and 12.6 s. It is a timed motion: it does not watch the ego.
gateTime = (0:0.2:16)';
gatePitch = -1.45*min(1, max(0, (gateTime-11.2)/1.4));
gateRows(end+1) = struct('instance','gate', 'role','movingItem', 'meshID','bar', 'color',[0.95 0.85 0.10], ...
    'timeOffset',0, 'height',NaN);
gateMotions{end+1,1} = struct('Instance','gate', 'Time',gateTime, ...
    'Pose',[gateX*ones(size(gateTime)), -4.0*ones(size(gateTime)), ones(size(gateTime)), zeros(size(gateTime)), gatePitch, (pi/2)*ones(size(gateTime))]);
gateList = fcn_AnimateCar3D_loadSceneList(gateRows);

% Static: posts along both sidewalks, the gate's post, and two buildings
postX = [0:6:30, 46:6:80];
staticRows = struct('x', num2cell([postX, postX, gateX, 20, 70]), ...
    'y', num2cell([-4.4*ones(size(postX)), 4.4*ones(size(postX)), -4.0, 16, 17]), ...
    'meshID', [repmat({'cylinder'}, 1, 2*numel(postX)+1), {'box','box'}], ...
    'length', num2cell([0.25*ones(1,2*numel(postX)), 0.3, 24, 30]), ...
    'width', num2cell([0.25*ones(1,2*numel(postX)), 0.3, 12, 14]), ...
    'height', num2cell([0.9*ones(1,2*numel(postX)), 1.1, 9, 6]), ...
    'color', [repmat({'0.35 0.35 0.38'}, 1, 2*numel(postX)+1), {'0.75 0.70 0.62','0.62 0.66 0.72'}]);
gateStatic = fcn_AnimateCar3D_loadStaticScene(staticRows);

% The catalog (every object and its motion) and the selector's criteria
catalog = fcn_AnimateCar3D_buildCatalog(gateList, Motions=gateMotions, StaticScene=gateStatic);
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=200);

% The numbers the narration claims, from the motions (on a 0.01 s grid):
% where the ego's front stops, when each pedestrian is in the ego's lane,
% when the ego's front reaches the crosswalk and the gate
fineTimes = (0:0.01:16)';
egoFront = interp1(egoGate.Time, egoGate.Pose(:,1), fineTimes) + frontOffset;
egoSpeeds = egoSpeed(frameTimes);
stopIndex = find(egoSpeeds < 1e-9, 1);
stopTime = frameTimes(stopIndex);
moveOffTime = frameTimes(stopIndex + find(egoSpeeds(stopIndex:end) > 1e-9, 1) - 2);
stopGap = crosswalkX(1) - (egoGate.Pose(stopIndex,1) + frontOffset);
brakeTime = egoGate.Time(find([egoGate.Signals.Brake], 1));
laneTimes = nan(numWalkers, 2);                      % [enter leave] the ego's lane, scene time, s
walkFineTime = (0:0.01:walkTime(end))';
for ith_walker = 1:numWalkers
    walkerY = interp1(walkTime, gateMotions{ith_walker+1}.Pose(:,2), walkFineTime);
    flagInLane = walkerY >= egoLaneY(1) & walkerY <= egoLaneY(2);
    laneTimes(ith_walker,:) = walkerStarts(ith_walker) + walkFineTime([find(flagInLane, 1), find(flagInLane, 1, 'last')])';
end
[firstEnterTime, firstWalker] = min(laneTimes(:,1));
[lastLeaveTime, lastWalker] = max(laneTimes(:,2));
crosswalkReachTime = fineTimes(find(egoFront >= crosswalkX(1), 1));
frontAtLastLeave = interp1(fineTimes, egoFront, lastLeaveTime);
gateStartTime = gateTime(find(gatePitch < 0, 1) - 1);
gateUpTime = gateTime(find(gatePitch <= -1.45 + 1e-9, 1));
gateReachTime = fineTimes(find(egoFront >= gateX, 1));
numStatic = numel(staticRows);

% Each frame's numbers for the step line: pedestrians in the ego's lane,
% and the gate arm's angle (degrees up)
numInLane = sum(frameTimes' >= laneTimes(:,1) - 1e-9 & frameTimes' <= laneTimes(:,2) + 1e-9, 1)';
gateAngles = -rad2deg(interp1(gateTime, gatePitch, frameTimes));

% The events worth jumping to (the animation's marks), in time order
eventTimes = [brakeTime; stopTime; firstEnterTime; lastLeaveTime; moveOffTime; gateStartTime; gateUpTime; gateReachTime];
eventTexts = {'ego: brake lights on'; 'ego: stopped'; sprintf('walker%d enters the ego''s lane', firstWalker); ...
    sprintf('walker%d leaves the ego''s lane', lastWalker); 'ego: moves off'; 'gate: arm starts up'; 'gate: arm fully up'; ...
    'ego: front reaches the gate'};
[eventTimes, sortOrder] = sort(eventTimes);
gateEvents = struct('Time', num2cell(eventTimes), 'Frame', [], 'Text', eventTexts(sortOrder));
for ith_event = 1:numel(gateEvents)
    gateEvents(ith_event).Frame = find(frameTimes >= gateEvents(ith_event).Time - 1e-9, 1);
end

% What the drawing functions need, in one structure
sceneData.Catalog = catalog;
sceneData.MeshSet = meshSet;
sceneData.Criteria = criteria;
sceneData.FrameTimes = frameTimes;
sceneData.ViewAngle = cameraViewAngle;
sceneData.EgoX = egoGate.Pose(:,1);
sceneData.EgoSpeeds = egoSpeeds;
sceneData.NumInLane = numInLane;
sceneData.GateAngles = gateAngles;
sceneData.Events = gateEvents;
sceneData.EgoLaneY = egoLaneY;
sceneData.CrosswalkX = crosswalkX;
sceneData.GateX = gateX;
sceneData.GateStartTime = gateStartTime;
sceneData.GateUpTime = gateUpTime;
sceneData.GateReachTime = gateReachTime;
sceneData.StopTime = stopTime;
sceneData.LastLeaveTime = lastLeaveTime;
sceneData.FrontAtLastLeave = frontAtLastLeave;
sceneData.FineTimes = fineTimes;
sceneData.EgoFront = egoFront;
sceneData.StopFront = egoGate.Pose(stopIndex,1) + frontOffset;
sceneData.WalkerColors = walkerColors;
sceneData.WalkerX = walkerX;
sceneData.WalkerStarts = walkerStarts;
sceneData.WalkTime = walkTime;
sceneData.WalkerY = cellfun(@(motion) motion.Pose(:,2), gateMotions(2:numWalkers+1), 'UniformOutput', false);
sceneData.LaneTimes = laneTimes;
sceneData.PostX = postX;
sceneData.GateTime = gateTime;
sceneData.GatePitch = gatePitch;

% The GIF for the README (only when asked for): the frames played once in
% their own figure, with the old caption
if flagSaveGifs
    fprintf(1, 'Saving the animation as a GIF in Images (about 30 s)...\n');
    gifFile = fullfile(repoRoot, 'Images', 'pedestrians_crosswalkGate.gif');
    fcn_INTERNAL_saveGif(sceneData, gifFile);
end

%% The panels
% A goal panel (the scene from above), a setup panel (the motions as
% written), the animation (one step per frame, shown for dt, KeepAxes:
% its scene is set up when the panel is entered, and each step only moves
% the objects), and a summary panel (the ego's front over time).
panels = fcn_INTERNAL_makePanel({ ...
    sprintf('Goal: show that a car, %.0f pedestrians, a parking gate and %.0f posts and buildings play in one 3D scene, through the same catalog, selector and scene player.', numWalkers, numStatic); ...
    'From above: the ego''s path (blue, a dot where it stops), each pedestrian''s walk (its color, arrow at the end), the crosswalk (white stripes), the gate''s arm (yellow) and the posts and buildings (gray).'; ...
    sprintf('The animation plays at real time (%.0f s); the blue marks on its progress bar are events (braking, the stop, pedestrians in the ego''s lane, the gate) a click lands on.', frameTimes(end))}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawTopView(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Setup: every moving object is a list of times and poses written in this script; nothing reacts to anything else, so the ego''s stop and the gate''s rise are timed by hand.'; ...
    'The ego is a 2009 Honda Fit Sport. The pedestrians (shape ''pedestrian''), the gate arm (''bar''), posts (''cylinder'') and buildings (''box'') are simple shapes from fcn_AnimateCar3D_fillSimpleShape.'; ...
    'catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=motions, StaticScene=staticScene);   then per frame: fcn_AnimateCar3D_selectObjects, then fcn_AnimateCar3D_playScene.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawMotions(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('The ego stops %.1f m before the crosswalk while the pedestrians cross, and the gate''s arm is fully up %.1f s before the ego''s front reaches it.', stopGap, gateReachTime - gateUpTime); ...
    'Only the car is a full mesh: the pedestrians, the gate arm, posts and buildings are simple shapes, drawn together in one patch, so a crowd costs little to draw.'}, ...
    numel(frameTimes), dt, @(demoAxes, stepIndex) fcn_INTERNAL_drawStep(demoAxes, sceneData, stepIndex), ...
    unique([gateEvents.Frame]), true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('Summary: the ego''s front stays out of the crosswalk while any pedestrian is in its lane (the last leaves at %.1f s; the front reaches the crosswalk at %.1f s), and passes the gate %.1f s after the arm is up.', ...
    lastLeaveTime, crosswalkReachTime, gateReachTime - gateUpTime); ...
    sprintf('Notice: the ego moves off at %.1f s, before the last pedestrian is out of its lane, but is still %.1f m short of the crosswalk then. The margins come from timing written by hand: the player plays back whatever it is given.', ...
    moveOffTime, crosswalkX(1) - frontAtLastLeave); ...
    ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSummary(demoAxes, sceneData));

%% Play the panels
fcn_AnimateCar3D_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnimateCar3D_pedestriansGate', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawStep
function [stepLines, frameInfo] = fcn_INTERNAL_drawStep(demoAxes, sceneData, stepIndex)
% The animation panel's drawing function: draws frame stepIndex into
% demoAxes, and returns one narration line (the time, the ego's speed,
% the pedestrians, the gate's angle, and any event in the last 2 s).
% frameInfo (for the GIF) has the frame's Time and NumWalkers drawn.
%
% The scene's state is kept in the axes (application data
% 'demoGateScene'): its hidden anchor line, the scene player's state and
% the selector's memory after each frame played in order. When the axes is
% fresh (the navigator cleared it on entering the panel, so the anchor is
% gone), the scene is set up again. Frames may come in any order: the
% selector remembers each object's detail tier from one frame to the next,
% so a frame shown out of order starts from the memory forward play left
% before it, and a jump past the frames played so far first runs the
% selector, without drawing, over the frames skipped (as
% fcn_AnimateCar3D_drawScenarioFrame does).
stored = getappdata(demoAxes, 'demoGateScene');
if isempty(stored) || ~isgraphics(stored.Anchor)
    fcn_INTERNAL_releaseScene(demoAxes);
    stored = fcn_INTERNAL_setUpScene(demoAxes, sceneData);
    % When the figure closes, the player's hidden scratch figure goes too
    set(demoAxes, 'DeleteFcn', @(axesHandle, ~) fcn_INTERNAL_releaseScene(axesHandle));
end

% The selector's memory just before this frame, as forward play leaves it
history = stored.SelectorHistory;
for ith_skipped = (numel(history)+1):(stepIndex-1)
    if ith_skipped == 1
        skippedState = [];
    else
        skippedState = history{ith_skipped-1};
    end
    fcn_INTERNAL_pointCamera(demoAxes, sceneData.EgoX(ith_skipped), sceneData.ViewAngle);
    [~, history{ith_skipped}] = fcn_AnimateCar3D_selectObjects(sceneData.Catalog, sceneData.FrameTimes(ith_skipped), sceneData.Criteria, ...
        SelectorState=skippedState, Camera=demoAxes, MeshSet=sceneData.MeshSet);
end
if stepIndex == 1
    selectorState = [];
else
    selectorState = history{stepIndex-1};
end

% The camera follows the ego from the side, then the selector chooses
% what to show and the player moves it there
fcn_INTERNAL_pointCamera(demoAxes, sceneData.EgoX(stepIndex), sceneData.ViewAngle);
thisTime = sceneData.FrameTimes(stepIndex);
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(sceneData.Catalog, thisTime, sceneData.Criteria, ...
    SelectorState=selectorState, Camera=demoAxes, MeshSet=sceneData.MeshSet);
if numel(history) < stepIndex
    history{stepIndex} = selectorState;
end
if isempty(stored.PlayerState)
    % (a new player draws into its figure's current axes: make that ours)
    demoFigure = ancestor(demoAxes, 'figure');
    set(groot, 'CurrentFigure', demoFigure);
    set(demoFigure, 'CurrentAxes', demoAxes);
end
stored.PlayerState = fcn_AnimateCar3D_playScene(displayList, sceneData.MeshSet, PlayerState=stored.PlayerState, FigNum=-1);
stored.SelectorHistory = history;
setappdata(demoAxes, 'demoGateScene', stored);

% One short line, then any event in the last 2 s (so a reader stepping
% one frame at a time still sees it)
numWalkersDrawn = sum(strcmp(displayList.Boxes.MeshID, 'pedestrian'));
stepText = sprintf('t = %.1f s; ego speed %.1f m/s; pedestrians: %d drawn, %d in the ego''s lane; gate arm up %.0f deg', ...
    thisTime, sceneData.EgoSpeeds(stepIndex), numWalkersDrawn, sceneData.NumInLane(stepIndex), sceneData.GateAngles(stepIndex));
frameEvents = sceneData.Events;
for ith_event = 1:numel(frameEvents)
    if thisTime >= frameEvents(ith_event).Time - 1e-9 && thisTime < frameEvents(ith_event).Time + 2
        stepText = sprintf('%s;  %s', stepText, frameEvents(ith_event).Text);
    end
end
stepLines = {stepText};
frameInfo = struct('Time', thisTime, 'NumWalkers', numWalkersDrawn);
end % Ends fcn_INTERNAL_drawStep

%% fcn_INTERNAL_setUpScene
function stored = fcn_INTERNAL_setUpScene(demoAxes, sceneData)
% Draws the still part of the scene into demoAxes, which is emptied
% first: the ground, the road, its center line and the crosswalk's
% stripes; sets a perspective camera with sceneData.ViewAngle; and
% leaves a hidden anchor line, whose loss tells that the axes was cleared.
% Returns a fresh state (no player yet, no selector memory).
demoFigure = ancestor(demoAxes, 'figure');
delete(allchild(demoAxes));
set(demoAxes, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
    'CameraViewAngleMode','auto', 'AmbientLightColor', get(groot,'DefaultAxesAmbientLightColor'), ...
    'Color', get(groot,'DefaultAxesColor'));
figureColor = get(demoFigure, 'Color');
% (fcn_CarMesh3D_plotScene draws into the figure's current axes)
set(groot, 'CurrentFigure', demoFigure);
set(demoFigure, 'CurrentAxes', demoAxes);
fcn_CarMesh3D_plotScene(GroundExtent=[-20 120 -30 30], GridSpacing=10, FigNum=-1);
set(demoFigure, 'Color', figureColor);
hold(demoAxes, 'on');
patch(demoAxes, [-20 120 120 -20], [-3.6 -3.6 3.6 3.6], 0.01*[1 1 1 1], [0.35 0.36 0.38], 'EdgeColor','none');   % the road
line(demoAxes, [-20 120], [0 0], [0.02 0.02], 'Color', [0.95 0.85 0.3], 'LineWidth', 1.5);                     % its center line
crosswalkX = sceneData.CrosswalkX;
for stripeY = -3.2:0.8:3.2
    patch(demoAxes, crosswalkX([1 2 2 1]), stripeY + [-0.2 -0.2 0.2 0.2], 0.02*[1 1 1 1], [0.95 0.95 0.95], 'EdgeColor','none');
end
axis(demoAxes, 'equal');
axis(demoAxes, 'off');
% (fixed limits: the picture then does not depend on what is drawn)
set(demoAxes, 'XLim', [-20 120], 'YLim', [-30 30], 'ZLim', [-0.5 20], 'Projection', 'perspective', 'CameraViewAngle', sceneData.ViewAngle);
anchor = line(demoAxes, NaN, NaN, NaN, 'Visible', 'off', 'Tag', 'AnimateCar3D pedestriansGate anchor');
stored = struct('Anchor', anchor, 'PlayerState', [], 'SelectorHistory', {{}}, 'MeshSet', sceneData.MeshSet);
end % Ends fcn_INTERNAL_setUpScene

%% fcn_INTERNAL_pointCamera
function fcn_INTERNAL_pointCamera(demoAxes, egoX, viewAngle)
% The camera beside the road, south of it and a little behind the ego,
% looking ahead of it (as the demo always has), with a view angle of
% viewAngle degrees
set(demoAxes, 'CameraPosition', [egoX-6, -21, 8], 'CameraTarget', [egoX+13, 1, 0.5], 'CameraUpVector', [0 0 1], ...
    'CameraViewAngle', viewAngle);
end % Ends fcn_INTERNAL_pointCamera

%% fcn_INTERNAL_releaseScene
function fcn_INTERNAL_releaseScene(demoAxes)
% Cleans up the scene kept in the axes, if any: the scene player's
% graphics and its hidden scratch figure, and the state itself. Called by
% still panels (whose axes no longer hold the scene) and when the axes is
% deleted (the figure closed).
if ~isgraphics(demoAxes) || ~isappdata(demoAxes, 'demoGateScene')
    return
end
stored = getappdata(demoAxes, 'demoGateScene');
rmappdata(demoAxes, 'demoGateScene');
if ~isempty(stored.PlayerState)
    fcn_AnimateCar3D_playScene([], stored.MeshSet, PlayerState=stored.PlayerState, Action='clear', FigNum=-1);
end
if isgraphics(stored.Anchor)
    delete(stored.Anchor);
end
end % Ends fcn_INTERNAL_releaseScene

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
    tilePosition = [regionLeft + (columnNumber - 1)*cellWidth + 0.20*cellWidth, ...
        regionBottom + (numRows - rowNumber)*cellHeight + 0.24*cellHeight, ...
        0.74*cellWidth, 0.56*cellHeight];
    tileAxes(ith_tile) = axes(demoFigure, 'Units', 'normalized', 'Position', tilePosition, ...
        'Tag', 'demoPanels_tile', 'FontSize', 7, 'Box', 'on');
    hold(tileAxes(ith_tile), 'on'); % without hold, a plot would reset the tile, Tag included
end
end % Ends fcn_INTERNAL_makeTiles

%% fcn_INTERNAL_drawTopView
function stepLines = fcn_INTERNAL_drawTopView(demoAxes, sceneData)
% The goal panel: the scene from above, with every path: the road and
% crosswalk, the posts and buildings (gray), the gate's arm (yellow), the
% ego's path (blue, a dot where it stops) and each pedestrian's walk (its
% color, an arrow at the end)
fcn_INTERNAL_releaseScene(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 1, 1);
% (one tile: it takes the whole plot's place, so the long road reads)
set(tileAxes, 'FontSize', 9, 'Position', get(demoAxes, 'Position'));
patch(tileAxes, [-20 120 120 -20], [-3.6 -3.6 3.6 3.6], [0.35 0.36 0.38], 'EdgeColor', 'none');
plot(tileAxes, [-20 120], [0 0], '-', 'Color', [0.95 0.85 0.3], 'LineWidth', 1);
crosswalkX = sceneData.CrosswalkX;
for stripeY = -3.2:0.8:3.2
    patch(tileAxes, crosswalkX([1 2 2 1]), stripeY + [-0.2 -0.2 0.2 0.2], [0.95 0.95 0.95], 'EdgeColor', 'none');
end
postX = sceneData.PostX;
plot(tileAxes, [postX, postX], [-4.4*ones(size(postX)), 4.4*ones(size(postX))], 'o', 'MarkerSize', 3, ...
    'MarkerFaceColor', [0.35 0.35 0.38], 'MarkerEdgeColor', 'none');
patch(tileAxes, 20 + 12*[-1 1 1 -1], 16 + 6*[-1 -1 1 1], [0.75 0.70 0.62], 'EdgeColor', [0.4 0.4 0.4]);
patch(tileAxes, 70 + 15*[-1 1 1 -1], 17 + 7*[-1 -1 1 1], [0.62 0.66 0.72], 'EdgeColor', [0.4 0.4 0.4]);
text(tileAxes, 20, 16, 'building', 'HorizontalAlignment', 'center', 'FontSize', 8);
text(tileAxes, 70, 17, 'building', 'HorizontalAlignment', 'center', 'FontSize', 8);
gateX = sceneData.GateX;
plot(tileAxes, gateX, -4.0, 's', 'MarkerSize', 5, 'MarkerFaceColor', [0.35 0.35 0.38], 'MarkerEdgeColor', 'none');
plot(tileAxes, [gateX gateX], [-4.0 0], '-', 'Color', [0.85 0.70 0.05], 'LineWidth', 3);
text(tileAxes, gateX + 2, -6.5, 'gate', 'FontSize', 8);
text(tileAxes, mean(crosswalkX), -9.5, 'crosswalk', 'HorizontalAlignment', 'center', 'FontSize', 8);
% The ego's path, its start and where it stops
egoColor = [0.10 0.35 0.85];
plot(tileAxes, [sceneData.EgoX(1), sceneData.EgoX(end)], [-1.8 -1.8], '-', 'Color', egoColor, 'LineWidth', 2);
plot(tileAxes, sceneData.EgoX(end), -1.8, '>', 'MarkerSize', 6, 'MarkerFaceColor', egoColor, 'MarkerEdgeColor', 'none');
plot(tileAxes, sceneData.StopFront, -1.8, 'o', 'MarkerSize', 6, 'MarkerFaceColor', egoColor, 'MarkerEdgeColor', 'w');
text(tileAxes, sceneData.EgoX(1), -6.5, 'ego starts', 'FontSize', 8);
% Each pedestrian's walk
for ith_walker = 1:numel(sceneData.WalkerX)
    walkerY = sceneData.WalkerY{ith_walker};
    walkerColor = sceneData.WalkerColors(ith_walker,:);
    plot(tileAxes, sceneData.WalkerX(ith_walker)*[1 1], walkerY([1 end]), '-', 'Color', walkerColor, 'LineWidth', 1.2);
    if walkerY(end) > walkerY(1)
        arrowMarker = '^';
    else
        arrowMarker = 'v';
    end
    plot(tileAxes, sceneData.WalkerX(ith_walker), walkerY(end), arrowMarker, 'MarkerSize', 5, ...
        'MarkerFaceColor', walkerColor, 'MarkerEdgeColor', 'none');
end
axis(tileAxes, 'equal');
set(tileAxes, 'XLim', [-20 120], 'YLim', [-12 26]);
xlabel(tileAxes, 'x, along the road (m)');
ylabel(tileAxes, 'y (m)');
end % Ends fcn_INTERNAL_drawTopView

%% fcn_INTERNAL_drawMotions
function stepLines = fcn_INTERNAL_drawMotions(demoAxes, sceneData)
% The setup panel: the motions as written, over time: the ego's speed,
% each pedestrian's place across the road (the ego's lane shaded), and the
% gate arm's angle
fcn_INTERNAL_releaseScene(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 3, 3);
set(tileAxes, 'FontSize', 8);
endTime = sceneData.FrameTimes(end);

% The ego's speed
plot(tileAxes(1), sceneData.FrameTimes, sceneData.EgoSpeeds, '-', 'Color', [0.10 0.35 0.85], 'LineWidth', 1.5);
set(tileAxes(1), 'XLim', [0 endTime], 'YLim', [0 12]);
title(tileAxes(1), 'ego speed (m/s)', 'FontWeight', 'normal');

% The pedestrians' places across the road, against scene time
egoLaneY = sceneData.EgoLaneY;
patch(tileAxes(2), [0 endTime endTime 0], egoLaneY([1 1 2 2]), [0.80 0.87 1.00], 'EdgeColor', 'none');
text(tileAxes(2), endTime - 0.3, mean(egoLaneY), 'ego''s lane', 'HorizontalAlignment', 'right', 'FontSize', 7);
for ith_walker = 1:numel(sceneData.WalkerX)
    plot(tileAxes(2), sceneData.WalkerStarts(ith_walker) + sceneData.WalkTime, sceneData.WalkerY{ith_walker}, '-', ...
        'Color', sceneData.WalkerColors(ith_walker,:), 'LineWidth', 1.2);
end
set(tileAxes(2), 'XLim', [0 endTime], 'YLim', [-7 7]);
title(tileAxes(2), 'pedestrians: y across the road (m)', 'FontWeight', 'normal');

% The gate arm's angle
plot(tileAxes(3), sceneData.GateTime, -rad2deg(sceneData.GatePitch), '-', 'Color', [0.85 0.70 0.05], 'LineWidth', 1.5);
set(tileAxes(3), 'XLim', [0 endTime], 'YLim', [0 90]);
title(tileAxes(3), 'gate arm, degrees up', 'FontWeight', 'normal');
for ith_tile = 1:3
    xlabel(tileAxes(ith_tile), 'time (s)');
    grid(tileAxes(ith_tile), 'on');
end
end % Ends fcn_INTERNAL_drawMotions

%% fcn_INTERNAL_drawSummary
function stepLines = fcn_INTERNAL_drawSummary(demoAxes, sceneData)
% The summary panel: the ego's front along the road over time (blue).
% Left, at the crosswalk (gray band): each pedestrian's time in the ego's
% lane, drawn at its place in the crosswalk in its color. Right, the whole
% drive: the gate's arm (yellow while closed, dotted while rising).
fcn_INTERNAL_releaseScene(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 2, 2);
set(tileAxes, 'FontSize', 8);
egoColor = [0.10 0.35 0.85];
gateColor = [0.85 0.70 0.05];
crosswalkX = sceneData.CrosswalkX;
endTime = sceneData.FrameTimes(end);

% Left: at the crosswalk
leftAxes = tileAxes(1);
patch(leftAxes, [0 10 10 0], crosswalkX([1 1 2 2]), [0.88 0.88 0.88], 'EdgeColor', 'none');
text(leftAxes, 0.2, crosswalkX(2) + 0.6, 'crosswalk', 'FontSize', 7);
for ith_walker = 1:numel(sceneData.WalkerX)
    plot(leftAxes, sceneData.LaneTimes(ith_walker,:), sceneData.WalkerX(ith_walker)*[1 1], '-', ...
        'Color', sceneData.WalkerColors(ith_walker,:), 'LineWidth', 3);
end
plot(leftAxes, sceneData.FineTimes, sceneData.EgoFront, '-', 'Color', egoColor, 'LineWidth', 1.5);
plot(leftAxes, sceneData.LastLeaveTime, sceneData.FrontAtLastLeave, 'o', 'MarkerSize', 5, ...
    'MarkerFaceColor', egoColor, 'MarkerEdgeColor', 'none');
text(leftAxes, sceneData.LastLeaveTime + 0.2, sceneData.FrontAtLastLeave - 1.5, {'last one', 'out of lane'}, 'FontSize', 7);
text(leftAxes, 0.3, 27.5, 'ego''s front', 'Color', egoColor, 'FontSize', 7);
set(leftAxes, 'XLim', [0 10], 'YLim', [25 42]);
title(leftAxes, 'At the crosswalk', 'FontWeight', 'normal');
ylabel(leftAxes, 'x, along the road (m)');

% Right: the whole drive, and the gate
rightAxes = tileAxes(2);
patch(rightAxes, [0 endTime endTime 0], crosswalkX([1 1 2 2]), [0.88 0.88 0.88], 'EdgeColor', 'none');
plot(rightAxes, [0 sceneData.GateStartTime], sceneData.GateX*[1 1], '-', 'Color', gateColor, 'LineWidth', 3);
plot(rightAxes, [sceneData.GateStartTime sceneData.GateUpTime], sceneData.GateX*[1 1], ':', 'Color', gateColor, 'LineWidth', 2);
text(rightAxes, 0.3, sceneData.GateX + 5, 'gate arm down', 'FontSize', 7);
plot(rightAxes, sceneData.FineTimes, sceneData.EgoFront, '-', 'Color', egoColor, 'LineWidth', 1.5);
plot(rightAxes, sceneData.GateReachTime, sceneData.GateX, 'o', 'MarkerSize', 5, 'MarkerFaceColor', egoColor, 'MarkerEdgeColor', 'none');
text(rightAxes, sceneData.GateReachTime - 0.3, sceneData.GateX + 6, 'front at the gate', 'HorizontalAlignment', 'right', 'FontSize', 7);
text(rightAxes, 0.3, crosswalkX(2) + 5, 'crosswalk', 'FontSize', 7);
set(rightAxes, 'XLim', [0 endTime], 'YLim', [0 115]);
title(rightAxes, 'The whole drive', 'FontWeight', 'normal');
for ith_tile = 1:2
    xlabel(tileAxes(ith_tile), 'time (s)');
    grid(tileAxes(ith_tile), 'on');
end
end % Ends fcn_INTERNAL_drawSummary

%% fcn_INTERNAL_saveGif
function fcn_INTERNAL_saveGif(sceneData, gifFile)
% Plays every frame once into its own figure (800 x 450 pixels, white,
% the caption at the top, as the demo's GIF has always looked) and saves
% every second frame to gifFile, 0.2 s apart, with one fixed color map
sceneData.ViewAngle = 40;   % (the GIF's view, as it has always been)
gifFigure = figure('Position', [100 100 800 450], 'Color', 'w', 'Name', 'pedestriansGate GIF');
gifAxes = axes(gifFigure);
for ith_step = 1:numel(sceneData.FrameTimes)
    [~, frameInfo] = fcn_INTERNAL_drawStep(gifAxes, sceneData, ith_step);
    fcn_INTERNAL_setCaption(gifFigure, sprintf('t = %.1f s: %d pedestrians; ego speed %.1f m/s; gate arm at %.0f deg', ...
        frameInfo.Time, frameInfo.NumWalkers, sceneData.EgoSpeeds(ith_step), sceneData.GateAngles(ith_step)));
    drawnow;
    if mod(ith_step-1, 2) == 0
        gifFrame = (ith_step+1)/2;
        if gifFrame == 1
            firstImage = getframe(gifFigure);
            [~, firstColors] = rgb2ind(firstImage.cdata, 30, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:); sceneData.WalkerColors];   % at most 256 colors
        end
        fcn_INTERNAL_saveGifFrameFixedColors(gifFigure, gifFile, gifFrame, gifColorMap, 0.2);
    end
end
fcn_INTERNAL_releaseScene(gifAxes);
close(gifFigure);
end % Ends fcn_INTERNAL_saveGif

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
