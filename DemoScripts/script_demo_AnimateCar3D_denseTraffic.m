%% script_demo_AnimateCar3D_denseTraffic
% Demo: dense traffic from one file, with a panning camera. 300 vehicles
% on a four-lane road, read from ONE long-format traffic file; only what
% the camera sees is drawn, each at the detail its size on screen calls
% for.
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_denseTraffic
% To open it at a chosen panel (as the explanation file may ask), set
% demoStartPanel first (panel 3 is the panning camera):
%       demoStartPanel = 3; script_demo_AnimateCar3D_denseTraffic
%
% It shows its work as panels in one figure, played by
% fcn_AnimateCar3D_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. The panning camera is one panel, one step per frame of 0.05 s
% of scene time (15 s in all). It prints two lines to the Command Window while
% it loads the traffic and chooses what to draw. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 6 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.0 (2026-12-16)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Step 6 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 6, for the demo menu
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
%   % panel (the road from above at one moment, each vehicle colored by
%   % how it is drawn, and the camera's view), a setup panel (every
%   % vehicle's X over time from the one file, and the code), the
%   % panning camera (one step per 0.05 s frame, KeepAxes so only
%   % the vehicles move), and a summary panel (how many vehicles were
%   % drawn at each step, and at which detail). The narration states a
%   % claim per panel. The scene, traffic, ego and camera are unchanged.
% - The selector runs first, for every step, with the camera given as a
%   % structure (its pose, view angle and the plot's size), so each step
%   % only moves the vehicles, in any order: the reader can step back and
%   % jump. The ego entering the view and passing its center are Marks
%   % on the progress bar.
% - Claims fixed against the data: the old text said the ego "enters the
%   % view and then leaves it"; it enters at 0.75 s and passes the center
%   % at 7.35 s, but is still in view when the traffic file ends (15 s).
%   % No traffic vehicle comes close enough to be drawn in full detail:
%   % only the ego is (it always is).
% - GIF saving (flagSaveGifs) plays the old figure once, as before, into
%   % its own figure, before the panels
% - Local functions copied from script_demo_AnimateCar3D_examples:
%   % fcn_INTERNAL_makePanel, fcn_INTERNAL_makeTiles
% - Checked again (verify pass): the vehicles drawn are counted with the
%   % ego, which is not in the traffic file, so the narration now says
%   % "the ego included" and counts out of 301; the goal panel names only
%   % the marks the data has (the ego never leaves the view in 15 s); the
%   % animation is not said to play at real time (a step takes about
%   % 0.1 s to draw, against 0.05 s of scene time)

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell in the narrated, assertion-evidence style: one figure, titled
%   % with the menu option (W002) (done 2026_12_17)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - The selector chooses what to draw for the plot's size when the demo
%   % opens (selectorAspectRatio, selectorPixels). If the reader makes
%   % the figure much wider, vehicles at the left and right edges of the
%   % view may be missing; a narrower or taller figure only draws a few
%   % more than needed


%% Settings for this demo
secondsPerStill = 6;     % how long each still panel shows while playing
egoSpeed = 13;           % m/s: the ego's steady speed
cameraSpeed = 6;         % m/s: how fast the camera pans along the road
frameStep = 0.05;        % s: scene time between frames (each frame shows this long)

% The selector picks what is in view for a plot of this shape and size
% (pixels): the plot box fcn_AnimateCar3D_demoPanels makes in its new
% figure of 760 x 720 pixels (608 wide, 296 high)
selectorAspectRatio = 608/296;
selectorPixels = 296;

% Save the animation as a GIF in the Images folder? (true rewrites the
% README's committed GIF; it plays the old figure once, about 1 minute,
% before the panels)
flagSaveGifs = false;
% (a script that remakes all the README's GIFs turns saving on by setting
% the environment variable MATLABFLAG_ANIMATECAR3D_SAVE_GIFS to '1')
if strcmp(getenv('MATLABFLAG_ANIMATECAR3D_SAVE_GIFS'), '1')
    flagSaveGifs = true;
end

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AnimateCar3D_demoPanels','file') || ~exist('fcn_AnimateCar3D_loadTrafficFile','file') ...
        || ~exist('fcn_AnimateCar3D_selectObjects','file') || ~exist('fcn_AnimateCar3D_playScene','file') ...
        || ~exist('fcn_AnimateCar3D_buildCatalog','file') || ~exist('fcn_CarMesh3D_plotVehicle','file')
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
goalText = sprintf('%s: dense traffic from one file, with a panning camera', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
fprintf(1, 'Loading the meshes and the traffic file (about 10 s)...\n');

% The vehicle meshes, with their detail levels
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
carID = demoMeshIDs.Car;
vanID = demoMeshIDs.Van;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, vanID, 'box'}, FigNum=-1);
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;
% Colored 2 m cubes every 20 m: fixed landmarks, so the camera's panning shows
staticScene = fcn_AnimateCar3D_loadStaticScene(fullfile(repoRoot,'Data','staticScene_cubeGrid.csv'));

% 300 vehicles on a four-lane road, read from ONE long-format traffic file
% (id, time, X, Y, yaw, plus a size: a few are trucks drawn as boxes)
numVehicles = 300;
trafficFile = fullfile(repoRoot,'Data','traffic_fourLaneRoad.csv');
if ~isfile(trafficFile)
    fcn_INTERNAL_writeDemoTraffic(trafficFile, numVehicles);
end
[trafficList, trafficMotions] = fcn_AnimateCar3D_loadTrafficFile(trafficFile, MeshID=carID);
carColors = [0.92 0.92 0.92; 0.70 0.71 0.74; 0.12 0.12 0.14; 0.75 0.12 0.10; 0.18 0.30 0.60; 0.45 0.47 0.50];
for ith_vehicle = 1:numel(trafficList)
    if ~isnan(trafficList(ith_vehicle).Size(1))
        trafficList(ith_vehicle).MeshID = 'box';          % trucks: boxes of their own size
        trafficList(ith_vehicle).Color = [0.85 0.85 0.80];
    else
        if mod(ith_vehicle,4)==0
            trafficList(ith_vehicle).MeshID = vanID;      % every fourth vehicle a van
        end
        trafficList(ith_vehicle).Color = carColors(mod(7*ith_vehicle, size(carColors,1))+1,:);
    end
end
numTrucks = sum(arrayfun(@(row) ~isnan(row.Size(1)), trafficList));
numFileRows = sum(arrayfun(@(motion) numel(motion.Time), trafficMotions));

% The ego drives at a steady speed in the free lane (y = -1.8)
frameTimes = (0:frameStep:15)';
egoDrive = fcn_INTERNAL_integrateMotion('ego', frameTimes, [-10 -1.8 0], 0, @(t) egoSpeed+0*t, @(t) 0*t, carSpec);
egoRow = fcn_AnimateCar3D_loadSceneList(struct('instance','ego','role','ego','meshID',carID,'color',[0.05 0.2 0.6]));
sceneList = [egoRow; trafficList];
% (Motions as a cell array: the ego's has wheels and lights, the
% traffic's only poses)
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=[{egoDrive}; num2cell(trafficMotions)], StaticScene=staticScene, ...
    CacheFile=fullfile(tempdir,'AnimateCar3D_demoTrafficCatalog.mat'));
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=250);

% The camera pans along the road, from behind and to the right of the
% road, looking ahead and across it
cameraX = 20 + cameraSpeed*frameTimes;
cameraPositions = [cameraX-30, -42*ones(size(cameraX)), 24*ones(size(cameraX))];
cameraTargets = [cameraX+25, zeros(size(cameraX)), zeros(size(cameraX))];
viewAngle = 42;   % degrees, across the plot's smaller side (its height)

% The selector, for every frame, in order (so its memory of each object's
% tier carries from frame to frame, as in forward play). The camera is
% given as a structure, so this needs no figure; the panel then only
% moves the vehicles to each frame's display list.
numFrames = numel(frameTimes);
fprintf(1, 'Choosing what to draw at each of the %.0f frames (about 10 s)...\n', numFrames);
displayLists = cell(numFrames, 1);
vehicleCounts = zeros(numFrames, 3);   % vehicles drawn [near middle far] at each frame
numCandidates = zeros(numFrames, 1);   % objects near enough to the camera to be looked at
egoScreenX = nan(numFrames, 1);        % the ego across the view: -1 left edge, 0 center, 1 right edge
selectorState = [];
for ith_frame = 1:numFrames
    cameraNow = struct('Position', cameraPositions(ith_frame,:), 'Target', cameraTargets(ith_frame,:), 'UpVector', [0 0 1], ...
        'ViewAngle', viewAngle, 'AspectRatio', selectorAspectRatio, 'Pixels', selectorPixels);
    [displayLists{ith_frame}, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, frameTimes(ith_frame), criteria, ...
        SelectorState=selectorState, Camera=cameraNow, MeshSet=meshSet, FigNum=-1);
    vehicleCounts(ith_frame,:) = fcn_INTERNAL_countVehicles(displayLists{ith_frame});
    numCandidates(ith_frame) = selectorState.Stats.NumCandidates;
    egoCenter = [egoDrive.Pose(ith_frame,1:2) + carSpec.Wheelbase/2*[cos(egoDrive.Pose(ith_frame,3)) sin(egoDrive.Pose(ith_frame,3))], 0.75];
    egoScreenX(ith_frame) = fcn_INTERNAL_screenX(cameraNow, egoCenter);
end

% The moments worth jumping to: the ego entering the view, passing its
% center, and leaving it (those that happen before the file ends), and
% the sentence that tells them
[events, egoStoryText, goalFrame] = fcn_INTERNAL_egoEvents(frameTimes, egoScreenX);
eventFrames = [events.Frame];
if egoSpeed > cameraSpeed
    overtakeText = sprintf('climbs faster than the view''s center (dashed, %.0f m/s), so it overtakes the camera', cameraSpeed);
else
    overtakeText = sprintf('climbs no faster than the view''s center (dashed, %.0f m/s), so it never overtakes the camera', cameraSpeed);
end
egoSpeeds = [hypot(diff(egoDrive.Pose(:,1)), diff(egoDrive.Pose(:,2)))./diff(egoDrive.Time); NaN];
egoSpeeds(end) = egoSpeeds(end-1);

% Everything the panels draw, in one structure
sceneData = struct();
sceneData.MeshSet = meshSet;
sceneData.Catalog = catalog;
sceneData.Criteria = criteria;
sceneData.FrameTimes = frameTimes;
sceneData.DisplayLists = displayLists;
sceneData.VehicleCounts = vehicleCounts;
sceneData.NumCandidates = numCandidates;
sceneData.NumVehicles = numel(trafficList);
sceneData.CameraPositions = cameraPositions;
sceneData.CameraTargets = cameraTargets;
sceneData.ViewAngle = viewAngle;
sceneData.SelectorAspectRatio = selectorAspectRatio;
sceneData.TrafficMotions = trafficMotions;
sceneData.TrafficList = trafficList;
sceneData.EgoDrive = egoDrive;
sceneData.EgoSpeeds = egoSpeeds;
sceneData.Events = events;
sceneData.GroundExtent = [-150 450 -90 90];
sceneData.LaneLineY = [-7.2 -3.6 0 3.6 7.2];
sceneData.GoalFrame = goalFrame;
sceneData.EgoScreenX = egoScreenX;

% The numbers the narration states, from the results above. (The counts
% include the ego, which is not in the file: so the totals are given out
% of the file's vehicles plus the ego.)
numDrawn = sum(vehicleCounts, 2);
if isempty(events)
    marksText = 'Then the camera pans along the road while the ego drives along it (panel 3).';
else
    eventTexts = {events.Text};
    if isscalar(eventTexts)
        joinedEvents = eventTexts{1};
    else
        joinedEvents = [strjoin(eventTexts(1:end-1), ', ') ' and ' eventTexts{end}];
    end
    marksText = sprintf('Then the camera pans along the road while the ego drives along it (panel 3); its blue marks on the progress bar are the moments %s.', joinedEvents);
end
goalCounts = vehicleCounts(goalFrame,:);
if max(vehicleCounts(:,1)) == 1
    % (the ego is always drawn in full detail; here no traffic vehicle
    % comes near enough to the camera to need it)
    nearText = 'only the ego was drawn in full detail (no traffic vehicle came close enough to the camera to need it)';
else
    nearText = sprintf('at most %.0f were drawn in full detail, the ego included', max(vehicleCounts(:,1)));
end

% A GIF for the README (only when asked for): the old figure, played once
if flagSaveGifs
    fprintf(1, 'Saving the panning camera as a GIF in Images (about 1 minute)...\n');
    fcn_INTERNAL_saveCameraPanGif(sceneData, fullfile(repoRoot,'Images','traffic_cameraPan.gif'), 7);
end

%% The panels
% A goal panel (the road from above at one moment), a setup panel (the one
% file, and the code), the panning camera (one step per frame,
% KeepAxes: the scene is set up when the panel is entered, and each
% step only moves the vehicles), and a summary panel (the counts drawn).
panels = fcn_INTERNAL_makePanel({ ...
    sprintf(['Goal: show that of the %.0f vehicles in one traffic file, only those the camera sees need drawing, each at the detail its size on screen calls for: ' ...
    'at t = %.1f s, %.0f vehicles, the ego included: %.0f in full detail, %.0f with a simpler mesh, %.0f merged into shared patches.'], sceneData.NumVehicles, frameTimes(goalFrame), ...
    sum(goalCounts), goalCounts(1), goalCounts(2), goalCounts(3)); ...
    'From above at that moment (Y stretched): vehicles out of view (gray), drawn merged into shared patches (yellow), drawn with a simpler mesh (orange), the ego in full detail (blue), the camera and the edges of its view (black).'; ...
    marksText}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawTopView(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf(['Setup: all %.0f vehicles come from one long-format file, one row per vehicle every 0.5 s (%.0f rows of id, time, X, Y, yaw; ' ...
    'a length, width and height for the %.0f trucks, drawn as boxes).'], sceneData.NumVehicles, numFileRows, numTrucks); ...
    '[trafficList, motions] = fcn_AnimateCar3D_loadTrafficFile(trafficFile);   then each step:   [displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, SelectorState=selectorState, Camera=gca);   playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);'; ...
    sprintf('Every car is a 2009 Honda Fit Sport, every fourth a van. Each vehicle''s X over time: the ego (blue, %.0f m/s, in the one free lane) %s.', egoSpeed, overtakeText)}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSpaceTime(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('The camera pans at %.0f m/s while the ego (dark blue) drives at %.0f m/s, so %s.', cameraSpeed, egoSpeed, egoStoryText); ...
    'Only vehicles in view are drawn: the ego in full detail (wheels, lights), up to 40 of the largest on screen with a simpler mesh, the rest merged into shared patches. The colored cubes are fixed landmarks, 20 m apart.'}, ...
    numFrames, frameStep, @(demoAxes, stepIndex) fcn_INTERNAL_drawTrafficStep(demoAxes, sceneData, stepIndex), ...
    unique(eventFrames), true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf(['Summary: at no step were more than %.0f of the %.0f vehicles (the %.0f in the file and the ego) drawn, and %s; ' ...
    'the others drawn had a simpler mesh or were merged into shared patches.'], max(numDrawn), sceneData.NumVehicles + 1, sceneData.NumVehicles, nearText); ...
    sprintf(['Notice: %.0f to %.0f vehicles are drawn at each step; %.0f to %.0f of them with a simpler mesh (the limit is %.0f), ' ...
    'and %.0f to %.0f merged into two shared patches (car shapes, and boxes for the trucks), which cost two graphics objects however many they hold.'], min(numDrawn), max(numDrawn), ...
    min(vehicleCounts(:,2)), max(vehicleCounts(:,2)), criteria.MiddleCount, min(vehicleCounts(:,3)), max(vehicleCounts(:,3))); ...
    ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawCounts(demoAxes, sceneData));

%% Play the panels
fcn_AnimateCar3D_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnimateCar3D_denseTraffic', StartPanel=startPanel);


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
% from step to step and only moves it (a 3D scenario), false otherwise.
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

%% fcn_INTERNAL_drawTrafficStep
function stepLines = fcn_INTERNAL_drawTrafficStep(demoAxes, sceneData, stepIndex)
% The panning camera's drawing function: brings the 3D scene to frame
% stepIndex, forward, back or a jump, and returns one narration line (the
% time, the ego's speed, the vehicles drawn, and any event just past).
%
% The scene's state is kept in the axes (application data
% 'demoTraffic'): a hidden anchor line and the scene player's state. When
% the anchor is gone (the navigator cleared the axes on entering the
% panel), the scene is set up again: the ground, lane lines and camera
% projection, and a new player. Each step then points the camera and
% moves the vehicles to that frame's display list (chosen in the work
% section, in order, so the selector's memory is the same as in forward
% play).
stored = getappdata(demoAxes, 'demoTraffic');
if isempty(stored) || ~isgraphics(stored.Anchor)
    fcn_INTERNAL_releaseTraffic(demoAxes);
    stored = fcn_INTERNAL_setUpTrafficScene(demoAxes, sceneData);
end
set(demoAxes, 'CameraPosition', sceneData.CameraPositions(stepIndex,:), 'CameraTarget', sceneData.CameraTargets(stepIndex,:), ...
    'CameraUpVector', [0 0 1], 'CameraViewAngle', sceneData.ViewAngle);
if isempty(stored.PlayerState)
    % (a new player draws into its figure's current axes: make that ours)
    demoFigure = ancestor(demoAxes, 'figure');
    set(groot, 'CurrentFigure', demoFigure);
    set(demoFigure, 'CurrentAxes', demoAxes);
end
stored.PlayerState = fcn_AnimateCar3D_playScene(sceneData.DisplayLists{stepIndex}, sceneData.MeshSet, ...
    PlayerState=stored.PlayerState, FigNum=-1);
setappdata(demoAxes, 'demoTraffic', stored);

% One short line: the time, the ego's speed, the vehicles drawn, then any
% event in the last 2 s (so a reader stepping one frame at a time still
% sees it)
thisTime = sceneData.FrameTimes(stepIndex);
counts = sceneData.VehicleCounts(stepIndex,:);
stepText = sprintf('t = %.1f s; ego speed %.1f m/s; vehicles drawn: %.0f in full detail, %.0f simpler, %.0f merged (of %.0f, the ego included)', ...
    thisTime, sceneData.EgoSpeeds(stepIndex), counts(1), counts(2), counts(3), sceneData.NumVehicles + 1);
for ith_event = 1:numel(sceneData.Events)
    if thisTime >= sceneData.Events(ith_event).Time - 1e-9 && thisTime < sceneData.Events(ith_event).Time + 2
        stepText = sprintf('%s;  %s', stepText, sceneData.Events(ith_event).Text);
    end
end
stepLines = {stepText};
end % Ends fcn_INTERNAL_drawTrafficStep

%% fcn_INTERNAL_setUpTrafficScene
function stored = fcn_INTERNAL_setUpTrafficScene(demoAxes, sceneData)
% Draws the fixed part of the 3D scene into demoAxes (the ground with its
% grid, the lane lines) and sets the camera's projection, as the old
% figure did. Returns the state kept between steps: a hidden anchor line
% (if it is gone, the axes was cleared) and an empty player state.
demoFigure = ancestor(demoAxes, 'figure');
delete(allchild(demoAxes));
set(demoAxes, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
    'CameraViewAngleMode','auto', 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'), ...
    'Color',get(groot,'DefaultAxesColor'), 'Visible', 'on');
% (fcn_CarMesh3D_plotScene draws into the figure's current axes)
set(groot, 'CurrentFigure', demoFigure);
set(demoFigure, 'CurrentAxes', demoAxes);
fcn_CarMesh3D_plotScene(GroundExtent=sceneData.GroundExtent, GridSpacing=10, FigNum=-1);
for laneLineY = sceneData.LaneLineY
    line(demoAxes, sceneData.GroundExtent(1:2), [laneLineY laneLineY], [0.02 0.02], 'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
end
axis(demoAxes, 'off');
set(demoAxes, 'XLim', sceneData.GroundExtent(1:2), 'YLim', sceneData.GroundExtent(3:4), 'ZLim', [-0.5 40], 'Projection', 'perspective');
% A hidden marker: if it is gone, the axes was cleared. (No points, so it
% never shows or changes limits.)
anchor = line(demoAxes, NaN, NaN, NaN, 'Visible', 'off', 'Tag', 'AnimateCar3D traffic anchor');
stored = struct('Anchor', anchor, 'PlayerState', [], 'MeshSet', sceneData.MeshSet);
setappdata(demoAxes, 'demoTraffic', stored);
% When the figure closes, the player's hidden scratch figure goes too
set(demoAxes, 'DeleteFcn', @(axesHandle, ~) fcn_INTERNAL_releaseTraffic(axesHandle));
end % Ends fcn_INTERNAL_setUpTrafficScene

%% fcn_INTERNAL_releaseTraffic
function fcn_INTERNAL_releaseTraffic(demoAxes)
% Cleans up the scene kept in the axes, if any: the scene player's
% graphics and its hidden scratch figure, and the anchor. Called by still
% panels (whose axes no longer hold the scene), before the scene is set up
% again, and when the axes is deleted (the figure closed).
if ~isgraphics(demoAxes) || ~isappdata(demoAxes, 'demoTraffic')
    return
end
stored = getappdata(demoAxes, 'demoTraffic');
rmappdata(demoAxes, 'demoTraffic');
if ~isempty(stored.PlayerState)
    fcn_AnimateCar3D_playScene([], stored.MeshSet, PlayerState=stored.PlayerState, Action='clear', FigNum=-1);
end
if isgraphics(stored.Anchor)
    delete(stored.Anchor);
end
end % Ends fcn_INTERNAL_releaseTraffic

%% fcn_INTERNAL_resetAxes2D
function fcn_INTERNAL_resetAxes2D(demoAxes)
% Puts the axes back to a plain 2D plot: a still panel after the 3D scene
% would otherwise keep its camera, perspective, equal axes and hidden box.
fcn_INTERNAL_releaseTraffic(demoAxes);
set(demoAxes, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
    'CameraViewAngleMode','auto', 'Projection','orthographic', 'DataAspectRatioMode','auto', ...
    'PlotBoxAspectRatioMode','auto', 'XLimMode','auto', 'YLimMode','auto', 'ZLimMode','auto', ...
    'Color',get(groot,'DefaultAxesColor'), 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'), 'Visible','on');
view(demoAxes, 2);
end % Ends fcn_INTERNAL_resetAxes2D

%% fcn_INTERNAL_drawTopView
function stepLines = fcn_INTERNAL_drawTopView(demoAxes, sceneData)
% The goal panel: the road from above at one moment (the frame where the
% ego passes the view's center). Every vehicle is a dot, colored by how
% it is drawn; the camera and the edges of its view are drawn in black.
% Y is stretched, so the four lanes can be told apart.
fcn_INTERNAL_resetAxes2D(demoAxes);
stepLines = {};
frameIndex = sceneData.GoalFrame;
thisTime = sceneData.FrameTimes(frameIndex);
displayList = sceneData.DisplayLists{frameIndex};
xRange = sceneData.GroundExtent(1:2);

% The lane lines
for laneLineY = sceneData.LaneLineY
    plot(demoAxes, xRange, [laneLineY laneLineY], '-', 'Color', [0.80 0.80 0.80], 'HandleVisibility', 'off');
end

% Every traffic vehicle at this time, gray (most are out of view)
numTraffic = numel(sceneData.TrafficMotions);
allXY = nan(numTraffic, 2);
for ith_vehicle = 1:numTraffic
    motion = sceneData.TrafficMotions(ith_vehicle);
    allXY(ith_vehicle,:) = [interp1(motion.Time, motion.Pose(:,1), thisTime), interp1(motion.Time, motion.Pose(:,2), thisTime)];
end
plot(demoAxes, allXY(:,1), allXY(:,2), 'o', 'MarkerSize', 3, 'Color', [0.70 0.70 0.70], 'MarkerFaceColor', [0.70 0.70 0.70], ...
    'DisplayName', 'not drawn (out of view)');

% The drawn traffic, by tier, from the frame's display list (a traffic
% vehicle in full detail, if any, in red)
[farXY, middleXY, nearXY] = fcn_INTERNAL_drawnPositions(displayList, false);
plot(demoAxes, farXY(:,1), farXY(:,2), 'o', 'MarkerSize', 4, 'Color', [0.75 0.60 0.05], 'MarkerFaceColor', [0.98 0.85 0.20], ...
    'DisplayName', 'merged into shared patches');
plot(demoAxes, middleXY(:,1), middleXY(:,2), 'o', 'MarkerSize', 5, 'Color', [0.60 0.25 0.05], 'MarkerFaceColor', [0.95 0.50 0.15], ...
    'DisplayName', 'simpler mesh');
if ~isempty(nearXY)
    plot(demoAxes, nearXY(:,1), nearXY(:,2), 'o', 'MarkerSize', 6, 'Color', [0.45 0.05 0.10], 'MarkerFaceColor', [0.85 0.10 0.15], ...
        'DisplayName', 'full detail');
end
egoPose = sceneData.EgoDrive.Pose(frameIndex,:);
plot(demoAxes, egoPose(1), egoPose(2), 's', 'MarkerSize', 8, 'Color', [0.05 0.20 0.60], 'MarkerFaceColor', [0.10 0.35 0.85], ...
    'DisplayName', 'ego: full detail');

% The camera, and the left and right edges of its view (on the ground,
% out to the selector's 250 m)
cameraXY = sceneData.CameraPositions(frameIndex,1:2);
lookXY = sceneData.CameraTargets(frameIndex,1:2) - cameraXY;
lookAngle = atan2(lookXY(2), lookXY(1));
halfWide = atan(tand(sceneData.ViewAngle/2)*sceneData.SelectorAspectRatio);
edgeLength = sceneData.Criteria.MaxDistance;
edgeX = cameraXY(1) + edgeLength*[cos(lookAngle + halfWide), 0, cos(lookAngle - halfWide)];
edgeY = cameraXY(2) + edgeLength*[sin(lookAngle + halfWide), 0, sin(lookAngle - halfWide)];
plot(demoAxes, edgeX, edgeY, '-k', 'LineWidth', 1, 'DisplayName', 'camera and the edges of its view');
plot(demoAxes, cameraXY(1), cameraXY(2), '^k', 'MarkerSize', 8, 'MarkerFaceColor', 'k', 'HandleVisibility', 'off');

set(demoAxes, 'XLim', xRange, 'YLim', [-48 14], 'Box', 'on');
grid(demoAxes, 'on');
xlabel(demoAxes, 'X (m)');
ylabel(demoAxes, 'Y (m, stretched)');
title(demoAxes, sprintf('t = %.1f s', thisTime));
legend(demoAxes);
end % Ends fcn_INTERNAL_drawTopView

%% fcn_INTERNAL_drawSpaceTime
function stepLines = fcn_INTERNAL_drawSpaceTime(demoAxes, sceneData)
% The setup panel: each vehicle's X over time, straight from the file:
% the one lane going the ego's way in green, the two lanes coming the
% other way in gray; the ego in thick blue, and the center of the
% camera's view as a dashed black line.
fcn_INTERNAL_resetAxes2D(demoAxes);
stepLines = {};
numTraffic = numel(sceneData.TrafficMotions);
flagSameWay = false(numTraffic, 1);
for ith_vehicle = 1:numTraffic
    flagSameWay(ith_vehicle) = cos(sceneData.TrafficMotions(ith_vehicle).Pose(1,3)) > 0;
end
% (each group as one line, with breaks between vehicles, for speed)
groupStyles = {false, [0.65 0.65 0.65], 'traffic coming the other way (2 lanes)'; ...
    true, [0.30 0.65 0.30], 'traffic going the ego''s way (1 lane)'};
for ith_group = 1:size(groupStyles, 1)
    members = find(flagSameWay == groupStyles{ith_group,1});
    groupT = [];
    groupX = [];
    for ith_member = members(:)'
        motion = sceneData.TrafficMotions(ith_member);
        groupT = [groupT; motion.Time(:); NaN]; %#ok<AGROW>
        groupX = [groupX; motion.Pose(:,1); NaN]; %#ok<AGROW>
    end
    plot(demoAxes, groupT, groupX, '-', 'Color', groupStyles{ith_group,2}, 'LineWidth', 0.5, 'DisplayName', groupStyles{ith_group,3});
end
plot(demoAxes, sceneData.EgoDrive.Time, sceneData.EgoDrive.Pose(:,1), '-', 'Color', [0.10 0.35 0.85], 'LineWidth', 2.5, ...
    'DisplayName', 'ego');
plot(demoAxes, sceneData.FrameTimes, sceneData.CameraTargets(:,1), '--k', 'LineWidth', 1.5, 'DisplayName', 'center of the camera''s view');
set(demoAxes, 'XLim', sceneData.FrameTimes([1 end]), 'YLim', [-400 700], 'Box', 'on');
grid(demoAxes, 'on');
xlabel(demoAxes, 'time (s)');
ylabel(demoAxes, 'X along the road (m)');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawSpaceTime

%% fcn_INTERNAL_drawCounts
function stepLines = fcn_INTERNAL_drawCounts(demoAxes, sceneData)
% The summary panel, two tiles: left, the vehicles drawn at each step
% against the number in the file; right, the vehicles drawn by detail
% (full detail, simpler mesh, merged), with the animation's marks (the
% ego entering the view, passing its center) as dotted lines.
fcn_INTERNAL_resetAxes2D(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 2, 2);
frameTimes = sceneData.FrameTimes;
counts = sceneData.VehicleCounts;

leftAxes = tileAxes(1);
plot(leftAxes, frameTimes([1 end]), sceneData.NumVehicles*[1 1], '--k', 'LineWidth', 1, 'DisplayName', 'in the file');
plot(leftAxes, frameTimes, sum(counts, 2), '-', 'Color', [0.10 0.35 0.85], 'LineWidth', 1.5, 'DisplayName', 'drawn');
set(leftAxes, 'XLim', frameTimes([1 end]), 'YLim', [0 1.1*sceneData.NumVehicles], 'FontSize', 9);
grid(leftAxes, 'on');
xlabel(leftAxes, 'time (s)');
ylabel(leftAxes, 'vehicles');
title(leftAxes, 'Drawn, of all in the file', 'FontWeight', 'normal');
legend(leftAxes, 'Location', 'southeast', 'FontSize', 8);

rightAxes = tileAxes(2);
tierStyles = {[0.85 0.10 0.15], 'full detail'; [0.95 0.50 0.15], 'simpler mesh'; [0.85 0.70 0.10], 'merged'};
for ith_tier = 1:3
    plot(rightAxes, frameTimes, counts(:,ith_tier), '-', 'Color', tierStyles{ith_tier,1}, 'LineWidth', 1.5, 'DisplayName', tierStyles{ith_tier,2});
end
yTop = max(10, ceil(1.15*max(counts(:))/5)*5);
for ith_event = 1:numel(sceneData.Events)
    plot(rightAxes, sceneData.Events(ith_event).Time*[1 1], [0 yTop], ':', 'Color', [0.05 0.27 0.49], 'HandleVisibility', 'off');
end
set(rightAxes, 'XLim', frameTimes([1 end]), 'YLim', [0 yTop], 'FontSize', 9);
grid(rightAxes, 'on');
xlabel(rightAxes, 'time (s)');
ylabel(rightAxes, 'vehicles drawn');
title(rightAxes, 'By detail (dotted: the marks)', 'FontWeight', 'normal');
legend(rightAxes, 'Location', 'best', 'FontSize', 8);
end % Ends fcn_INTERNAL_drawCounts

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

%% fcn_INTERNAL_countVehicles
function counts = fcn_INTERNAL_countVehicles(displayList)
% How many vehicles (the ego and the traffic, not the cubes) a display
% list draws at each detail: [near middle far]
[farXY, middleXY, nearXY] = fcn_INTERNAL_drawnPositions(displayList, true);
counts =[size(nearXY,1), size(middleXY,1), size(farXY,1)];
end % Ends fcn_INTERNAL_countVehicles

%% fcn_INTERNAL_drawnPositions
function [farXY, middleXY, nearXY] = fcn_INTERNAL_drawnPositions(displayList, flagIncludeEgo)
% The [x y] of each vehicle (the traffic, and the ego if flagIncludeEgo
% is true; not the cubes) a display list draws, by detail: far (merged),
% middle, near
nearXY = zeros(0, 2);
middleXY = zeros(0, 2);
farXY = zeros(0, 2);
if ~isempty(displayList.Objects)
    objectNames = {displayList.Objects.Instance};
    flagVehicle = startsWith(objectNames, 'traffic_') | (flagIncludeEgo & strcmp(objectNames, 'ego'));
    objectTiers = {displayList.Objects.Tier};
    objectPoses = reshape([displayList.Objects.Pose], 6, [])';
    nearXY = objectPoses(flagVehicle & strcmp(objectTiers, 'near'), 1:2);
    middleXY = objectPoses(flagVehicle & strcmp(objectTiers, 'middle'), 1:2);
end
if ~isempty(displayList.Boxes) && ~isempty(displayList.Boxes.Instance)
    flagVehicle = startsWith(displayList.Boxes.Instance, 'traffic_') | (flagIncludeEgo & strcmp(displayList.Boxes.Instance, 'ego'));
    farXY = displayList.Boxes.Pose(flagVehicle(:), 1:2);
end
end % Ends fcn_INTERNAL_drawnPositions

%% fcn_INTERNAL_screenX
function screenX = fcn_INTERNAL_screenX(camera, point)
% Where a point is across the camera's view: -1 at the left edge, 0 in
% the middle, 1 at the right edge (beyond 1 or -1: out of view; NaN:
% behind the camera or above or below the view). The view's half angle
% across is found from the half angle up and down (the plot's height) and
% the plot's shape, as the selector does.
forward = camera.Target - camera.Position;
forward = forward/norm(forward);
rightward = cross(forward, camera.UpVector);
rightward = rightward/norm(rightward);
upward = cross(rightward, forward);
offset = point - camera.Position;
depth = dot(offset, forward);
tanHalfHigh = tand(camera.ViewAngle/2);
tanHalfWide = tanHalfHigh*camera.AspectRatio;
if depth <= 0 || abs(dot(offset, upward)/depth) > tanHalfHigh
    screenX = NaN;
else
    screenX = (dot(offset, rightward)/depth)/tanHalfWide;
end
end % Ends fcn_INTERNAL_screenX

%% fcn_INTERNAL_egoEvents
function [events, storyText, goalFrame] = fcn_INTERNAL_egoEvents(frameTimes, screenX)
% The moments worth jumping to, from where the ego is across the view at
% each frame (screenX, from fcn_INTERNAL_screenX): the first frame it is
% in view, the frame it passes the view's center, and the first frame
% after that it is out of view. Each event has its Time (s), Frame and a
% short Text. storyText tells them in one phrase, for the narration
% ("the ego enters the view at the left (t = 0.8 s), ..."), and goalFrame
% is the frame the goal panel shows (the center crossing if there is one).
numFrames = numel(frameTimes);
events = struct('Time', {}, 'Frame', {}, 'Text', {});
flagInView = abs(screenX) <= 1;   % (NaN: not in view)
sideNames = {'left', 'right'};
enterFrame = find(flagInView, 1);
if isempty(enterFrame)
    storyText = 'the ego never comes into view';
    goalFrame = ceil(numFrames/2);
    return
end
if enterFrame == 1
    storyParts = {'the ego is in view from the start'};
else
    storyParts = {sprintf('the ego enters the view at the %s (t = %.1f s)', sideNames{(screenX(enterFrame) > 0) + 1}, frameTimes(enterFrame))};
    events(end+1) = struct('Time', frameTimes(enterFrame), 'Frame', enterFrame, 'Text', 'the ego enters the view');
end
goalFrame = enterFrame;
% (the center: the first frame, in view, on the other side of it from the
% frame before)
centerFrame = find(flagInView(2:end) & flagInView(1:end-1) & sign(screenX(2:end)) ~= sign(screenX(1:end-1)), 1) + 1;
if ~isempty(centerFrame)
    storyParts{end+1} = sprintf('passes its center (t = %.1f s)', frameTimes(centerFrame));
    events(end+1) = struct('Time', frameTimes(centerFrame), 'Frame', centerFrame, 'Text', 'the ego passes the view''s center');
    goalFrame = centerFrame;
end
leaveFrame = find(~flagInView & (1:numFrames)' > goalFrame, 1);
if isempty(leaveFrame)
    storyParts{end+1} = sprintf('is still in view when the file ends (t = %.0f s), %.0f%% of the way from the center to the %s edge', ...
        frameTimes(end), 100*abs(screenX(end)), sideNames{(screenX(end) > 0) + 1});
else
    storyParts{end+1} = sprintf('leaves it at the %s (t = %.1f s)', sideNames{(screenX(leaveFrame-1) > 0) + 1}, frameTimes(leaveFrame));
    events(end+1) = struct('Time', frameTimes(leaveFrame), 'Frame', leaveFrame, 'Text', 'the ego leaves the view');
end
% (the parts joined by commas, with "and" before the last)
if isscalar(storyParts)
    storyText = storyParts{1};
else
    storyText = [strjoin(storyParts(1:end-1), ', ') ', and ' storyParts{end}];
end
end % Ends fcn_INTERNAL_egoEvents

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

%% fcn_INTERNAL_writeDemoTraffic
function fcn_INTERNAL_writeDemoTraffic(fileName, Nvehicles)
% Writes the demo traffic file: Nvehicles on three lanes of a four-lane
% road (the ego's lane, y = -1.8, is left free), 15 s at 2 Hz, in long
% format; about one in eight is a truck (with a size)
randomStream = RandStream('mt19937ar', 'Seed', 2026);
laneY = [-5.4 1.8 5.4];
direction = [1 -1 -1];
timeSteps = (0:0.5:15)';
rows = cell(Nvehicles,1);
for ith_vehicle = 1:Nvehicles
    lane = randi(randomStream, 3);
    startX = -150 + 600*rand(randomStream);
    speed = 8 + 7*rand(randomStream);
    x = startX + direction(lane)*speed*timeSteps;
    yaw = (direction(lane)<0)*pi*ones(size(timeSteps));
    if rand(randomStream) < 0.125
        vehicleSize = repmat([12 2.5 3.8], numel(timeSteps), 1);
    else
        vehicleSize = nan(numel(timeSteps), 3);
    end
    rows{ith_vehicle} = [ith_vehicle*ones(size(timeSteps)), timeSteps, x, laneY(lane)*ones(size(timeSteps)), yaw, vehicleSize];
end
allRows = vertcat(rows{:});
trafficTable = array2table(allRows, 'VariableNames', {'id','time','X','Y','yaw','length','width','height'});
writetable(trafficTable, fileName);
end % Ends fcn_INTERNAL_writeDemoTraffic

%% fcn_INTERNAL_saveCameraPanGif
function fcn_INTERNAL_saveCameraPanGif(sceneData, gifFile, figNum)
% The README's GIF, as the demo made it before its panels: the old figure
% (800 x 450 pixels, a caption at the top), played once with the selector
% following this figure's own camera, every third frame saved with one
% fixed color map. The figure is closed at the end.
figureHandle = figure(figNum);
clf(figureHandle);
set(figureHandle, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=sceneData.GroundExtent, GridSpacing=10, FigNum=figNum);
axesHandle = get(figureHandle, 'CurrentAxes');
axis(axesHandle, 'off');
for laneLineY = sceneData.LaneLineY
    line(axesHandle, sceneData.GroundExtent(1:2), [laneLineY laneLineY], [0.02 0.02], 'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
end
set(axesHandle, 'Projection', 'perspective');
playerState = [];
selectorState = [];
gifFrame = 0;
gifColorMap = [];
for ith_step = 1:numel(sceneData.FrameTimes)
    t = sceneData.FrameTimes(ith_step);
    set(axesHandle, 'CameraPosition', sceneData.CameraPositions(ith_step,:), 'CameraTarget', sceneData.CameraTargets(ith_step,:), ...
        'CameraViewAngle', sceneData.ViewAngle);
    [displayList, selectorState] = fcn_AnimateCar3D_selectObjects(sceneData.Catalog, t, sceneData.Criteria, ...
        SelectorState=selectorState, Camera=axesHandle, MeshSet=sceneData.MeshSet);
    playerState = fcn_AnimateCar3D_playScene(displayList, sceneData.MeshSet, PlayerState=playerState, FigNum=figNum);
    stats = selectorState.Stats;
    fcn_INTERNAL_setCaption(figureHandle, sprintf('t = %.1f s: %d candidates; drawn %d near, %d middle, %d far (merged)', t, ...
        stats.NumCandidates, stats.NumNear, stats.NumMiddle, stats.NumFar));
    drawnow;
    if mod(ith_step-1,3)==0
        gifFrame = gifFrame + 1;
        if gifFrame==1
            firstImage = getframe(figureHandle);
            [~, firstColors] = rgb2ind(firstImage.cdata, 40, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:)];
        end
        fcn_INTERNAL_saveGifFrameFixedColors(figureHandle, gifFile, gifFrame, gifColorMap, 0.15);
    end
end
fcn_AnimateCar3D_playScene([], sceneData.MeshSet, PlayerState=playerState, Action='clear');
close(figureHandle);
end % Ends fcn_INTERNAL_saveCameraPanGif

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
