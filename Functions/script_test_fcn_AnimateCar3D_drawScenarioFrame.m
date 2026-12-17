% script_test_fcn_AnimateCar3D_drawScenarioFrame.m
% tests fcn_AnimateCar3D_drawScenarioFrame.m
% Draws one frame of a scenario set up by fcn_AnimateCar3D_startScenario,
% in any order (forward, back, or a jump).
%
% Run script_demo_AnimateCar3D first, so that CarMesh3D is on the path.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_AnimateCar3D_drawScenarioFrame
%   % * First write of the code (AnimateCar3D D027)
%   % * Second pass: TEST case 20005, a camera following an object that
%   %   % appears late, out of order; snapshots also compare the camera's
%   %   % view angle

% TO-DO:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_AnimateCar3D_drawScenarioFrame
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

%% DEMO case: Play the lane change forward, one frame at a time, with a title
figNum = 10001;
titleString = sprintf('DEMO case: Play the lane change forward, one frame at a time, with a title');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The scenario, set up in your own axes, one frame every 0.5 s
scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange', FigNum=-1);
figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle, 'Position', [0.05 0.05 0.9 0.8]);
scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=axesHandle, TimeStep=0.5);

for ith_frame = 1:numel(scenarioState.FrameTimes)
    % Draw frame ith_frame (pass the state back in every time)
    [scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, ith_frame);
    % The caption's first line (name, time, speed) as the title
    title(axesHandle, frameInfo.CaptionLines{1});
    drawnow;
end

% Check variable types
assert(isstruct(frameInfo) && iscell(frameInfo.CaptionLines) && isstruct(frameInfo.Stats));

% Check variable sizes
assert(numel(frameInfo.CaptionLines)==2 && isscalar(frameInfo.FollowSpeed));

% Check variable values: the last frame, at t = 20 s, the ego at 15 m/s;
% the camera behind and to the right of the ego at its last pose (300, 1.8)
assert(frameInfo.FrameIndex==41 && abs(frameInfo.Time - 20) < 1e-9 && abs(frameInfo.FollowSpeed - 15) < 0.05);
assert(contains(frameInfo.CaptionLines{1}, 'laneChange: t = 20.0 s') && contains(frameInfo.CaptionLines{1}, 'ego speed 15.0 m/s'));
assert(norm(campos(axesHandle) - [300-22, 1.8-16, 10]) < 0.5);
assert(frameInfo.Stats.NumNear >= 1 && frameInfo.NumReplayed==0);

% Make sure plot opened up
assert(isequal(scenarioState.Figure.Number, figNum));

%% DEMO case: Jump straight to a frame, then step back
figNum = 10002;
titleString = sprintf('DEMO case: Jump straight to a frame, then step back');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle);
scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=axesHandle, TimeStep=0.5);

% Frame 30 first (the selector runs over frames 1 to 29 without drawing)
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 30);
assert(frameInfo.NumReplayed==29);   % For automatic testing only

% Then one frame back
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 29);

% Check variable values
assert(frameInfo.FrameIndex==29 && frameInfo.NumReplayed==0 && scenarioState.LastFrame==29);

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

%% TEST case: Frames in reverse order, and a jump, match forward play (many objects)
figNum = 20001;
titleString = sprintf('TEST case: Frames in reverse order, and a jump, match forward play (many objects)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

fprintf(1,'   (plays the urban grid three times: about 10 s)\n');
urban = fcn_AnimateCar3D_fillExampleScenario('urbanGrid', FigNum=-1);
figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle);

% Forward, recording each frame
forwardState = fcn_AnimateCar3D_startScenario(urban, AxesHandle=axesHandle, TimeStep=1, FigNum=figNum);
Nframes = numel(forwardState.FrameTimes);
forwardShots = cell(Nframes, 1);
for ith_frame = 1:Nframes
    [forwardState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(forwardState, ith_frame);
    forwardShots{ith_frame} = fcn_INTERNAL_snapshot(forwardState, frameInfo);
end
% (the selector's tiers matter here: some objects are middle or far)
assert(any(cellfun(@(shot) numel(shot.BoxNames), forwardShots) > 0) || any(cellfun(@(shot) any(strcmp(shot.Tiers, 'middle')), forwardShots)));

% Reverse, from a fresh start: the same pictures
reverseState = fcn_AnimateCar3D_startScenario(urban, AxesHandle=axesHandle, TimeStep=1, FigNum=figNum);
for ith_frame = Nframes:-1:1
    [reverseState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(reverseState, ith_frame);
    if ith_frame==Nframes
        assert(frameInfo.NumReplayed==Nframes-1);
    end
    fcn_INTERNAL_assertSame(fcn_INTERNAL_snapshot(reverseState, frameInfo), forwardShots{ith_frame}, ith_frame);
end

% Jumps, from a fresh start: middle, end, start, middle again
jumpState = fcn_AnimateCar3D_startScenario(urban, AxesHandle=axesHandle, TimeStep=1, FigNum=figNum);
for ith_frame = [round(Nframes/2), Nframes, 1, round(Nframes/2)+1, 2]
    [jumpState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(jumpState, ith_frame);
    fcn_INTERNAL_assertSame(fcn_INTERNAL_snapshot(jumpState, frameInfo), forwardShots{ith_frame}, ith_frame);
end

%% TEST case: Swing and pitch cameras out of order match forward play
figNum = 20002;
titleString = sprintf('TEST case: Swing and pitch cameras out of order match forward play');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

hills = fcn_AnimateCar3D_fillExampleScenario('curvyHills', FigNum=-1);
figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle);
forwardState = fcn_AnimateCar3D_startScenario(hills, AxesHandle=axesHandle, TimeStep=10, CameraPitch='road', ...
    CameraSwing='random', SwingSeed=3, FigNum=figNum);
Nframes = numel(forwardState.FrameTimes);
forwardShots = cell(Nframes, 1);
for ith_frame = 1:Nframes
    [forwardState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(forwardState, ith_frame);
    forwardShots{ith_frame} = fcn_INTERNAL_snapshot(forwardState, frameInfo);
end
reverseState = fcn_AnimateCar3D_startScenario(hills, AxesHandle=axesHandle, TimeStep=10, CameraPitch='road', ...
    CameraSwing='random', SwingSeed=3, PreviousState=forwardState, FigNum=figNum);
for ith_frame = Nframes:-1:1
    [reverseState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(reverseState, ith_frame);
    fcn_INTERNAL_assertSame(fcn_INTERNAL_snapshot(reverseState, frameInfo), forwardShots{ith_frame}, ith_frame);
end

%% TEST case: A cleared axes is detected (error ID), and starting again works
figNum = 20003;
titleString = sprintf('TEST case: A cleared axes is detected (error ID), and starting again works');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle);
scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=axesHandle, TimeStep=1, FigNum=figNum);
scenarioState = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 5);
scratchBefore = numel(findall(groot, 'Type', 'figure', 'Name', 'fcn_AnimateCar3D_playScene scratch'));

% (as fcn_AnimateCar3D_demoPanels clears its axes when a panel is entered)
delete(allchild(axesHandle));
assert(~isgraphics(scenarioState.Anchor));
errorID = '';
try
    fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 6);
catch thisError
    errorID = thisError.identifier;
end
assert(strcmp(errorID, 'AnimateCar3D:drawScenarioFrame:sceneCleared'));
% (the player's hidden scratch figure was deleted)
assert(numel(findall(groot, 'Type', 'figure', 'Name', 'fcn_AnimateCar3D_playScene scratch'))==scratchBefore - 1);

% Start again, as a demo panel's drawing function does, and go on
if ~isgraphics(scenarioState.Anchor)
    scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=axesHandle, TimeStep=1, PreviousState=scenarioState, FigNum=figNum);
end
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 6);
assert(frameInfo.FrameIndex==6 && isgraphics(scenarioState.Anchor) && frameInfo.Stats.NumNear >= 1);

% (a deleted axes is detected the same way)
delete(axesHandle);
errorID = '';
try
    fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 7);
catch thisError
    errorID = thisError.identifier;
end
assert(strcmp(errorID, 'AnimateCar3D:drawScenarioFrame:sceneCleared'));

%% TEST case: No camera to set (CameraSettings=[]): the speed is still known
figNum = 20004;
titleString = sprintf('TEST case: No camera to set (CameraSettings=[]): the speed is still known');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

scenarioState = fcn_AnimateCar3D_startScenario(scenario, TimeStep=5, CameraSettings=[], FigNum=figNum);
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 3);
assert(abs(frameInfo.FollowSpeed - 15) < 0.5 && contains(frameInfo.CaptionLines{1}, 'ego speed'));

%% TEST case: Following an object that appears late: its early frames out of order match forward play
figNum = 20005;
titleString = sprintf('TEST case: Following an object that appears late: its early frames out of order match forward play');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% (the passing scenario, with the slow car's motion moved 5 s later, so
% it does not exist for the first frames; the camera follows it)
lateScenario = fcn_AnimateCar3D_fillExampleScenario('passing', FigNum=-1);
motionNames = cellfun(@(motion) motion.Instance, lateScenario.Motions, 'UniformOutput', false);
lateIndex = find(strcmp(motionNames, 'slow'), 1);
lateScenario.Motions{lateIndex}.Time = lateScenario.Motions{lateIndex}.Time + 5;
figureHandle = figure(figNum);
axesHandle = axes('Parent', figureHandle);
forwardState = fcn_AnimateCar3D_startScenario(lateScenario, AxesHandle=axesHandle, TimeStep=1, CameraFollow='slow', FigNum=figNum);
Nframes = numel(forwardState.FrameTimes);
forwardShots = cell(Nframes, 1);
forwardSpeeds = nan(Nframes, 1);
for ith_frame = 1:Nframes
    [forwardState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(forwardState, ith_frame);
    forwardShots{ith_frame} = fcn_INTERNAL_snapshot(forwardState, frameInfo);
    forwardSpeeds(ith_frame) = frameInfo.FollowSpeed;
end
% (frame 1 is before the slow car appears; frame 9, at t = 8 s, after)
assert(isnan(forwardSpeeds(1)) && isfinite(forwardSpeeds(9)));
jumpState = fcn_AnimateCar3D_startScenario(lateScenario, AxesHandle=axesHandle, TimeStep=1, CameraFollow='slow', ...
    PreviousState=forwardState, FigNum=figNum);
for ith_frame = [Nframes 1 3 9 2]
    [jumpState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(jumpState, ith_frame);
    fcn_INTERNAL_assertSame(fcn_INTERNAL_snapshot(jumpState, frameInfo), forwardShots{ith_frame}, ith_frame);
end

%% Fast Mode Tests

%% Basic fast mode - FAST MODE (no input checks)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
scenarioState = fcn_AnimateCar3D_startScenario(scenario, TimeStep=10, FigNum=figNum);
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 2, FigNum=-1);
assert(frameInfo.FrameIndex==2 && abs(frameInfo.Time - 10) < 1e-9 && isequal(scenarioState.Figure.Number, figNum));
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

%% FAIL case: A frame past the end
if 1==0
    scenarioState = fcn_AnimateCar3D_startScenario(scenario, TimeStep=10);
    fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 99);
end

%% FAIL case: Not a scenario state
if 1==0
    fcn_AnimateCar3D_drawScenarioFrame(struct('Axes',[]), 1);
end

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_snapshot
function shot = fcn_INTERNAL_snapshot(scenarioState, frameInfo)
% What the frame shows, for comparing two ways of reaching it: the camera,
% each drawn object's name, tier, level and pose (sorted by name), the far
% objects' names and poses, and where the player put each visible vehicle
axesHandle = scenarioState.Axes;
shot.Camera = [campos(axesHandle) camtarget(axesHandle) camup(axesHandle) camva(axesHandle)];
objects = frameInfo.DisplayList.Objects;
[shot.Names, order] = sort({objects.Instance});
shot.Tiers = {objects(order).Tier};
levels = [objects(order).Level];
shot.Levels = levels(:)';
poses = reshape([objects(order).Pose], 6, [])';
shot.Poses = poses;
boxes = frameInfo.DisplayList.Boxes;
[shot.BoxNames, boxOrder] = sort(boxes.Instance(:)');
shot.BoxPoses = boxes.Pose(boxOrder,:);
shot.BoxLevels = boxes.Level(boxOrder)';
% (the player's graphics: each visible pool entry's transform, by name)
pool = scenarioState.PlayerState.Pool;
pool = pool(~cellfun(@isempty, {pool.Instance}));
[shot.PoolNames, poolOrder] = sort({pool.Instance});
shot.PoolMatrices = cell(1, numel(poolOrder));
for ith_entry = 1:numel(poolOrder)
    shot.PoolMatrices{ith_entry} = get(pool(poolOrder(ith_entry)).Handles.Transform, 'Matrix');
end
end % Ends fcn_INTERNAL_snapshot

%% fcn_INTERNAL_assertSame
function fcn_INTERNAL_assertSame(shot, expected, frameIndex)
% Two snapshots of one frame must match (poses to a micrometer)
tolerance = 1e-6;
message = sprintf('frame %.0f differs from forward play', frameIndex);
assert(max(abs(shot.Camera - expected.Camera)) < tolerance, '%s: camera', message);
assert(isequal(shot.Names, expected.Names) && isequal(shot.Tiers, expected.Tiers), '%s: objects or tiers', message);
assert(isequaln(shot.Levels, expected.Levels), '%s: levels', message);
assert(isempty(shot.Poses) || max(abs(shot.Poses(:) - expected.Poses(:))) < tolerance, '%s: poses', message);
assert(isequal(shot.BoxNames, expected.BoxNames) && isequaln(shot.BoxLevels, expected.BoxLevels), '%s: far objects', message);
assert(isempty(shot.BoxPoses) || max(abs(shot.BoxPoses(:) - expected.BoxPoses(:))) < tolerance, '%s: far poses', message);
assert(isequal(shot.PoolNames, expected.PoolNames), '%s: vehicles drawn', message);
for ith_entry = 1:numel(shot.PoolMatrices)
    assert(max(abs(shot.PoolMatrices{ith_entry}(:) - expected.PoolMatrices{ith_entry}(:))) < tolerance, ...
        '%s: where %s is drawn', message, shot.PoolNames{ith_entry});
end
end % Ends fcn_INTERNAL_assertSame
