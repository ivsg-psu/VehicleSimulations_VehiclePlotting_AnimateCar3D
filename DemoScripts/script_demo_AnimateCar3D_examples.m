%% script_demo_AnimateCar3D_examples
% Demo: the simplest AnimateCar3D examples first. Each of the 13 examples
% is one call to fill a scenario (a scene, its centerline options, and the
% objects' motions) and one call to play it. Start here; the other demos
% in the menu of script_demo_AnimateCar3D show the parts underneath (the
% catalog, the selector, the player, live data, detail levels, and path
% lines).
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs CarMesh3D and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_examples
% To open it at a chosen panel (as the explanation file may ask), set
% demoStartPanel first (panel 3 is example 1, panel 15 is example 13):
%       demoStartPanel = 7; script_demo_AnimateCar3D_examples
%
% It shows its work as panels in one figure, played by
% fcn_AnimateCar3D_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. Each example is one panel that plays at real time, one step per
% frame, so the whole demo takes about 10 minutes. It prints one line to
% the Command Window while it fills the scenarios. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% To list the examples:
%       fcn_AnimateCar3D_fillExampleScenario()
%
% Each example's scene, paths, and motions can be looked at, changed,
% and played again:
%       scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange');
%       scenario.CenterlineOptions{2}.XY       % the left lane's center, in XY
%       scenario.Motions{1}.Pose               % the ego's [x y yaw] over time
%                                              % (on hills: [x y z roll pitch yaw])
%       fcn_AnimateCar3D_playScenario(scenario);
%
% This script was written on 2026_11_20 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.0 (2026-12-16)

% REVISION HISTORY:
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - In script_examples_AnimateCar3D
%   % * Wrote the code originally (drafted with Claude): examples 1 to 3,
%   %   one vehicle, one maneuver each
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - In script_examples_AnimateCar3D
%   % * Added examples 4 and 5, on hills: the curvy road with hills and
%   %   banking, and the mountain road
%   % * Added example 6: example 3 at night (every example has a night
%   %   version: TimeOfDay='night')
%   % * Added example 7: one lap of the race course
%   % * Added example 8: the race course with hills and banked curves
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from the repo root (script_examples_AnimateCar3D.m) to
%   % DemoScripts/script_demo_AnimateCar3D_examples.m, for the demo menu
%   % (template v1.4 migration, W001). What it draws is unchanged. GIFs
%   % are found from the repo root, not the current folder; GIF saving is
%   % off by default (flagSaveGifs)
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Every car in the examples is now the 2009 Honda Fit Sport (set in
%   % fcn_AnimateCar3D_fillExampleScenario; W016, D018); GIF saving can
%   % also be turned on by MATLABFLAG_ANIMATECAR3D_SAVE_GIFS='1'
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Demo script v2.0 (template v1.6, AnimateCar3D D023, D024): the demo
%   % is a list of panels played by fcn_AnimateCar3D_demoPanels: a goal
%   % panel (every example's paths from above), a setup panel (the two
%   % lines of code), one panel per example (one step per frame, at real
%   % time, KeepAxes so only the vehicles move), and a summary panel (each
%   % example's speeds). Each example is drawn a frame at a time with
%   % fcn_AnimateCar3D_startScenario and
%   % fcn_AnimateCar3D_drawScenarioFrame, so the reader can step back and
%   % forward or jump; the events (a turn signal, braking, a stop) are
%   % Marks on the progress bar. The narration states a claim per panel.
%   % Each example's TimeStep, swing, pitch and night settings are kept.
%   % An example's panel ends when the ego's motion ends (in 'following'
%   % the lead car drove on 3 s more, with no ego in view)
% - The examples are one list (exampleList, EDIT HERE). GIF saving
%   % (flagSaveGifs) plays each example with fcn_AnimateCar3D_playScenario
%   % as before, into its own figure, before the panels
% - Reusable local functions for other demos: fcn_INTERNAL_makePanel
%   % (optional Marks and KeepAxes), fcn_INTERNAL_drawScenarioStep (a
%   % scenario panel's drawing function), fcn_INTERNAL_releaseScenario,
%   % fcn_INTERNAL_findEvents, fcn_INTERNAL_makeTiles
% - The summary's speeds are drawn flat between two poses (checked
%   % independently: the pedestrian's speed sloped slowly to 0 over 11 s,
%   % where it stands still)

% TO-DO:
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - In script_examples_AnimateCar3D
%   % * Examples with several objects: passing, following, stopping for
%   %   a pedestrian at a crosswalk (done: examples 9 to 11)
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - The night sky behind a night example is a backdrop placed where the
%   % plot is when the panel is entered; if the figure is resized during
%   % a night example, it moves only when the panel is entered again


%% Settings for this demo
secondsPerStill = 6;     % how long each still panel shows while playing

% Save each example's animation as a GIF in the Images folder? (true
% rewrites the README's committed GIFs; it plays each example once with
% fcn_AnimateCar3D_playScenario, about 10 minutes, before the panels)
flagSaveGifs = false;
% (a script that remakes all the README's GIFs turns saving on by setting
% the environment variable MATLABFLAG_ANIMATECAR3D_SAVE_GIFS to '1')
if strcmp(getenv('MATLABFLAG_ANIMATECAR3D_SAVE_GIFS'), '1')
    flagSaveGifs = true;
end

% The examples (EDIT HERE), one row each, in the order they play:
%   1 the example's name (fcn_AnimateCar3D_fillExampleScenario)
%   2 options for filling it, as {Name, value, ...}
%   3 options for playing it, as {Name, value, ...}: the ones
%     fcn_AnimateCar3D_startScenario also takes (TimeStep, CameraSwing,
%     CameraPitch, ...). TimeStep is the scenario seconds per frame
%     (default 0.1); each frame shows for TimeStep, so it plays at real time
%   4 the GIF's file name in Images, and 5 its seconds per GIF frame ([]
%     for TimeStep), used only when flagSaveGifs is true
%   6 a short title, for the tiles of the first and last panels
%   7 the claim the panel's animation shows (its first narration line),
%     and 8 the details (its second line)
exampleList = {
    'laneChange', {}, {}, 'example1_laneChange.gif', [], 'laneChange', ...
    'Example 1: the ego moves from the right lane to the left lane at a steady 15 m/s, and its left turn signal comes on first.', ...
    'Colored lines on the road: the centerline options from the ego''s start (staying in its lane; the oncoming lane).';
    'curvyConstantSpeed', {}, {}, 'example2_curvyConstantSpeed.gif', [], 'curvyConstantSpeed', ...
    'Example 2: on the curvy road the ego holds a constant 12 m/s in the right lane, and its front tires steer with each curve.', ...
    'The ego follows the right lane''s center line.';
    'curvyVaryingSpeed', {}, {}, 'example3_curvyVaryingSpeed.gif', [], 'curvyVaryingSpeed', ...
    'Example 3: on the same road the ego slows for the curves with its brake lights on, and speeds up again on the straights.', ...
    'Its speed keeps it under 2 m/s^2 sideways: up to 20 m/s on the straights, about 10 m/s in the tightest curve.';
    'curvyHills', {}, {}, 'example4_curvyHills.gif', [], 'curvyHills', ...
    'Example 4: on hills and banked curves the ego rises, falls and leans with the road, at a steady 12 m/s.', ...
    'Grades up to 6%, banked to the inside of each curve; its height, pitch and roll come from the road''s surface.';
    'mountainRoad', {}, {'TimeStep',0.5}, 'example5_mountainRoad.gif', 0.1, 'mountainRoad', ...
    'Example 5: up and over a 2 km mountain road (grades up to 12%), the ego slows to about 6 m/s for the hairpins.', ...
    'Pitch and roll on the wheels are exaggerated 6 times so they show; the camera tilts with the grade. A frame per 0.5 s.';
    'curvyVaryingSpeed', {'TimeOfDay','night'}, {}, 'example6_curvyVaryingSpeedNight.gif', [], 'example 3 at night', ...
    'Example 6: at night, example 3''s drive shows a dark sky, night colors, and headlights and taillights that cast pools of light.', ...
    'Watch the brake lights as it slows. Every example has a night version: fill it with TimeOfDay=''night''.';
    'raceCourse', {}, {'TimeStep',0.5}, 'example7_raceCourse.gif', 0.1, 'raceCourse', ...
    'Example 7: on one lap of a race course traced from a photo, the ego reaches 18 m/s on the straights and brakes for the corners.', ...
    'About 452 m of track with curbs, walls and a pit lane (Data/README_raceCourse.md); at most 6 m/s^2 sideways. A frame per 0.5 s.';
    'raceCourseHills', {}, {'TimeStep',0.5}, 'example8_raceCourseHills.gif', 0.1, 'raceCourseHills', ...
    'Example 8: on the same lap with hills (about 4 m high to low) and banked curves, the ego pitches and rolls with the surface.', ...
    'The road''s variants Elevation=''hilly'' and CrossSlope=''banked''; the ground is drawn around the track. A frame per 0.5 s.';
    'following', {}, {'TimeStep',0.25}, 'example9_following.gif', 0.1, 'following', ...
    'Example 9: the ego follows a lead car (red) 1.5 s behind, and its brake lights come on 1.5 s after the lead''s.', ...
    'A 30 m gap at 14 m/s; the lead slows to 5 m/s and speeds up again. Every object in scenario.Motions is drawn.';
    'passing', {}, {'TimeStep',0.25}, 'example10_passing.gif', 0.1, 'passing', ...
    'Example 10: the ego (15 m/s) signals left, passes a slow car (gray, 8 m/s) in the oncoming lane, then signals right and moves back.', ...
    'Its path is made with fcn_AnimateCar3D_getRoadPoints and a smooth offset across the road.';
    'pedestrianCrossing', {}, {'TimeStep',0.25}, 'example11_pedestrianCrossing.gif', 0.1, 'pedestrianCrossing', ...
    'Example 11: the ego stops 2 m before the crosswalk while a pedestrian crosses, and drives on once the pedestrian is clear of its lane.', ...
    'The stop comes from fcn_AnimateCar3D_fillPathMotion''s Stops option (rows of [s seconds]).';
    'urbanGrid', {}, {'TimeStep',0.25}, 'example12_urbanGrid.gif', 0.1, 'urbanGrid', ...
    'Example 12: in a city grid the ego drives straight through one junction and turns left at the next, while a car (dark green) drives the other way.', ...
    'fcn_AnimateCar3D_fillCenterlineOptions lists 7 paths through the junctions; this one uses the left-turn lane.';
    'curvyHills', {}, {'TimeStep',0.25, 'CameraSwing',[-10 -170], 'CameraPitch','road'}, 'example13_swingingCamera.gif', 0.1, 'swinging camera', ...
    'Example 13: the camera swings steadily around the ego, from ahead and to its right to behind and to its right.', ...
    'CameraSwing: the bearing from the ego''s heading, degrees (180 behind, -90 right, 0 ahead): a value, [from to], @(t) or ''random''.'};

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AnimateCar3D_demoPanels','file') || ~exist('fcn_AnimateCar3D_fillExampleScenario','file') ...
        || ~exist('fcn_AnimateCar3D_startScenario','file') || ~exist('fcn_AnimateCar3D_drawScenarioFrame','file') ...
        || ~exist('fcn_AnimateCar3D_playScenario','file') || ~exist('fcn_CarMesh3D_plotVehicle','file')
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
goalText = sprintf('%s: 13 example scenarios, each one call to fill and one to play', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% Each example is filled once here. Its frames' times come from its
% catalog, as fcn_AnimateCar3D_startScenario finds them, up to the end of
% the ego's motion, so each panel has one step per frame; its events (a
% turn signal or brake lights coming on, a stop) become the panel's marks.
fprintf(1, 'Filling the %.0f example scenarios (about 5 s)...\n', size(exampleList,1));
numExamples = size(exampleList,1);
exampleData = struct('Scenario', cell(numExamples,1), 'PlayOptions', [], 'FrameTimes', [], 'Events', [], 'Speeds', [], 'Title', []);
for ith_example = 1:numExamples
    scenario = fcn_AnimateCar3D_fillExampleScenario(exampleList{ith_example,1}, exampleList{ith_example,2}{:});
    playOptions = exampleList{ith_example,3};
    timeStep = 0.1; % (the default of fcn_AnimateCar3D_startScenario)
    timeStepIndex = find(strcmp(playOptions(1:2:end), 'TimeStep'), 1);
    if ~isempty(timeStepIndex)
        timeStep = playOptions{2*timeStepIndex};
    end
    catalog = fcn_AnimateCar3D_buildCatalog(scenario.SceneList, Motions=scenario.Motions, FigNum=-1);
    frameTimes = (catalog.TimeStart:timeStep:catalog.TimeEnd)';
    % The panel stops when the ego's motion ends: the camera follows the
    % ego, and in an example where another object moves on longer (the
    % lead car of 'following'), the ego would vanish and the camera stand
    % still for the last frames
    egoEndTime = catalog.Objects(strcmp({catalog.Objects.Instance}, 'ego')).EndTime;
    frameTimes = frameTimes(frameTimes <= egoEndTime + 1e-9);

    exampleData(ith_example).Scenario = scenario;
    exampleData(ith_example).PlayOptions = playOptions;
    exampleData(ith_example).FrameTimes = frameTimes;
    exampleData(ith_example).Events = fcn_INTERNAL_findEvents(scenario, frameTimes);
    exampleData(ith_example).Speeds = fcn_INTERNAL_speeds(scenario);
    exampleData(ith_example).Title = sprintf('%.0f %s', ith_example, exampleList{ith_example,6});
end

% GIFs for the README (only when asked for): each example played once
% with fcn_AnimateCar3D_playScenario, as before the panels came in
if flagSaveGifs
    fprintf(1, 'Saving each example as a GIF in Images (about 10 minutes)...\n');
    for ith_example = 1:numExamples
        gifFile = fullfile(repoRoot, 'Images', exampleList{ith_example,4});
        playResult = fcn_AnimateCar3D_playScenario(exampleData(ith_example).Scenario, exampleData(ith_example).PlayOptions{:}, ...
            'GifDelay', exampleList{ith_example,5}, 'GifFile', gifFile, 'FigNum', ith_example);
        close(playResult.Figure);
    end
end

%% The panels
% A goal panel (every example's paths from above), a setup panel (the two
% lines of code, and the first example's start), one panel per example,
% and a summary panel (every example's speeds). An example's panel has one
% step per frame, shown for its TimeStep, and KeepAxes: its scene is set
% up when the panel is entered, and each step only moves the vehicles.
codeLine = 'scenario = fcn_AnimateCar3D_fillExampleScenario(''laneChange'');   fcn_AnimateCar3D_playScenario(scenario);';
panels = fcn_INTERNAL_makePanel({ ...
    'Goal: show that two lines of code, one to fill a scenario and one to play it, animate each of 13 examples, from one car changing lanes to traffic in a city grid.'; ...
    'Each tile is one example from above: the ego''s path (blue), other road users'' paths (orange), and the centerline options (gray).'; ...
    'Each example plays at real time (about 10 minutes in all): the progress bar''s ticks jump between examples, and its blue marks are events (a turn signal, braking, a stop) a click lands on.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawTopViews(demoAxes, exampleData));
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Setup: each example is two lines of code, one to fill the scenario and one to play it:'; ...
    codeLine; ...
    'Here playScenario''s two halves draw it (fcn_AnimateCar3D_startScenario, then a frame at a time, fcn_AnimateCar3D_drawScenarioFrame), so the arrow keys step back.'; ...
    'Every car is a 2009 Honda Fit Sport; the camera follows the ego (blue) from behind and to its right.'}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawScenarioStep(demoAxes, 'setup', exampleData(1).Scenario, exampleData(1).PlayOptions, 1, exampleData(1).Events), ...
    [], true);
for ith_example = 1:numExamples
    thisExample = exampleData(ith_example);
    panels(end+1) = fcn_INTERNAL_makePanel({ ...
        exampleList{ith_example,7}; ...
        exampleList{ith_example,8}; ...
        fcn_INTERNAL_callText(exampleList{ith_example,1}, exampleList{ith_example,2}, exampleList{ith_example,3})}, ...
        numel(thisExample.FrameTimes), thisExample.FrameTimes(2) - thisExample.FrameTimes(1), ...
        @(demoAxes, stepIndex) fcn_INTERNAL_drawScenarioStep(demoAxes, sprintf('example%.0f', ith_example), ...
        thisExample.Scenario, thisExample.PlayOptions, stepIndex, thisExample.Events), ...
        unique([thisExample.Events.Frame]), true); %#ok<SAGROW>
end
panels(end+1) = fcn_INTERNAL_makePanel({ ...
    'Summary: all 13 examples came from the same two calls; only the example''s name and a few play options changed.'; ...
    'Notice the ego''s speed (blue; others orange): steady in 1, 2, 4, 10 and 13; slowing for curves and turns in 3, 5 to 8 and 12; slowing for another road user in 9, and stopping for one in 11.'; ...
    ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
    1, secondsPerStill, @(demoAxes, stepIndex) fcn_INTERNAL_drawSpeeds(demoAxes, exampleData));

%% Play the panels
fcn_AnimateCar3D_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnimateCar3D_examples', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawScenarioStep
function stepLines = fcn_INTERNAL_drawScenarioStep(demoAxes, panelKey, scenario, startOptions, stepIndex, events)
% A scenario panel's drawing function: draws frame stepIndex of the
% scenario into demoAxes, and returns one narration line (the time, the
% ego's speed, and any event just past).
%
% The scenario's state is kept in the axes (application data
% 'demoScenario', with the panel's key). When the axes is fresh (the
% navigator cleared it on entering the panel, so the state's hidden
% anchor is gone) or the state belongs to another panel, the scenario is
% set up again with fcn_AnimateCar3D_startScenario (the old state's
% leftovers are cleaned up, and its meshes reused when the scenario is
% the same). Then fcn_AnimateCar3D_drawScenarioFrame brings the vehicles
% to the frame, forward, back or a jump.
%
% startOptions: {Name, value, ...} for fcn_AnimateCar3D_startScenario
% (TimeStep, CameraSwing, ...). events: from fcn_INTERNAL_findEvents.
stored = getappdata(demoAxes, 'demoScenario');
previousState = [];
if ~isempty(stored)
    previousState = stored.State;
end
if isempty(stored) || ~strcmp(stored.Key, panelKey) || ~isgraphics(stored.State.Anchor)
    % (after a {:}, options are given as 'Name', value pairs)
    scenarioState = fcn_AnimateCar3D_startScenario(scenario, startOptions{:}, 'AxesHandle', demoAxes, 'PreviousState', previousState);
    if strcmp(scenarioState.TimeOfDay, 'night')
        fcn_INTERNAL_drawNightSky(demoAxes, scenarioState.SkyColor);
    end
    % When the figure closes, the player's hidden scratch figure goes too
    set(demoAxes, 'DeleteFcn', @(axesHandle, ~) fcn_INTERNAL_releaseScenario(axesHandle));
else
    scenarioState = stored.State;
end
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, stepIndex);
setappdata(demoAxes, 'demoScenario', struct('Key', panelKey, 'State', scenarioState));

% One short line: the time and the ego's speed, then any event in the last
% 2 s (so a reader stepping one frame at a time still sees it)
if isnan(frameInfo.FollowSpeed)
    stepText = sprintf('t = %.1f s', frameInfo.Time);
else
    stepText = sprintf('t = %.1f s; %s speed %.1f m/s', frameInfo.Time, scenarioState.CameraFollow, frameInfo.FollowSpeed);
end
for ith_event = 1:numel(events)
    if frameInfo.Time >= events(ith_event).Time - 1e-9 && frameInfo.Time < events(ith_event).Time + 2
        stepText = sprintf('%s;  %s', stepText, events(ith_event).Text);
    end
end
stepLines = {stepText};
end % Ends fcn_INTERNAL_drawScenarioStep

%% fcn_INTERNAL_releaseScenario
function fcn_INTERNAL_releaseScenario(demoAxes)
% Cleans up the scenario kept in the axes, if any: the scene player's
% graphics and its hidden scratch figure, and the state itself. Called by
% still panels (whose axes no longer hold a scenario) and when the axes
% is deleted (the figure closed).
if ~isgraphics(demoAxes) || ~isappdata(demoAxes, 'demoScenario')
    return
end
stored = getappdata(demoAxes, 'demoScenario');
rmappdata(demoAxes, 'demoScenario');
if ~isempty(stored.State.PlayerState)
    fcn_AnimateCar3D_playScene([], stored.State.MeshSet, PlayerState=stored.State.PlayerState, Action='clear', FigNum=-1);
end
if isgraphics(stored.State.Anchor)
    delete(stored.State.Anchor);
end
end % Ends fcn_INTERNAL_releaseScenario

%% fcn_INTERNAL_drawNightSky
function fcn_INTERNAL_drawNightSky(demoAxes, skyColor)
% A dark backdrop behind the 3D scene, as fcn_AnimateCar3D_playScenario's
% dark figure: an axes of the sky's color, under the scene's axes, across
% the figure's full width (the 3D ground spills past the plot box to the
% figure's sides) from the control strip up to the top of the plot. Its
% Tag 'demoPanels_tile' lets the navigator delete it when the panel is
% left. (The figure itself stays light, so the narration at the top stays
% readable.)
demoFigure = ancestor(demoAxes, 'figure');
figurePixels = getpixelposition(demoFigure);
axesPosition = get(demoAxes, 'Position');           % normalized
skyBottom = (170 + 2)/figurePixels(4);              % the top of the control strip
skyTop = axesPosition(2) + axesPosition(4);
skyAxes = axes(demoFigure, 'Units', 'normalized', 'Position', [0 skyBottom 1 skyTop - skyBottom], ...
    'Color', skyColor, 'XTick', [], 'YTick', [], 'XColor', 'none', 'YColor', 'none', 'Box', 'off', ...
    'Tag', 'demoPanels_tile', 'HitTest', 'off', 'PickableParts', 'none', 'HandleVisibility', 'off');
uistack(skyAxes, 'bottom');
% (the scene's axes stay the figure's current axes)
set(demoFigure, 'CurrentAxes', demoAxes);
end % Ends fcn_INTERNAL_drawNightSky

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

%% fcn_INTERNAL_drawTopViews
function stepLines = fcn_INTERNAL_drawTopViews(demoAxes, exampleData)
% The goal panel: one tile per example, from above: its centerline options
% (gray), the ego's path (blue), and any other road user's path (orange)
fcn_INTERNAL_releaseScenario(demoAxes);
stepLines = {};
numExamples = numel(exampleData);
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, numExamples, 5);
for ith_example = 1:numExamples
    thisAxes = tileAxes(ith_example);
    scenario = exampleData(ith_example).Scenario;
    if isfield(scenario, 'CenterlineOptions')
        for ith_option = 1:numel(scenario.CenterlineOptions)
            optionXY = scenario.CenterlineOptions{ith_option}.XY;
            plot(thisAxes, optionXY(:,1), optionXY(:,2), '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 0.75);
        end
    end
    for ith_motion = 1:numel(scenario.Motions)
        motion = scenario.Motions{ith_motion};
        [lineColor, lineWidth] = fcn_INTERNAL_objectStyle(motion.Instance);
        plot(thisAxes, motion.Pose(:,1), motion.Pose(:,2), '-', 'Color', lineColor, 'LineWidth', lineWidth);
    end
    axis(thisAxes, 'equal');
    axis(thisAxes, 'off');
    title(thisAxes, exampleData(ith_example).Title, 'FontSize', 8, 'FontWeight', 'normal', 'Interpreter', 'none');
end
end % Ends fcn_INTERNAL_drawTopViews

%% fcn_INTERNAL_drawSpeeds
function stepLines = fcn_INTERNAL_drawSpeeds(demoAxes, exampleData)
% The summary panel: one tile per example, each object's speed over time
% (the ego blue, other road users orange), all on the same speed scale
fcn_INTERNAL_releaseScenario(demoAxes);
stepLines = {};
numExamples = numel(exampleData);
numColumns = 5;
tileAxes = fcn_INTERNAL_makeTiles(demoAxes, numExamples, numColumns);
for ith_example = 1:numExamples
    thisAxes = tileAxes(ith_example);
    speeds = exampleData(ith_example).Speeds;
    endTime = 0;
    % Others first, so the ego's line is drawn on top
    for ith_object = [find(~strcmp({speeds.Instance}, 'ego')), find(strcmp({speeds.Instance}, 'ego'))]
        [lineColor, lineWidth] = fcn_INTERNAL_objectStyle(speeds(ith_object).Instance);
        % Each speed drawn flat over the time between its two poses, so a
        % long gap between poses (a pedestrian standing still) shows as a
        % step, not as a slow slope
        stepTimes = reshape([speeds(ith_object).StartTime(:)'; speeds(ith_object).Time(:)'], [], 1);
        stepSpeeds = reshape([speeds(ith_object).Speed(:)'; speeds(ith_object).Speed(:)'], [], 1);
        % (a point at the same time as the one before, with a speed within
        % 0.01 m/s of it, is dropped: such a tiny piece leaves a small gap
        % in a thick line)
        flagRepeat = [false; diff(stepTimes) == 0 & abs(diff(stepSpeeds)) < 0.01];
        stepTimes = stepTimes(~flagRepeat);
        stepSpeeds = stepSpeeds(~flagRepeat);
        plot(thisAxes, stepTimes, stepSpeeds, '-', 'Color', lineColor, 'LineWidth', lineWidth);
        endTime = max(endTime, speeds(ith_object).Time(end));
    end
    xlim(thisAxes, [0 endTime]);
    ylim(thisAxes, [0 25]);
    grid(thisAxes, 'on');
    title(thisAxes, exampleData(ith_example).Title, 'FontSize', 8, 'FontWeight', 'normal', 'Interpreter', 'none');
    if mod(ith_example - 1, numColumns) == 0
        ylabel(thisAxes, 'speed (m/s)');
    end
    if ith_example > numExamples - numColumns
        xlabel(thisAxes, 'time (s)');
    end
end
end % Ends fcn_INTERNAL_drawSpeeds

%% fcn_INTERNAL_objectStyle
function [lineColor, lineWidth] = fcn_INTERNAL_objectStyle(instanceName)
% The ego in thick blue, every other road user in thinner orange
if strcmp(instanceName, 'ego')
    lineColor = [0.10 0.35 0.85];
    lineWidth = 1.5;
else
    lineColor = [0.85 0.33 0.10];
    lineWidth = 1;
end
end % Ends fcn_INTERNAL_objectStyle

%% fcn_INTERNAL_speeds
function speeds = fcn_INTERNAL_speeds(scenario)
% Each object's speed over time, from its path: the distance between
% poses over the time between them (m/s), one structure per object. Each
% speed holds from StartTime to Time (the two poses it comes from).
speeds = struct('Instance', {}, 'StartTime', {}, 'Time', {}, 'Speed', {});
for ith_motion = 1:numel(scenario.Motions)
    motion = scenario.Motions{ith_motion};
    pathStepLengths = hypot(diff(motion.Pose(:,1)), diff(motion.Pose(:,2)));
    speeds(ith_motion).Instance = motion.Instance;
    speeds(ith_motion).StartTime = motion.Time(1:end-1);
    speeds(ith_motion).Time = motion.Time(2:end);
    speeds(ith_motion).Speed = pathStepLengths./diff(motion.Time);
end
end % Ends fcn_INTERNAL_speeds

%% fcn_INTERNAL_findEvents
function events = fcn_INTERNAL_findEvents(scenario, frameTimes)
% The moments worth jumping to in a scenario: for each object, the first
% time its brake lights, left signal or right signal come on, and for the
% ego, the first time it stops and the time it moves off again. Each
% event has its Time (s), the Frame showing it (the first frame at or
% after it), and a short Text. Sorted by time.
events = struct('Time', {}, 'Frame', {}, 'Text', {});
signalNames = {'Brake', 'brake lights on'; 'TurnLeft', 'left signal on'; 'TurnRight', 'right signal on'};
for ith_motion = 1:numel(scenario.Motions)
    motion = scenario.Motions{ith_motion};
    eventTimes = [];
    eventTexts = {};
    if isfield(motion, 'Signals') && ~isempty(motion.Signals)
        for ith_signal = 1:size(signalNames, 1)
            signalValues = [motion.Signals.(signalNames{ith_signal,1})]';
            firstOn = find(diff([0; signalValues > 0]) == 1, 1);
            if ~isempty(firstOn)
                eventTimes(end+1) = motion.Time(firstOn); %#ok<AGROW>
                eventTexts{end+1} = sprintf('%s: %s', motion.Instance, signalNames{ith_signal,2}); %#ok<AGROW>
            end
        end
    end
    if strcmp(motion.Instance, 'ego')
        % Moving: faster than 0.1 m/s between two poses
        flagMoving = hypot(diff(motion.Pose(:,1)), diff(motion.Pose(:,2)))./diff(motion.Time) > 0.1;
        stopIndex = find(diff(flagMoving) == -1, 1) + 1;
        if ~isempty(stopIndex)
            eventTimes(end+1) = motion.Time(stopIndex); %#ok<AGROW>
            eventTexts{end+1} = 'ego: stopped'; %#ok<AGROW>
            goIndex = find(diff(flagMoving(stopIndex:end)) == 1, 1) + stopIndex;
            if ~isempty(goIndex)
                eventTimes(end+1) = motion.Time(goIndex); %#ok<AGROW>
                eventTexts{end+1} = 'ego: moves off'; %#ok<AGROW>
            end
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

%% fcn_INTERNAL_callText
function callText = fcn_INTERNAL_callText(scenarioName, fillOptions, playOptions)
% The two lines of code that make an example, as a student would type
% them, for the panel's narration
callText = sprintf('scenario = fcn_AnimateCar3D_fillExampleScenario(''%s''%s);   fcn_AnimateCar3D_playScenario(scenario%s);', ...
    scenarioName, fcn_INTERNAL_optionsText(fillOptions), fcn_INTERNAL_optionsText(playOptions));
end % Ends fcn_INTERNAL_callText

%% fcn_INTERNAL_optionsText
function optionsText = fcn_INTERNAL_optionsText(options)
% Name=Value text for {Name, value, ...}: ', TimeStep=0.5, CameraPitch=''road'''
optionsText = '';
for ith_option = 1:2:numel(options)
    optionValue = options{ith_option+1};
    if ischar(optionValue)
        valueText = ['''' optionValue ''''];
    else
        valueText = mat2str(optionValue);
    end
    optionsText = sprintf('%s, %s=%s', optionsText, options{ith_option}, valueText);
end
end % Ends fcn_INTERNAL_optionsText
