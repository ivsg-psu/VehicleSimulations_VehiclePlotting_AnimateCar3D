%% script_demo_AnimateCar3D_pathLines
% Demo: path lines, the defaults and some options. Path lines on the
% ground show where each object has been (a trail) and where it will go (a
% preview). The selector lists them (displayList.Paths) and the scene
% player draws them; the display criteria say how. The same scene plays
% twice: (a) with the default path lines, (b) with thin previews, ribbons
% with a center line, a color per branch, and markers on both.
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_pathLines
% To open it at a chosen panel (as the explanation file may ask), set
% demoStartPanel first (panel 3 is (a), the defaults; panel 4 is (b), the
% options):
%       demoStartPanel = 4; script_demo_AnimateCar3D_pathLines
%
% It shows its work as panels in one figure, played by
% fcn_AnimateCar3D_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. Each animation is one panel that plays at real time, one step per
% 0.1 s, so the whole demo takes about 35 s. It prints nothing to the
% Command Window. It ends when the reader presses Close (or q, or Escape)
% or closes the figure.
%
% This script was written on 2026_11_20 by S. Brennan (drafted with
% Claude), as step 9 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.0 (2026-12-16)

% REVISION HISTORY:
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - Step 9 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 9, for the demo menu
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
%   % is a list of panels in one figure, played by
%   % fcn_AnimateCar3D_demoPanels, instead of two figures side by side: a
%   % goal panel (the paths from above), a setup panel (the ego's speed,
%   % colored as its path line, with its two markers), one animation panel
%   % for (a) the defaults and one for (b) the options (one step per
%   % 0.1 s, real time, KeepAxes so only the vehicles and lines move;
%   % marks at the markers, the van's split and full speed), and a summary
%   % panel ((a) and (b) side by side at 4 s). The narration states a
%   % claim per panel
% - The scene is drawn a frame at a time from its parts (the catalog, the
%   % selector, the scene player), so the reader can step back or jump:
%   % the selector's memory after each frame is kept, so a frame shown out
%   % of order matches forward play (as fcn_AnimateCar3D_drawScenarioFrame
%   % does for a scenario)
% - The narration now says that (a) is the defaults plus PathRoles={'ego'}
%   % (by default the ego's path is not drawn) and MarkerStyles
% - GIF saving (flagSaveGifs) draws each side into its own figure (9 and
%   % 10) with the panels' own drawing function and joins them side by
%   % side, as before: every 0.2 s, 0.15 s per GIF frame
% - The summary's two 3D tiles each sit in a borderless panel, which cuts
%   % off the perspective ground that would otherwise spill onto the
%   % other tile

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell in the narrated, assertion-evidence style: one figure, titled
%   % with the menu option (W002) (done 2026_12_17)


%% Settings for this demo
secondsPerStill = 6;     % how long each still panel shows while playing
frameStep = 0.1;         % seconds of the scene per animation frame (each frame shows this long: real time)
summaryTime = 4;         % the moment the summary shows (a) and (b) side by side, seconds

% Save the animation as a GIF in the Images folder? (true rewrites the
% README's committed GIF; it draws both sides once, about 30 s, before the
% panels)
flagSaveGifs = false;
% (a script that remakes all the README's GIFs turns saving on by setting
% the environment variable MATLABFLAG_ANIMATECAR3D_SAVE_GIFS to '1')
if strcmp(getenv('MATLABFLAG_ANIMATECAR3D_SAVE_GIFS'), '1')
    flagSaveGifs = true;
end

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AnimateCar3D_demoPanels','file') || ~exist('fcn_AnimateCar3D_playScene','file') ...
        || ~exist('fcn_AnimateCar3D_selectObjects','file') || ~exist('fcn_AnimateCar3D_fillDisplayCriteria','file') ...
        || ~exist('fcn_AnimateCar3D_buildCatalog','file') || ~exist('fcn_AnimateCar3D_loadMeshes','file') ...
        || ~exist('fcn_CarMesh3D_plotScene','file') || ~exist('fcn_CarMesh3D_plotVehicle','file')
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
goalText = sprintf('%s: path lines, the defaults and some options', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The vehicle meshes, with their detail levels
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
carID = demoMeshIDs.Car;
vanID = demoMeshIDs.Van;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, vanID, 'box'}, FigNum=-1);

% The scene. The ego speeds up from 8 to 14 m/s in the right lane (y =
% -1.8 m); its motion carries its speed (PathColor, a value at each
% instant) and two markers (PathMarker: style 1 at 2 s, style 2 at 5 s)
% for its path line. A van ahead in the left lane (y = 1.8 m) drives at
% 10 m/s, and at 3 s splits into three branches: keep its lane, move
% left, or cut in.
pathTime = (0:0.1:8)';
pathSpeed = 8 + 6*min(pathTime/6, 1);
pathX = cumtrapz(pathTime, pathSpeed);
egoMarker = zeros(size(pathTime));
egoMarker(abs(pathTime-2) < 1e-9) = 1;
egoMarker(abs(pathTime-5) < 1e-9) = 2;
egoPath = struct('Instance','ego', 'Time',pathTime, 'Pose',[pathX, -1.8*ones(size(pathTime)), zeros(size(pathTime))], ...
    'WheelSpin',repmat(pathX/0.317,1,4), 'PathColor',pathSpeed, 'PathMarker',egoMarker);
smoothStep = @(u) min(1,max(0,u)).^2.*(3 - 2*min(1,max(0,u)));
parentTime = (0:0.1:3)';
vanPath = struct('Instance','van', 'Time',parentTime, 'Pose',[22+10*parentTime, 1.8*ones(size(parentTime)), zeros(size(parentTime))]);
branchTime = (3:0.1:8)';
branchY = {1.8*ones(size(branchTime)), 1.8 + 3.6*smoothStep((branchTime-3)/2.5), 1.8 - 3.6*smoothStep((branchTime-3)/2)};
pathMotions = {egoPath, vanPath};
for ith_branch = 1:3
    pathMotions{end+1} = struct('Instance',sprintf('van_branch%d',ith_branch), 'Time',branchTime, ...
        'Pose',[22+10*branchTime, branchY{ith_branch}, atan2(gradient(branchY{ith_branch}, branchTime), 10*ones(size(branchTime)))]); %#ok<SAGROW>
end
pathRows = struct('instance',{'ego','van','van_branch1','van_branch2','van_branch3'}, ...
    'role',{'ego','confederate','confederate','confederate','confederate'}, 'meshID',{carID,vanID,vanID,vanID,vanID}, ...
    'branchOf',{'','','van','van','van'}, 'branchID',{0,0,1,2,3});
catalog = fcn_AnimateCar3D_buildCatalog(fcn_AnimateCar3D_loadSceneList(pathRows), Motions=pathMotions);

% The two sets of display criteria: (a) the defaults, plus PathRoles so
% the ego's path is drawn too, and the two marker styles; (b) the same,
% with four options more
markerStyles = {{'Marker','o','MarkerSize',8}, {'Marker','s','MarkerSize',12,'Color',[0.8 0 0.8],'MarkerFaceColor',[0.8 0 0.8]}};
criteriaDefaults = fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={'ego'}, MarkerStyles=markerStyles);
criteriaOptions = fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={'ego'}, MarkerStyles=markerStyles, PathPreview='thin', ...
    PathLineType='ribbonAndLine', PathColorPolicy='branch', MarkerOn='both');

% The frames, and the moments worth jumping to (the panels' marks)
frameTimes = (0:frameStep:pathTime(end))';
eventTimes = [2 3 5 6];
eventTexts = {'ego: marker 1 (circle) at 2 s', 'van: splits into three branches', 'ego: marker 2 (square) at 5 s', 'ego: reaches 14 m/s'};
eventFrames = zeros(size(eventTimes));
for ith_event = 1:numel(eventTimes)
    eventFrames(ith_event) = find(frameTimes >= eventTimes(ith_event) - 1e-9, 1);
end

% What the drawing functions need, in one structure
sceneData.Catalog = catalog;
sceneData.MeshSet = meshSet;
sceneData.Motions = pathMotions;
sceneData.FrameTimes = frameTimes;
sceneData.EgoTime = pathTime;
sceneData.EgoX = pathX;
sceneData.EgoSpeed = pathSpeed;
sceneData.EgoMarker = egoMarker;
sceneData.MarkerStyles = markerStyles;
sceneData.PathColormap = criteriaDefaults.PathColormap;
sceneData.EventTimes = eventTimes;
sceneData.EventTexts = eventTexts;
sceneData.SummaryFrame = find(frameTimes >= summaryTime - 1e-9, 1);

% The GIF for the README (only when asked for): both sides drawn into one
% figure, every 0.2 s, as before the panels came in
if flagSaveGifs
    fprintf(1, 'Saving the animation as a GIF in Images (about 30 s)...\n');
    gifFile = fullfile(repoRoot, 'Images', 'pathLines_options.gif');
    fcn_INTERNAL_saveGif(sceneData, {criteriaDefaults, criteriaOptions}, gifFile);
end

%% The panels
% A goal panel (the paths from above), a setup panel (the ego's speed and
% markers), one animation panel for each set of criteria (one step per
% frame, KeepAxes: the scene is set up when the panel is entered, and each
% step only moves the vehicles and their lines), and a summary panel.
criteriaCode = 'criteria = fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={''ego''}, MarkerStyles=markerStyles';
panels = fcn_INTERNAL_makePanel({ ...
    'Goal: show that path lines on the ground show where each object has been (a trail) and where it will go (a preview), and that a few display criteria change how they are drawn.'; ...
    'From above: the ego (blue) speeds up in the right lane; a van ahead in the left lane splits at 3 s into three maneuvers it might make: keep its lane, move left, or cut in.'; ...
    'The same scene plays twice, (a) with the default path lines and (b) with four options; the blue marks on the progress bar are the moments worth jumping to.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawTopView(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Setup: the ego''s speed rises steadily from 8 to 14 m/s over 6 s, and its motion carries that speed and two markers for its path line to show.'; ...
    'egoPath = struct(''Instance'',''ego'', ''Time'',pathTime, ''Pose'',pose, ''PathColor'',pathSpeed, ''PathMarker'',egoMarker);   % marker 1 at 2 s, marker 2 at 5 s'; ...
    'The line''s colors are the ones the ego''s path line takes (the default PathColormap, from the lowest speed to the highest); the selector lists path lines in displayList.Paths, and the scene player draws them.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSpeed(demoAxes, sceneData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    '(a) With the default path lines, each object leaves only a trail behind it: the van and its branches in the van''s tint, and the ego''s trail turning from blue to red as it speeds up.'; ...
    'The defaults plus PathRoles={''ego''}, without which the ego''s path is not drawn (the van''s branches are, by default); the ego''s markers sit on its trail only.'; ...
    [criteriaCode ');']}, ...
    numel(frameTimes), frameStep, @(demoAxes, stepIndex) fcn_INTERNAL_drawPathStep(demoAxes, 'defaults', sceneData, criteriaDefaults, stepIndex), ...
    eventFrames, true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    '(b) With four options, each object also shows a thin preview of where it will go, the lines become ribbons with a center line, each of the van''s branches gets its own color, and the markers show ahead too.'; ...
    'PathPreview=''thin'' (half width), PathLineType=''ribbonAndLine'', PathColorPolicy=''branch'' (the palette by branch number), MarkerOn=''both''. The ego''s speed colors still come first.'; ...
    [criteriaCode ', PathPreview=''thin'', PathLineType=''ribbonAndLine'', PathColorPolicy=''branch'', MarkerOn=''both'');']}, ...
    numel(frameTimes), frameStep, @(demoAxes, stepIndex) fcn_INTERNAL_drawPathStep(demoAxes, 'options', sceneData, criteriaOptions, stepIndex), ...
    eventFrames, true);
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    sprintf('Summary: the same scene, selector and player; only the display criteria changed what the path lines show. Left (a), right (b), both at %.0f s.', frameTimes(sceneData.SummaryFrame)); ...
    'Notice: (a) shows trails only, all the van''s in one tint; (b) adds thin previews ahead, ribbons, a color per branch, and the ego''s square marker (5 s) on its preview before the ego gets there.'; ...
    ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSideBySide(demoAxes, sceneData, {criteriaDefaults, criteriaOptions}));

%% Play the panels
fcn_AnimateCar3D_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnimateCar3D_pathLines', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawPathStep
function stepLines = fcn_INTERNAL_drawPathStep(demoAxes, panelKey, sceneData, criteria, stepIndex)
% An animation panel's drawing function: draws frame stepIndex of the
% scene into demoAxes with the given display criteria, and returns one
% narration line (the time, the ego's speed, and any event just past).
%
% The scene's state is kept in the axes (application data
% 'demoPathScene', with the panel's key). When the axes is fresh (the
% navigator cleared it on entering the panel, so the state's hidden
% anchor is gone) or the state belongs to another panel, the ground is
% drawn again and the old scene player is cleaned up. Then the selector
% and the player bring the vehicles and lines to the frame, forward, back
% or a jump.
%
% The selector remembers each object's detail tier from one frame to the
% next (so objects do not flicker between tiers). To give the same choice
% out of order, its memory after every frame played in order is kept
% (History); a jump past the frames played so far first runs the selector,
% without drawing, over the frames skipped.
stored = getappdata(demoAxes, 'demoPathScene');
if isempty(stored) || ~strcmp(stored.Key, panelKey) || ~isgraphics(stored.Anchor)
    fcn_INTERNAL_releaseScene(demoAxes);
    stored = fcn_INTERNAL_startScene(demoAxes, panelKey);
    stored.MeshSet = sceneData.MeshSet;   % (for cleaning up the player later)
end

% The selector's memory just before this frame, as forward play would
% have left it
history = stored.History;
for ith_skipped = (numel(history)+1):(stepIndex-1)
    fcn_INTERNAL_pointCamera(demoAxes, sceneData, ith_skipped);
    if ith_skipped == 1
        skippedState = [];
    else
        skippedState = history{ith_skipped-1};
    end
    [~, history{ith_skipped}] = fcn_AnimateCar3D_selectObjects(sceneData.Catalog, sceneData.FrameTimes(ith_skipped), criteria, ...
        SelectorState=skippedState, Camera=demoAxes, MeshSet=sceneData.MeshSet);
end
if stepIndex == 1
    selectorState = [];
else
    selectorState = history{stepIndex-1};
end

% The camera, the selector, then the player
fcn_INTERNAL_pointCamera(demoAxes, sceneData, stepIndex);
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(sceneData.Catalog, sceneData.FrameTimes(stepIndex), criteria, ...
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
fcn_INTERNAL_pointCamera(demoAxes, sceneData, stepIndex);
stored.History = history;
setappdata(demoAxes, 'demoPathScene', stored);

% One short line: the time and the ego's speed, then any event in the last
% 2 s (so a reader stepping one frame at a time still sees it)
thisTime = sceneData.FrameTimes(stepIndex);
stepText = sprintf('t = %.1f s; ego speed %.1f m/s', thisTime, interp1(sceneData.EgoTime, sceneData.EgoSpeed, thisTime));
for ith_event = 1:numel(sceneData.EventTimes)
    if thisTime >= sceneData.EventTimes(ith_event) - 1e-9 && thisTime < sceneData.EventTimes(ith_event) + 2
        stepText = sprintf('%s;  %s', stepText, sceneData.EventTexts{ith_event});
    end
end
stepLines = {stepText};
end % Ends fcn_INTERNAL_drawPathStep

%% fcn_INTERNAL_startScene
function stored = fcn_INTERNAL_startScene(sceneAxes, panelKey)
% Sets up the 3D scene in an emptied axes: the ground with grid lines every
% 10 m, no axis lines, a perspective camera, and a hidden anchor line (if
% it is gone, the axes was cleared). Returns the state the drawing
% function keeps in the axes.
sceneFigure = ancestor(sceneAxes, 'figure');
figureColor = get(sceneFigure, 'Color');
delete(allchild(sceneAxes));
set(sceneAxes, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
    'CameraViewAngleMode','auto');
hold(sceneAxes, 'on');
% (fcn_CarMesh3D_plotScene draws into the figure's current axes)
set(groot, 'CurrentFigure', sceneFigure);
set(sceneFigure, 'CurrentAxes', sceneAxes);
fcn_CarMesh3D_plotScene(GroundExtent=[-20 200 -25 25], GridSpacing=10, FigNum=-1);
set(sceneFigure, 'Color', figureColor);
axis(sceneAxes, 'off');
set(sceneAxes, 'Projection', 'perspective');
% (no points, so it never shows or changes the limits)
anchor = line(sceneAxes, NaN, NaN, NaN, 'Visible', 'off', 'Tag', 'AnimateCar3D pathLines anchor');
% When the axes is deleted (the figure closed, or a tile removed), the
% player's hidden scratch figure goes too, and so does the clipping panel
% around a tile (fcn_INTERNAL_makeClippedAxes)
set(sceneAxes, 'DeleteFcn', @(axesHandle, ~) fcn_INTERNAL_deleteScene(axesHandle));
stored = struct('Key', panelKey, 'Anchor', anchor, 'PlayerState', [], 'History', {{}}, 'MeshSet', []);
end % Ends fcn_INTERNAL_startScene

%% fcn_INTERNAL_pointCamera
function fcn_INTERNAL_pointCamera(sceneAxes, sceneData, frameIndex)
% The camera of the old demo: 18 m behind the ego, 12 m to its right and
% 12 m up, looking at a point 30 m ahead of it on the road's center, with
% a 40 degree view
egoX = interp1(sceneData.EgoTime, sceneData.EgoX, sceneData.FrameTimes(frameIndex));
set(sceneAxes, 'CameraPosition', [egoX-18 -12 12], 'CameraTarget', [egoX+30 0 0], ...
    'CameraUpVector', [0 0 1], 'CameraViewAngle', 40);
end % Ends fcn_INTERNAL_pointCamera

%% fcn_INTERNAL_releaseScene
function fcn_INTERNAL_releaseScene(sceneAxes)
% Cleans up the scene kept in the axes, if any: the scene player's
% graphics and its hidden scratch figure, and the state itself. Called by
% still panels (whose axes no longer hold a scene), before a scene is set
% up again, and when the axes is deleted.
if ~isgraphics(sceneAxes) || ~isappdata(sceneAxes, 'demoPathScene')
    return
end
stored = getappdata(sceneAxes, 'demoPathScene');
rmappdata(sceneAxes, 'demoPathScene');
% (the player's function may be off the path by then, if the figure
% outlives the session's path: then only the graphics in the axes go)
if ~isempty(stored.PlayerState) && exist('fcn_AnimateCar3D_playScene', 'file')
    fcn_AnimateCar3D_playScene([], stored.MeshSet, PlayerState=stored.PlayerState, Action='clear', FigNum=-1);
end
if isgraphics(stored.Anchor)
    delete(stored.Anchor);
end
end % Ends fcn_INTERNAL_releaseScene

%% fcn_INTERNAL_deleteScene
function fcn_INTERNAL_deleteScene(sceneAxes)
% Called when a scene's axes is deleted: cleans up its scene player, and
% deletes the clipping panel around it, if it sits in one
fcn_INTERNAL_releaseScene(sceneAxes);
clipPanel = get(sceneAxes, 'Parent');
if isgraphics(clipPanel, 'uipanel') && strcmp(get(clipPanel, 'Tag'), 'AnimateCar3D pathLines clip') ...
        && strcmp(get(clipPanel, 'BeingDeleted'), 'off')
    delete(clipPanel);
end
end % Ends fcn_INTERNAL_deleteScene

%% fcn_INTERNAL_makeClippedAxes
function sceneAxes = fcn_INTERNAL_makeClippedAxes(parentFigure, normalizedPosition, axesTag)
% An axes for a 3D scene inside a borderless panel at normalizedPosition.
% A perspective view of the ground spills past its axes' box onto its
% neighbors; the panel cuts it off at the panel's edges. The panel is
% deleted with the axes (fcn_INTERNAL_deleteScene).
clipPanel = uipanel(parentFigure, 'Units', 'normalized', 'Position', normalizedPosition, 'BorderType', 'none', ...
    'BackgroundColor', get(parentFigure, 'Color'), 'Tag', 'AnimateCar3D pathLines clip');
sceneAxes = axes(clipPanel, 'Units', 'normalized', 'Position', [0 0 1 1], 'Tag', axesTag);
hold(sceneAxes, 'on'); % without hold, a plot would reset the axes, Tag included
end % Ends fcn_INTERNAL_makeClippedAxes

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

%% fcn_INTERNAL_makeOneTile
function tileAxes = fcn_INTERNAL_makeOneTile(demoAxes)
% One tile (fcn_INTERNAL_makeTiles) filling the space from just above the
% control strip to the top of the plot, with room for tick labels. A
% fresh 2D axes: nothing of an earlier 3D panel (its camera, perspective
% or hidden axis lines) carries over.
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, 1, 1);
figurePixels = getpixelposition(ancestor(demoAxes, 'figure'));
axesPosition = get(demoAxes, 'Position');           % normalized
regionBottom = (170 + 2)/figurePixels(4);           % the top of the control strip
regionTop = axesPosition(2) + axesPosition(4);
set(tileAxes, 'Position', [0.10, regionBottom + 0.08, 0.86, regionTop - regionBottom - 0.10], 'FontSize', 9);
end % Ends fcn_INTERNAL_makeOneTile

%% fcn_INTERNAL_drawTopView
function stepLines = fcn_INTERNAL_drawTopView(demoAxes, sceneData)
% The goal panel: the paths from above, in one tile (a fresh 2D axes, so
% nothing of an earlier 3D panel carries over). The ego in blue, the van
% in red up to its split, each branch in its own shade, the split point
% and the places of the ego's two markers.
fcn_INTERNAL_releaseScene(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeOneTile(demoAxes);
egoMotion = sceneData.Motions{1};
plot(tileAxes, egoMotion.Pose(:,1), egoMotion.Pose(:,2), '-', 'Color', [0.10 0.35 0.85], 'LineWidth', 2.5);
vanMotion = sceneData.Motions{2};
plot(tileAxes, vanMotion.Pose(:,1), vanMotion.Pose(:,2), '-', 'Color', [0.85 0.15 0.10], 'LineWidth', 2.5);
branchNames = {'keep its lane', 'move left', 'cut in'};
branchShades = [0.85 0.15 0.10; 0.95 0.55 0.45; 0.55 0.08 0.05];
for ith_branch = 1:3
    branchMotion = sceneData.Motions{2 + ith_branch};
    plot(tileAxes, branchMotion.Pose(:,1), branchMotion.Pose(:,2), '--', 'Color', branchShades(ith_branch,:), 'LineWidth', 1.5);
    text(tileAxes, branchMotion.Pose(end,1) + 2, branchMotion.Pose(end,2), sprintf('branch %.0f: %s', ith_branch, branchNames{ith_branch}), ...
        'FontSize', 9, 'Color', branchShades(ith_branch,:), 'VerticalAlignment', 'middle');
end
plot(tileAxes, vanMotion.Pose(end,1), vanMotion.Pose(end,2), 'o', 'MarkerSize', 7, 'MarkerFaceColor', [0.85 0.15 0.10], 'Color', [0.85 0.15 0.10]);
text(tileAxes, vanMotion.Pose(end,1), vanMotion.Pose(end,2) + 0.9, 'van splits (3 s)', 'FontSize', 9, 'HorizontalAlignment', 'center');
text(tileAxes, vanMotion.Pose(1,1), vanMotion.Pose(1,2) + 0.9, 'van, 10 m/s', 'FontSize', 9);
text(tileAxes, egoMotion.Pose(1,1), egoMotion.Pose(1,2) + 0.8, 'ego, 8 to 14 m/s', 'FontSize', 9, 'Color', [0.10 0.35 0.85]);
% The places of the ego's markers, drawn with their own styles
for ith_style = 1:numel(sceneData.MarkerStyles)
    markerIndex = find(sceneData.EgoMarker == ith_style, 1);
    markerHandle = plot(tileAxes, egoMotion.Pose(markerIndex,1), egoMotion.Pose(markerIndex,2), 'Color', [0.10 0.35 0.85], 'LineWidth', 1.5);
    set(markerHandle, sceneData.MarkerStyles{ith_style}{:});
    text(tileAxes, egoMotion.Pose(markerIndex,1), egoMotion.Pose(markerIndex,2) - 0.9, sprintf('marker %.0f (%.0f s)', ith_style, sceneData.EgoTime(markerIndex)), ...
        'FontSize', 9, 'HorizontalAlignment', 'center');
end
xlim(tileAxes, [-5 135]);
ylim(tileAxes, [-3.5 6.5]);
grid(tileAxes, 'on');
xlabel(tileAxes, 'x (m), along the road');
ylabel(tileAxes, 'y (m)');
end % Ends fcn_INTERNAL_drawTopView

%% fcn_INTERNAL_drawSpeed
function stepLines = fcn_INTERNAL_drawSpeed(demoAxes, sceneData)
% The setup panel: the ego's speed over time, in one tile, as a line
% colored by the speed through the default PathColormap (from the lowest
% speed to the highest, as its path line will be), with its two markers
fcn_INTERNAL_releaseScene(demoAxes);
stepLines = {};
tileAxes = fcn_INTERNAL_makeOneTile(demoAxes);
egoTime = sceneData.EgoTime;
egoSpeed = sceneData.EgoSpeed;
% (a patch with no face and its edge colored point by point is a line
% whose color changes along it)
patch(tileAxes, [egoTime; NaN], [egoSpeed; NaN], [egoSpeed; NaN], 'EdgeColor', 'interp', 'FaceColor', 'none', 'LineWidth', 4);
colormap(tileAxes, sceneData.PathColormap);
set(tileAxes, 'CLim', [min(egoSpeed) max(egoSpeed)]);
for ith_style = 1:numel(sceneData.MarkerStyles)
    markerIndex = find(sceneData.EgoMarker == ith_style, 1);
    markerHandle = plot(tileAxes, egoTime(markerIndex), egoSpeed(markerIndex), 'Color', [0.10 0.35 0.85], 'LineWidth', 1.5);
    set(markerHandle, sceneData.MarkerStyles{ith_style}{:});
    text(tileAxes, egoTime(markerIndex) + 0.15, egoSpeed(markerIndex) - 0.5, sprintf('marker %.0f (%.0f s)', ith_style, egoTime(markerIndex)), 'FontSize', 9);
end
text(tileAxes, 0.15, min(egoSpeed) - 0.5, sprintf('%.0f m/s: blue', min(egoSpeed)), 'FontSize', 9);
text(tileAxes, egoTime(end) - 0.1, max(egoSpeed) - 0.5, sprintf('%.0f m/s: red', max(egoSpeed)), 'FontSize', 9, 'HorizontalAlignment', 'right');
xlim(tileAxes, [0 egoTime(end)]);
ylim(tileAxes, [6 16]);
grid(tileAxes, 'on');
xlabel(tileAxes, 'time (s)');
ylabel(tileAxes, 'ego speed (m/s)');
end % Ends fcn_INTERNAL_drawSpeed

%% fcn_INTERNAL_drawSideBySide
function stepLines = fcn_INTERNAL_drawSideBySide(demoAxes, sceneData, criteriaList)
% The summary panel: the scene at the summary frame twice, side by side,
% each in its own 3D tile: (a) on the left, (b) on the right. Each tile
% (Tag 'demoPanels_tile', so the navigator deletes it before the next
% step) sits in a clipping panel, has its own scene player, and cleans
% both up when it is deleted.
fcn_INTERNAL_releaseScene(demoAxes);
stepLines = {};
demoFigure = ancestor(demoAxes, 'figure');
set(demoAxes, 'Visible', 'off');
figurePixels = getpixelposition(demoFigure);
axesPosition = get(demoAxes, 'Position');           % normalized
regionBottom = (170 + 2)/figurePixels(4);           % the top of the control strip
regionTop = axesPosition(2) + axesPosition(4);
panelKeys = {'summaryDefaults', 'summaryOptions'};
for ith_side = 1:2
    tileAxes = fcn_INTERNAL_makeClippedAxes(demoFigure, [0.002 + 0.5*(ith_side-1), regionBottom, 0.496, regionTop - regionBottom], ...
        'demoPanels_tile');
    fcn_INTERNAL_drawPathStep(tileAxes, panelKeys{ith_side}, sceneData, criteriaList{ith_side}, sceneData.SummaryFrame);
end
% (the scene's axes stay the figure's current axes)
set(demoFigure, 'CurrentAxes', demoAxes);
end % Ends fcn_INTERNAL_drawSideBySide

%% fcn_INTERNAL_saveGif
function fcn_INTERNAL_saveGif(sceneData, criteriaList, gifFile)
% The README's GIF, as before the panels came in: each side in its own
% figure (numbers 9 and 10, 640 x 360 pixels, each with its caption),
% drawn by the panels' own drawing function; each GIF frame is the two
% figures side by side, one every 0.2 s of the scene (0.15 s per GIF
% frame). (Two figures, not two axes in one: a perspective view of the
% ground spills past its axes' box onto the axes beside it.)
captions = {'(a) defaults: trails, object tints; the ego colored by its speed', ...
    '(b) thin previews, ribbons with a center line, branch palette, markers on both'};
gifFigures = gobjects(1, 2);
gifAxes = gobjects(1, 2);
for ith_side = 1:2
    gifFigures(ith_side) = figure(8 + ith_side);
    clf(gifFigures(ith_side));
    set(gifFigures(ith_side), 'Position', [100+660*(ith_side-1) 100 640 360], 'Color', 'w');
    gifAxes(ith_side) = axes(gifFigures(ith_side), 'Units', 'normalized', 'Position', [0 0 1 0.88]);
    annotation(gifFigures(ith_side), 'textbox', [0 0.88 1 0.12], 'String', captions{ith_side}, ...
        'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 11, 'Interpreter', 'none');
end
gifColorMap = [];
frameStep = sceneData.FrameTimes(2) - sceneData.FrameTimes(1);
framesPerGifFrame = max(1, round(0.2/frameStep));
for ith_frame = 1:framesPerGifFrame:numel(sceneData.FrameTimes)
    sideImages = cell(1, 2);
    for ith_side = 1:2
        fcn_INTERNAL_drawPathStep(gifAxes(ith_side), sprintf('gif%.0f', ith_side), sceneData, criteriaList{ith_side}, ith_frame);
        drawnow;
        frame = getframe(gifFigures(ith_side));
        sideImages{ith_side} = frame.cdata;
    end
    rows = min(size(sideImages{1},1), size(sideImages{2},1));
    bothSides = [sideImages{1}(1:rows,:,:), sideImages{2}(1:rows,:,:)];
    if isempty(gifColorMap)
        [frameIndexed, gifColorMap] = rgb2ind(bothSides, 255, 'nodither');
        imwrite(frameIndexed, gifColorMap, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.15);
    else
        imwrite(rgb2ind(bothSides, gifColorMap, 'nodither'), gifColorMap, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.15);
    end
end
close(gifFigures);   % (each axes' DeleteFcn cleans up its scene player)
end % Ends fcn_INTERNAL_saveGif
