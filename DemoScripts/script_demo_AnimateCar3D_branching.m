%% script_demo_AnimateCar3D_branching
% Demo: one vehicle splitting into ten decision branches. The ego drives
% straight for 2 s, then splits into ten possible paths, from a hard left
% to a hard right, all drawn at once. Each step is one display list built
% straight from the motions (no selector), drawn by the scene player.
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_branching
% To open it at a chosen panel (as the explanation file may ask), set
% demoStartPanel first (panel 3 is the animation):
%       demoStartPanel = 3; script_demo_AnimateCar3D_branching
%
% It shows its work as panels in one figure, played by
% fcn_AnimateCar3D_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. The animation plays at real time, one step per frame (0.1 s).
% It prints one line to the Command Window while it loads the car's mesh.
% It ends when the reader presses Close (or q, or Escape) or closes the
% figure.
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 3 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.0 (2026-12-16)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Steps 2 and 3 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, steps 2 and 3, for the
%   % demo menu (template v1.4 migration, W001). What it draws is
%   % unchanged. Files are found from the repo root, not the current
%   % folder; GIF saving is off by default (flagSaveGifs)
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The car is the demo car from fcn_AnimateCar3D_fillDemoMeshIDs (the
%   % 2009 Honda Fit Sport) instead of the 2013 Prius (W016, D018)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Demo script v2.0 (template v1.6, AnimateCar3D D023, D024): the demo
%   % is a list of panels played by fcn_AnimateCar3D_demoPanels: a goal
%   % panel (every path from above), a setup panel (the code, and the
%   % scene at 0 s), the animation (one panel, 0 to 6 s, so the step at
%   % the split shows the player reusing the ego's graphics), and a
%   % summary panel (each branch's heading and steering over time). The
%   % narration states a claim per panel; its numbers are computed from
%   % the motions.
% - The animation panel keeps its axes (KeepAxes): the scene is set up
%   % when the panel is entered, and each step only moves the vehicles and
%   % the path lines, so the reader can step back and forward or jump. The
%   % split and the end of the steering ramp are Marks on the progress bar.
% - Fixed the first frame showing no vehicle (W006): the old camera
%   % pointed 34 degrees away from the ego's start, outside its 25-degree
%   % view, so the car came into view only after about 1 s. The camera's
%   % view angle is now fitted to every point of every path.
% - The detail-levels figure and the van are gone: every vehicle here is
%   % drawn in full (tier 'near'), so the levels were never used. The
%   % ego's path before the split now leaves a line too (dark gray)
% - GIF saving (flagSaveGifs) plays the animation once, into its own
%   % figure, before the panels, with the new camera (the README's GIF is
%   % not remade until someone sets the flag)

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell in the narrated, assertion-evidence style: one figure, titled
%   % with the menu option (W002) (done 2026_12_17)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - No menu demo now shows a vehicle's detail levels (this demo showed
%   % them in a figure of its own, but never used them). A demo where the
%   % selector moves cars between levels as they get farther away could
%   % show them, and the levels' figure (fcn_AnimateCar3D_loadMeshes,
%   % FigNum) with it


%% Settings for this demo
secondsPerStill = 6;     % how long each still panel shows while playing

% The branches (EDIT HERE)
numBranches = 10;        % how many branches the ego splits into
splitTime = 2;           % when it splits, s
endTime = 6;             % when the animation ends, s
egoSpeed = 8;            % the speed of the ego and of every branch, m/s
maxCurvature = 1/16;     % the hardest turn's curvature, 1/m (left and right)
chosenBranch = 4;        % the branch drawn solid (the others see-through)
frameStep = 0.1;         % seconds of scene time per animation step (real time)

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
        || ~exist('fcn_AnimateCar3D_fillDisplayList','file') || ~exist('fcn_AnimateCar3D_fillBranchMotions','file') ...
        || ~exist('fcn_AnimateCar3D_loadMeshes','file') || ~exist('fcn_AnimateCar3D_fillDemoMeshIDs','file') ...
        || ~exist('fcn_CarMesh3D_plotVehicle','file') || ~exist('fcn_CarMesh3D_plotScene','file')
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
goalText = sprintf('%s: one vehicle splitting into ten decision branches', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
fprintf(1, 'Loading the car''s mesh (about 5 s)...\n');

% The car's mesh (the demo car, the 2009 Honda Fit Sport). Every vehicle
% here is drawn in full (tier 'near', the display list's default), so its
% detail levels are loaded but not used.
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();
carID = demoMeshIDs.Car;
meshSet = fcn_AnimateCar3D_loadMeshes({carID}, FigNum=-1);
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;

% The motions: the ego (the parent) drives straight until splitTime; then
% each branch starts at the ego's pose there and eases into its own steady
% curvature, from +maxCurvature (hard left) to -maxCurvature (hard right)
branchMotions = fcn_AnimateCar3D_fillBranchMotions(NumBranches=numBranches, SplitTime=splitTime, Duration=endTime, ...
    Speed=egoSpeed, MaxCurvature=maxCurvature, VehicleSpec=carSpec, FigNum=-1);

% Each branch's color, blue (left) to red (right); all see-through but the
% chosen one
fraction = linspace(0, 1, numBranches)';
branchColors = [0.15+0.75*fraction, 0.35*ones(numBranches,1), 0.9-0.75*fraction];
branchAlpha = 0.35*ones(numBranches,1);
branchAlpha(chosenBranch) = 1;

% Everything the panels draw, in one structure
sceneData.MeshSet = meshSet;
sceneData.CarID = carID;
sceneData.CarSize = meshSet.(matlab.lang.makeValidName(carID)).Size;   % [length width height], m
sceneData.Parent = branchMotions.Parent;
sceneData.Branches = branchMotions.Branches;
sceneData.BranchColors = branchColors;
sceneData.BranchAlpha = branchAlpha;
sceneData.ChosenBranch = chosenBranch;
sceneData.SplitTime = splitTime;
sceneData.FrameTimes = (0:frameStep:endTime)';
sceneData.GroundExtent = [-10 60 -30 30];
% The camera stands still, behind and to the right of the ego's start. Its
% view angle is fitted to every path when the scene is set up, so every
% vehicle is in view at every step (the old camera missed the ego's start)
sceneData.Camera = struct('Position', [-6 -36 26], 'Target', [24 0 0]);

% Numbers for the claims, from the motions
branches = branchMotions.Branches;
meanSteer = cell2mat(arrayfun(@(b) mean(b.SteerAngle, 2), branches(:)', 'UniformOutput', false));   % time x branch
rampRow = find(all(abs(meanSteer - meanSteer(end,:)) <= 0.01*abs(meanSteer(end,:)) + 1e-9, 2), 1);
sceneData.RampEndTime = branches(1).Time(rampRow);
endHeadings = arrayfun(@(b) rad2deg(b.Pose(end,3)), branches);
chosenTurn = fcn_INTERNAL_turnName(branches(chosenBranch).Curvature, maxCurvature);
splitFrame = find(sceneData.FrameTimes >= splitTime - 1e-9, 1);
rampFrame = find(sceneData.FrameTimes >= sceneData.RampEndTime - 1e-9, 1);
sceneData.Events = struct('Time', {splitTime, sceneData.RampEndTime}, ...
    'Text', {sprintf('the ego splits into %.0f branches', numBranches), 'every branch at its full steering'});

% The GIF for the README (only when asked for): the animation played once
% in its own figure, as before the panels came in
if flagSaveGifs
    fprintf(1, 'Saving the animation as a GIF in Images (about 30 s)...\n');
    gifFile = fullfile(repoRoot, 'Images', 'branching_tenChoices.gif');
    fcn_INTERNAL_saveGif(sceneData, gifFile);
end

%% The panels
% A goal panel (every path from above), a setup panel (the scene at 0 s),
% the animation (one step per frame, KeepAxes so each step only moves the
% vehicles and path lines), and a summary panel (heading and steering).
% (the two calls of each step, shortened: the script also gives each
% branch's wheel spin and steer angles)
listLine = ['displayList = fcn_AnimateCar3D_fillDisplayList(Time=t, Instance={branches.Instance}, MeshID=carID, Pose=poses, ' ...
    'Color=branchColors, Alpha=branchAlpha);   playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);'];

panels = fcn_INTERNAL_makePanel({ ...
    sprintf('Goal: show that one vehicle can be drawn as %.0f possible futures at once: the ego drives straight for %g s, then splits into %.0f decision branches, from a hard left to a hard right.', ...
    numBranches, splitTime, numBranches); ...
    sprintf('From above: the ego''s path before the split (dark gray), then each branch in its color, blue (hard left) to red (hard right); the chosen branch %.0f is drawn thicker.', chosenBranch); ...
    sprintf('The animation (panel 3) plays %g s at real time; the blue marks on its progress bar are the split (%.1f s) and the moment every branch reaches its full steering (%.1f s).', ...
    endTime, splitTime, sceneData.RampEndTime)}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawTopView(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Setup: each step is one display list, built straight from the motions (no selector here), and the scene player draws whatever the list holds.'; ...
    listLine; ...
    'Every car is a 2009 Honda Fit Sport, drawn in full (tier ''near''). Here, the scene at 0 s: the ego at its start, in view.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawBranchStep(demoAxes, sceneData, 1, false), [], true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('The ego drives straight at %g m/s for %g s, then splits into %.0f branches at once, each starting exactly at its pose: from a hard left (blue, radius %.0f m) to a hard right (red).', ...
    egoSpeed, splitTime, numBranches, 1/maxCurvature); ...
    sprintf('Branches are see-through except the chosen one (branch %.0f, %s, solid), and each leaves a line on the ground. At the split the player hands the ego''s graphics to one branch, and it keeps the graphics it hides for reuse.', ...
    chosenBranch, chosenTurn)}, ...
    numel(sceneData.FrameTimes), frameStep, @(demoAxes, stepIndex) fcn_INTERNAL_drawBranchStep(demoAxes, sceneData, stepIndex), ...
    [splitFrame rampFrame], true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('Summary: one display list a step, built straight from the motions, drew the ego and then its %.0f branches with one scene player, every vehicle in view from the first step.', numBranches); ...
    sprintf(['Notice: every branch leaves the split at the ego''s heading, ramps its steering in over %.1f s, then holds it, so its heading turns at a steady rate: ' ...
    'by %g s from %.0f degrees left (branch 1) to %.0f degrees right (branch %.0f).'], ...
    sceneData.RampEndTime - splitTime, endTime, endHeadings(1), -endHeadings(end), numBranches); ...
    ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSummary(demoAxes, sceneData));

%% Play the panels
fcn_AnimateCar3D_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnimateCar3D_branching', StartPanel=startPanel);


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

%% fcn_INTERNAL_turnName
function turnName = fcn_INTERNAL_turnName(curvature, maxCurvature)
% A branch's turn in words, from its curvature (positive is left)
if abs(curvature) < 0.2*maxCurvature
    strength = 'a slight';
elseif abs(curvature) < 0.5*maxCurvature
    strength = 'a gentle';
elseif abs(curvature) < 0.9*maxCurvature
    strength = 'a firm';
else
    strength = 'a hard';
end
if curvature >= 0
    turnName = [strength ' left'];
else
    turnName = [strength ' right'];
end
end % Ends fcn_INTERNAL_turnName

%% fcn_INTERNAL_drawBranchStep
function stepLines = fcn_INTERNAL_drawBranchStep(demoAxes, sceneData, frameIndex, flagStepLine)
% A 3D panel's drawing function: draws frame frameIndex of the animation
% into demoAxes, and returns one narration line (the time, the speed, what
% the player drew new or reused, and any event just past), or none if
% flagStepLine (optional, default true) is false.
%
% The scene's state (the player's state, the path lines, and a hidden
% anchor line) is kept in the axes (application data 'demoScene'). When
% the axes is fresh (the navigator cleared it on entering the panel, so
% the anchor is gone), the old player is cleaned up and the scene (ground,
% path lines, camera) is set up again. Then the display list for this
% frame's time is built straight from the motions, and the player moves
% the vehicles to it, forward, back or a jump. (There is no selector, so
% nothing is remembered from frame to frame but the graphics: any frame
% gives the same picture however it is reached.)
stored = getappdata(demoAxes, 'demoScene');
if isempty(stored) || ~isgraphics(stored.Anchor)
    fcn_INTERNAL_releaseScene(demoAxes);
    stored = fcn_INTERNAL_startScene(demoAxes, sceneData);
    % When the figure closes, the player's hidden scratch figure goes too
    set(demoAxes, 'DeleteFcn', @(axesHandle, ~) fcn_INTERNAL_releaseScene(axesHandle));
end
thisTime = sceneData.FrameTimes(frameIndex);
parent = sceneData.Parent;
branches = sceneData.Branches;
numBranches = numel(branches);
flagSplit = thisTime >= sceneData.SplitTime - 1e-9;

% The display list: the ego alone before the split, every branch after it
if ~flagSplit
    row = find(parent.Time <= thisTime + 1e-9, 1, 'last');
    displayList = fcn_AnimateCar3D_fillDisplayList(Time=thisTime, Instance=parent.Instance, MeshID=sceneData.CarID, ...
        Pose=parent.Pose(row,:), WheelSpin=parent.WheelSpin(row,:), SteerAngle=parent.SteerAngle(row,:), FigNum=-1);
else
    row = find(branches(1).Time <= thisTime + 1e-9, 1, 'last');
    poses = cell2mat(arrayfun(@(b) b.Pose(row,:), branches, 'UniformOutput', false));
    spins = cell2mat(arrayfun(@(b) b.WheelSpin(row,:), branches, 'UniformOutput', false));
    steers = cell2mat(arrayfun(@(b) b.SteerAngle(row,:), branches, 'UniformOutput', false));
    displayList = fcn_AnimateCar3D_fillDisplayList(Time=thisTime, Instance={branches.Instance}, MeshID=sceneData.CarID, ...
        Pose=poses, WheelSpin=spins, SteerAngle=steers, Color=sceneData.BranchColors, Alpha=sceneData.BranchAlpha, FigNum=-1);
end

% The path lines on the ground, up to this time: the ego's (up to the
% split) and, after the split, each branch's
parentRows = parent.Time <= min(thisTime, sceneData.SplitTime) + 1e-9;
set(stored.ParentLine, 'XData', parent.Pose(parentRows,1), 'YData', parent.Pose(parentRows,2), ...
    'ZData', 0.02*ones(nnz(parentRows),1));
for ith_branch = 1:numBranches
    if flagSplit
        branchRows = branches(ith_branch).Time <= thisTime + 1e-9;
    else
        branchRows = false(size(branches(ith_branch).Time));
    end
    set(stored.BranchLines(ith_branch), 'XData', branches(ith_branch).Pose(branchRows,1), ...
        'YData', branches(ith_branch).Pose(branchRows,2), 'ZData', 0.02*ones(nnz(branchRows),1));
end

% The player
if isempty(stored.PlayerState)
    % (a new player draws into its figure's current axes: make that ours)
    demoFigure = ancestor(demoAxes, 'figure');
    set(groot, 'CurrentFigure', demoFigure);
    set(demoFigure, 'CurrentAxes', demoAxes);
end
stored.PlayerState = fcn_AnimateCar3D_playScene(displayList, sceneData.MeshSet, PlayerState=stored.PlayerState, FigNum=-1);
setappdata(demoAxes, 'demoScene', stored);

if nargin >= 4 && ~flagStepLine
    stepLines = {};
    return
end
% One short line: the time and the speed, what the player drew new or
% reused at this step (if anything), and any event in the last second
if flagSplit
    stepText = sprintf('t = %.1f s;  %.0f branches, each at %.1f m/s', thisTime, numBranches, ...
        fcn_INTERNAL_speedAt(branches(1), thisTime));
else
    stepText = sprintf('t = %.1f s;  the ego at %.1f m/s', thisTime, fcn_INTERNAL_speedAt(parent, thisTime));
end
stats = stored.PlayerState.Stats;
if stats.NumCreated + stats.NumReused > 0
    stepText = sprintf('%s;  this step the player drew %.0f new and reused %.0f', stepText, stats.NumCreated, stats.NumReused);
end
events = sceneData.Events;
for ith_event = 1:numel(events)
    if thisTime >= events(ith_event).Time - 1e-9 && thisTime < events(ith_event).Time + 1 - 1e-9
        stepText = sprintf('%s;  %s', stepText, events(ith_event).Text);
    end
end
stepLines = {stepText};
end % Ends fcn_INTERNAL_drawBranchStep

%% fcn_INTERNAL_speedAt
function speedNow = fcn_INTERNAL_speedAt(motion, thisTime)
% A motion's speed at this time: the distance between the two poses
% around it over the time between them (the last step's speed at the end)
stepIndex = find(motion.Time(2:end) >= thisTime - 1e-9, 1);
if isempty(stepIndex)
    stepIndex = numel(motion.Time) - 1;
end
speedNow = hypot(motion.Pose(stepIndex+1,1) - motion.Pose(stepIndex,1), motion.Pose(stepIndex+1,2) - motion.Pose(stepIndex,2)) ...
    / (motion.Time(stepIndex+1) - motion.Time(stepIndex));
end % Ends fcn_INTERNAL_speedAt

%% fcn_INTERNAL_startScene
function stored = fcn_INTERNAL_startScene(demoAxes, sceneData)
% Sets up the 3D scene in demoAxes: the ground with grid lines, the path
% lines (empty for now), and the camera, its view angle fitted to every
% path. Nothing outside the axes changes (the figure keeps its color),
% except a band over the narration (fcn_INTERNAL_drawTextMask). Returns
% the state kept in the axes: a hidden anchor line (if it is gone, the
% axes was cleared), the path lines, and an empty player state.
demoFigure = ancestor(demoAxes, 'figure');
delete(allchild(demoAxes));
set(demoAxes, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
    'CameraViewAngleMode','auto', 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'), ...
    'Color',get(groot,'DefaultAxesColor'));
% (fcn_CarMesh3D_plotScene draws into the figure's current axes)
set(groot, 'CurrentFigure', demoFigure);
set(demoFigure, 'CurrentAxes', demoAxes);
figureColor = get(demoFigure, 'Color');
fcn_CarMesh3D_plotScene(GroundExtent=sceneData.GroundExtent, GridSpacing=5, FigNum=-1);
set(demoFigure, 'Color', figureColor);
axis(demoAxes, 'off');

% The path lines: the ego's in dark gray, each branch's in its color (the
% chosen one wider); their points are set at each step
stored.ParentLine = line(demoAxes, NaN, NaN, NaN, 'Color', [0.25 0.25 0.25], 'LineWidth', 2);
numBranches = numel(sceneData.Branches);
stored.BranchLines = gobjects(numBranches, 1);
for ith_branch = 1:numBranches
    stored.BranchLines(ith_branch) = line(demoAxes, NaN, NaN, NaN, 'Color', sceneData.BranchColors(ith_branch,:), ...
        'LineWidth', 1.5 + 1.5*(ith_branch == sceneData.ChosenBranch));
end

% The camera, fitted to every point of every path (and the car's height
% and length around each point), so every vehicle is in view at every step
pathXY = [sceneData.Parent.Pose(:,1:2); cell2mat(arrayfun(@(b) b.Pose(:,1:2), sceneData.Branches, 'UniformOutput', false))];
fcn_INTERNAL_fitCamera(demoAxes, sceneData.Camera.Position, sceneData.Camera.Target, pathXY, sceneData.CarSize);

% A hidden marker: if it is gone, the axes was cleared. (No points, so it
% never shows or changes the limits.)
stored.Anchor = line(demoAxes, NaN, NaN, NaN, 'Visible', 'off', 'Tag', 'AnimateCar3D branching anchor');
fcn_INTERNAL_drawTextMask(demoAxes);
stored.PlayerState = [];
stored.MeshSet = sceneData.MeshSet;
end % Ends fcn_INTERNAL_startScene

%% fcn_INTERNAL_fitCamera
function fcn_INTERNAL_fitCamera(axesHandle, cameraPosition, cameraTarget, pathXY, carSize)
% Places the camera at cameraPosition, looking near cameraTarget with z
% up, in perspective, with the smallest view angle (plus a margin) that
% keeps every path point in the axes' plot box. Each point stands for a
% car there: carSize = [length width height] m spreads it out around the
% point (by its length, either way, since a car points any way), so the
% whole car fits, not just its rear axle. The camera then turns a little,
% so the points sit in the middle of the picture (the target given is
% only a first guess).
%
% (The view angle spans the shorter side of the axes' plot box, so a
% point's sideways and up-down angles from the view direction are each
% compared with that side.)
reach = carSize(1);
[offsetX, offsetY, offsetZ] = ndgrid([-1 1]*reach, [-1 1]*reach, [0 carSize(3)]);
corners = [offsetX(:) offsetY(:) offsetZ(:)];
numPoints = size(pathXY, 1);
points = repmat([pathXY zeros(numPoints,1)], size(corners,1), 1) + kron(corners, ones(numPoints,1));
toPoints = points - cameraPosition;
targetDistance = norm(cameraTarget - cameraPosition);
forward = (cameraTarget - cameraPosition)/targetDistance;
for ith_turn = 1:4
    % The view's directions: forward, right and up on the screen
    rightward = cross(forward, [0 0 1]);
    rightward = rightward/norm(rightward);
    upward = cross(rightward, forward);
    depth = toPoints*forward';
    sideways = atan((toPoints*rightward')./depth);
    upDown = atan((toPoints*upward')./depth);
    % Turn toward the middle of the points' spread of angles
    forward = forward + tan((max(sideways) + min(sideways))/2)*rightward + tan((max(upDown) + min(upDown))/2)*upward;
    forward = forward/norm(forward);
end
cameraTarget = cameraPosition + targetDistance*forward;
rightward = cross(forward, [0 0 1]);
rightward = rightward/norm(rightward);
upward = cross(rightward, forward);
depth = toPoints*forward';
tanSideways = max(abs(toPoints*rightward')./depth);
tanUpDown = max(abs(toPoints*upward')./depth);
axesPixels = getpixelposition(axesHandle);
aspectRatio = axesPixels(3)/axesPixels(4);         % width over height
if aspectRatio >= 1
    tanHalfAngle = max(tanUpDown, tanSideways/aspectRatio);
else
    tanHalfAngle = max(tanSideways, tanUpDown*aspectRatio);
end
viewAngle = 2*atand(1.05*tanHalfAngle);
set(axesHandle, 'CameraPosition', cameraPosition, 'CameraTarget', cameraTarget, 'CameraUpVector', [0 0 1], ...
    'CameraViewAngle', viewAngle, 'Projection', 'perspective');
end % Ends fcn_INTERNAL_fitCamera

%% fcn_INTERNAL_drawTextMask
function fcn_INTERNAL_drawTextMask(demoAxes)
% A band of the figure's color over the 3D scene, from the top of the
% plot to the top of the figure. The ground seen from a camera above it
% spills past the top of the plot box, under the goal and narration text
% at the top of the figure; the band keeps that text on a plain
% background. It is an axes (Tag 'branching textMask', no ticks, clicks
% pass through) above the scene's axes; the text boxes stay above it. A
% still panel deletes it (fcn_INTERNAL_resetTo2D).
demoFigure = ancestor(demoAxes, 'figure');
maskAxes = findall(demoFigure, 'Type', 'axes', 'Tag', 'branching textMask');
if isempty(maskAxes)
    axesPosition = get(demoAxes, 'Position');           % normalized
    plotTop = axesPosition(2) + axesPosition(4);
    maskAxes = axes(demoFigure, 'Units', 'normalized', 'Position', [0 plotTop 1 1 - plotTop], ...
        'Color', get(demoFigure, 'Color'), 'XTick', [], 'YTick', [], 'XColor', 'none', 'YColor', 'none', 'Box', 'off', ...
        'Tag', 'branching textMask', 'HitTest', 'off', 'PickableParts', 'none', 'HandleVisibility', 'off');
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
    if exist('fcn_AnimateCar3D_playScene', 'file')
        fcn_AnimateCar3D_playScene([], stored.MeshSet, PlayerState=stored.PlayerState, Action='clear', FigNum=-1);
    elseif isgraphics(stored.PlayerState.ScratchAxes)
        % (the repo is no longer on the path, as when MATLAB quits after a
        % script that set the path: close the player's hidden scratch
        % figure directly)
        delete(ancestor(stored.PlayerState.ScratchAxes, 'figure'));
    end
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
delete(findall(ancestor(demoAxes, 'figure'), 'Type', 'axes', 'Tag', 'branching textMask'));
set(demoAxes, 'Projection','orthographic', 'CameraPositionMode','auto', 'CameraTargetMode','auto', ...
    'CameraUpVectorMode','auto', 'CameraViewAngleMode','auto', 'DataAspectRatioMode','auto', ...
    'PlotBoxAspectRatioMode','auto', 'XLimMode','auto', 'YLimMode','auto', 'ZLimMode','auto', ...
    'Visible','on', 'Color',get(groot,'DefaultAxesColor'), 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'));
view(demoAxes, 2);
end % Ends fcn_INTERNAL_resetTo2D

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
% The goal panel: every path from above: the ego's up to the split (dark
% gray), each branch in its color (the chosen one wider), the split point,
% and the names of the two outer branches and the chosen one at their ends
fcn_INTERNAL_resetTo2D(demoAxes);
stepLines = {};
parent = sceneData.Parent;
branches = sceneData.Branches;
numBranches = numel(branches);
plot(demoAxes, parent.Pose(:,1), parent.Pose(:,2), '-', 'Color', [0.25 0.25 0.25], 'LineWidth', 2);
for ith_branch = 1:numBranches
    branchColor = sceneData.BranchColors(ith_branch,:);
    plot(demoAxes, branches(ith_branch).Pose(:,1), branches(ith_branch).Pose(:,2), '-', 'Color', branchColor, ...
        'LineWidth', 1.5 + 1.5*(ith_branch == sceneData.ChosenBranch));
    plot(demoAxes, branches(ith_branch).Pose(end,1), branches(ith_branch).Pose(end,2), 'o', 'Color', branchColor, ...
        'MarkerFaceColor', branchColor, 'MarkerSize', 5);
    if ith_branch == 1 || ith_branch == numBranches || ith_branch == sceneData.ChosenBranch
        if ith_branch == sceneData.ChosenBranch
            labelText = sprintf('branch %.0f (chosen)', ith_branch);
        else
            labelText = sprintf('branch %.0f', ith_branch);
        end
        text(demoAxes, branches(ith_branch).Pose(end,1) + 1.5, branches(ith_branch).Pose(end,2), labelText, ...
            'Color', branchColor, 'FontSize', 9, 'VerticalAlignment', 'middle');
    end
end
plot(demoAxes, parent.Pose(end,1), parent.Pose(end,2), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6);
text(demoAxes, parent.Pose(end,1), parent.Pose(end,2) - 2, sprintf('split, %g s', sceneData.SplitTime), ...
    'FontSize', 9, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(demoAxes, parent.Pose(1,1), parent.Pose(1,2) + 2, 'ego start', 'FontSize', 9, 'Color', [0.25 0.25 0.25], ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
axis(demoAxes, 'equal');
xlim(demoAxes, [-3 62]);
ylim(demoAxes, [-24 24]);
xlabel(demoAxes, 'x (m)');
ylabel(demoAxes, 'y (m)');
grid(demoAxes, 'on');
end % Ends fcn_INTERNAL_drawTopView

%% fcn_INTERNAL_drawSummary
function stepLines = fcn_INTERNAL_drawSummary(demoAxes, sceneData)
% The summary panel: two tiles over time, each branch's heading and its
% steering (the mean of its front tires' angles), the ego in dark gray up
% to the split and each branch in its color (the chosen one wider)
fcn_INTERNAL_resetTo2D(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 2, 2);
parent = sceneData.Parent;
branches = sceneData.Branches;
numBranches = numel(branches);
tileValues = {@(motion) rad2deg(motion.Pose(:,3)), 'heading (degrees, left +)', 'Heading: a steady turn after the ramp'; ...
    @(motion) rad2deg(mean(motion.SteerAngle, 2)), 'steer angle (degrees, left +)', 'Steering: ramped in, then held'};
for ith_tile = 1:2
    thisAxes = tileAxes(ith_tile);
    valueOf = tileValues{ith_tile,1};
    plot(thisAxes, parent.Time, valueOf(parent), '-', 'Color', [0.25 0.25 0.25], 'LineWidth', 2);
    for ith_branch = 1:numBranches
        branchValues = valueOf(branches(ith_branch));
        plot(thisAxes, branches(ith_branch).Time, branchValues, '-', 'Color', sceneData.BranchColors(ith_branch,:), ...
            'LineWidth', 1.25 + 1.5*(ith_branch == sceneData.ChosenBranch));
        if ith_branch == 1 || ith_branch == numBranches || ith_branch == sceneData.ChosenBranch
            % (the number above a line that ends above zero, below one
            % that ends below it, so it never sits on its line)
            if branchValues(end) >= 0
                labelAlignment = 'bottom';
            else
                labelAlignment = 'top';
            end
            text(thisAxes, branches(ith_branch).Time(end) - 0.1, branchValues(end), sprintf('%.0f', ith_branch), ...
                'Color', sceneData.BranchColors(ith_branch,:), 'FontSize', 9, 'HorizontalAlignment', 'right', ...
                'VerticalAlignment', labelAlignment);
        end
    end
    xline(thisAxes, sceneData.SplitTime, ':', 'Color', [0.4 0.4 0.4]);
    xline(thisAxes, sceneData.RampEndTime, ':', 'Color', [0.4 0.4 0.4]);
    xlim(thisAxes, [0 branches(1).Time(end)]);
    grid(thisAxes, 'on');
    title(thisAxes, tileValues{ith_tile,3}, 'FontWeight', 'normal');
    xlabel(thisAxes, 'time (s)');
    ylabel(thisAxes, tileValues{ith_tile,2});
end
end % Ends fcn_INTERNAL_drawSummary

%% fcn_INTERNAL_saveGif
function fcn_INTERNAL_saveGif(sceneData, gifFile)
% The README's GIF: the animation in its own figure (number 4, as
% before), 800 x 450 pixels, with a caption, one GIF frame per animation
% step (0.1 s per GIF frame, real time), drawn by the panels' own drawing
% function, with one fixed color map. The figure is closed at the end.
figNum = 4;
gifFigure = figure(figNum);
clf(gifFigure);
set(gifFigure, 'Position', [100 100 800 450], 'Color', 'w');
gifAxes = axes(gifFigure, 'Units', 'normalized', 'Position', [0 0 1 0.88]);
gifColorMap = [];
for ith_frame = 1:numel(sceneData.FrameTimes)
    stepLines = fcn_INTERNAL_drawBranchStep(gifAxes, sceneData, ith_frame);
    stepText = strsplit(stepLines{1}, ';');
    fcn_INTERNAL_setCaption(gifFigure, stepText{1});
    drawnow;
    if ith_frame == 1
        % A GIF has only 256 colors. A fixed set (the first frame's 30
        % main colors, an even spread of 216, and the branch colors) keeps
        % the thin colored paths from turning gray.
        firstImage = getframe(gifFigure);
        [~, firstColors] = rgb2ind(firstImage.cdata, 30, 'nodither');
        [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
        gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:); sceneData.BranchColors];
    end
    fcn_INTERNAL_saveGifFrameFixedColors(gifFigure, gifFile, ith_frame, gifColorMap, 0.1);
end
fcn_INTERNAL_releaseScene(gifAxes);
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
