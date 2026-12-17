% script_test_fcn_AnimateCar3D_startScenario.m
% tests fcn_AnimateCar3D_startScenario.m
% Sets up a scenario (scene, meshes, catalog, camera, frame times) to be
% played one frame at a time with fcn_AnimateCar3D_drawScenarioFrame.
%
% Run script_demo_AnimateCar3D first, so that CarMesh3D is on the path.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_AnimateCar3D_startScenario
%   % * First write of the code (AnimateCar3D D027)
%   % * Second pass: the empty "Functions follow" section added (every
%   %   % section of the test template is shown, even when empty)

% TO-DO:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_AnimateCar3D_startScenario
%   % * (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1
%
% Each DEMO case is written to be copied: the call is on its own line,
% exactly as a person would type it, with a comment explaining each input.
% Anything only the test needs is marked "For automatic testing only".
% Checks that need captured output (evalc) or hidden setup go in the TEST
% cases below, never here.

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: Set up the lane change in a figure, then draw one frame
figNum = 10001;
titleString = sprintf('DEMO case: Set up the lane change in a figure, then draw one frame');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The scenario: a road, its objects, and their motions
scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange', FigNum=-1);

% Set it up in figure figNum (cleared), one frame every 0.5 s
scenarioState = fcn_AnimateCar3D_startScenario(scenario, TimeStep=0.5, FigNum=figNum);

% Draw the frame at t = 10 s (frame 21: frames start at t = 0)
scenarioState = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 21);

% Check variable types
assert(isstruct(scenarioState) && isgraphics(scenarioState.Axes, 'axes') && isgraphics(scenarioState.Anchor));

% Check variable sizes
assert(numel(scenarioState.FrameTimes)==numel(0:0.5:20));

% Check variable values: the axes fills the figure under a caption band,
% the centerline options are drawn, and nothing has been played before
% frame 21
assert(isequal(get(scenarioState.Axes, 'Position'), [0 0 1 0.9]));
assert(numel(findobj(scenarioState.Axes, 'Tag', 'AnimateCar3D centerline option'))==2);
assert(scenarioState.LastFrame==21);

% Make sure plot opened up
assert(isequal(scenarioState.Figure.Number, figNum));

%% DEMO case: Set up the lane change in your own axes (half a figure)
figNum = 10002;
titleString = sprintf('DEMO case: Set up the lane change in your own axes (half a figure)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Your own figure and axes: the scenario goes only into this axes
figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle, 'Position', [0.5 0.1 0.45 0.8]);
axesPosition = get(axesHandle, 'Position');   % For automatic testing only (as stored: rounded to pixels)

% Set it up in that axes, one frame every 0.5 s
scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=axesHandle, TimeStep=0.5);

% Draw the last frame
scenarioState = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, numel(scenarioState.FrameTimes));

% Check variable values: drawn in the axes given, which did not move
assert(isequal(scenarioState.Axes, axesHandle) && isequal(get(axesHandle, 'Position'), axesPosition));
assert(~isempty(findobj(axesHandle, 'Tag', 'AnimateCar3D centerline option')));

% Make sure plot opened up
assert(isequal(scenarioState.Figure.Number, figNum));

%% Test cases start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  _______        _
% |__   __|      | |
%    | | ___  ___| |_
%    | |/ _ \/ __| __|
%    | |  __/\__ \ |_
%    |_|\___||___/\__|
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Test
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: A given axes: another axes in the same figure is untouched (day and night)
figNum = 20001;
titleString = sprintf('TEST case: A given axes: another axes in the same figure is untouched (day and night)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

nightScenario = fcn_AnimateCar3D_fillExampleScenario('laneChange', TimeOfDay='night', FigNum=-1);
for ith_case = 1:2
    figureHandle = figure(figNum);
    clf(figureHandle);
    set(figureHandle, 'Color', [0.9 0.95 1]);
    otherAxes = axes('Parent', figureHandle, 'Position', [0.05 0.1 0.4 0.8]);
    plot(otherAxes, 1:5, (1:5).^2, 'o-');
    title(otherAxes, 'Another plot');
    sceneAxes = axes('Parent', figureHandle, 'Position', [0.55 0.1 0.4 0.8]);
    otherPosition = get(otherAxes, 'Position');
    scenePosition = get(sceneAxes, 'Position');
    otherChildren = get(otherAxes, 'Children');
    otherLimits = [get(otherAxes, 'XLim') get(otherAxes, 'YLim')];
    figureChildren = get(figureHandle, 'Children');
    if ith_case==1
        thisScenario = scenario;
    else
        thisScenario = nightScenario;
    end
    scenarioState = fcn_AnimateCar3D_startScenario(thisScenario, AxesHandle=sceneAxes, TimeStep=5, FigNum=figNum);
    scenarioState = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 2);
    % (the other axes: same children, limits and place; the figure: same
    % axes and color; the scene axes: not moved)
    assert(isgraphics(otherAxes) && isequal(get(otherAxes, 'Children'), otherChildren));
    assert(isequal([get(otherAxes, 'XLim') get(otherAxes, 'YLim')], otherLimits));
    assert(isequal(get(otherAxes, 'Position'), otherPosition) && strcmp(get(otherAxes.Title, 'String'), 'Another plot'));
    assert(isequal(get(sceneAxes, 'Position'), scenePosition));
    assert(all(ismember(figureChildren, get(figureHandle, 'Children'))));
    assert(isequal(get(figureHandle, 'Color'), [0.9 0.95 1]));
    % (nothing of the scene in the other axes)
    assert(isempty(findall(otherAxes, 'Tag', 'AnimateCar3D centerline option')));
    if ith_case==2
        assert(strcmp(scenarioState.TimeOfDay, 'night') && max(scenarioState.SkyColor) < 0.1);
    end
    fcn_AnimateCar3D_playScene([], scenarioState.MeshSet, PlayerState=scenarioState.PlayerState, Action='clear', FigNum=-1);
end

%% TEST case: Starting again in the same axes replaces the scene; PreviousState reuses the meshes
figNum = 20002;
titleString = sprintf('TEST case: Starting again in the same axes replaces the scene; PreviousState reuses the meshes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

figureHandle = figure(figNum);
sceneAxes = axes('Parent', figureHandle);
firstState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=sceneAxes, TimeStep=5, FigNum=figNum);
firstState = fcn_AnimateCar3D_drawScenarioFrame(firstState, 3);
firstCamera = campos(sceneAxes);
scratchBefore = numel(findall(groot, 'Type', 'figure', 'Name', 'fcn_AnimateCar3D_playScene scratch'));
secondState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=sceneAxes, TimeStep=5, PreviousState=firstState, FigNum=figNum);
% (one scene only: one anchor, two centerline options; the old player's
% scratch figure is gone; the same catalog, reused, not built again: its
% grid, a handle object, is the very same one)
assert(numel(findall(sceneAxes, 'Tag', 'AnimateCar3D scenario anchor'))==1 && ~isgraphics(firstState.Anchor));
assert(numel(findobj(sceneAxes, 'Tag', 'AnimateCar3D centerline option'))==2);
assert(numel(findall(groot, 'Type', 'figure', 'Name', 'fcn_AnimateCar3D_playScene scratch'))==scratchBefore - 1);
assert(secondState.Catalog.Grid==firstState.Catalog.Grid && isempty(secondState.PlayerState));
secondState = fcn_AnimateCar3D_drawScenarioFrame(secondState, 3);
assert(norm(campos(sceneAxes) - firstCamera) < 1e-9 && secondState.LastFrame==3);   % (the same frame, the same camera)

%% TEST case: Hills and night: the terrain and the camera settings carried in the state
figNum = 20003;
titleString = sprintf('TEST case: Hills and night: the terrain and the camera settings carried in the state');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

hills = fcn_AnimateCar3D_fillExampleScenario('curvyHills', FigNum=-1);
scenarioState = fcn_AnimateCar3D_startScenario(hills, TimeStep=20, CameraPitch='road', CameraSwing=-90, TimeOfDay='night', FigNum=figNum);
assert(~isempty(scenarioState.Terrain) && ~isempty(findobj(scenarioState.Axes, 'Tag', 'AnimateCar3D terrain')));
assert(strcmp(scenarioState.PitchMode, 'road') && isa(scenarioState.SwingFunction, 'function_handle'));
assert(max(get(scenarioState.Figure, 'Color')) < 0.1);     % (its own figure: the night sky)

%% Fast Mode Tests

%% Basic fast mode - FAST MODE (draws in the current figure)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum);
scenarioState = fcn_AnimateCar3D_startScenario(scenario, TimeStep=10, FigNum=-1);
assert(isequal(scenarioState.Figure.Number, figNum) && numel(scenarioState.FrameTimes)==3);
close(figNum);

%% Basic fast mode - FAST MODE with a given axes
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1, AxesHandle given\n',figNum);
figureHandle = figure(figNum);
sceneAxes = axes('Parent', figureHandle, 'Position', [0.2 0.2 0.6 0.6]);
scenePosition = get(sceneAxes, 'Position');
scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=sceneAxes, TimeStep=10, FigNum=-1);
assert(isequal(scenarioState.Axes, sceneAxes) && isequal(get(sceneAxes, 'Position'), scenePosition));
close(figNum);

%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 9

% close all;

%% BUG

%% Fail conditions
% Each block below should throw an error. Change 1==0 to 1==1 to run them.

%% FAIL case: Not a scenario
if 1==0
    fcn_AnimateCar3D_startScenario(struct('Road',[]));
end

%% FAIL case: AxesHandle that is not an axes
if 1==0
    fcn_AnimateCar3D_startScenario(scenario, AxesHandle=figure);
end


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
% (none)
