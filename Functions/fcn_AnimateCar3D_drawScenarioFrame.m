function [scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, frameIndex, options)
% fcn_AnimateCar3D_drawScenarioFrame
% Draws one frame of a scenario set up by fcn_AnimateCar3D_startScenario:
% points the camera (following an object, with the swing and pitch the
% start asked for), lets the selector choose what to show, and has the
% scene player move the objects there. The scene drawn by the start (the
% ground, the road) is kept; only the moving objects and the camera
% change.
%
% Frames may be asked for in ANY order: forward, back, or a jump. The
% picture is the same as playing forward from frame 1 to that frame. (The
% selector remembers each object's detail tier from one frame to the next,
% so that objects do not flicker between tiers; to give the same choice
% out of order, the selector's memory after every frame played in order is
% kept in scenarioState.SelectorHistory. A jump forward past the frames
% played so far first runs the selector, without drawing, over the frames
% skipped: a few milliseconds per frame.)
%
% Does not call drawnow: the caller does, when it wants the frame shown.
%
% FORMAT:
%
%       [scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(...
%           scenarioState, frameIndex, (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      scenarioState: from fcn_AnimateCar3D_startScenario, or as returned
%      by the last call to this function (always pass the returned one
%      back).
%
%      frameIndex: which frame to draw, 1 to
%      numel(scenarioState.FrameTimes). Its time is
%      scenarioState.FrameTimes(frameIndex).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: -1 for fast mode (no input checks). Default [] (inputs
%      checked). The frame is always drawn, into scenarioState.Axes.
%
% OUTPUTS:
%
%      scenarioState: the state to pass back on the next call (its
%      PlayerState, SelectorState, SelectorHistory and LastFrame are
%      updated).
%
%      frameInfo: a structure about the frame drawn, with the fields
%           FrameIndex: frameIndex
%           Time: the frame's scenario time, seconds
%           FollowSpeed: the followed object's speed, m/s (NaN if no
%               object is followed, or it does not exist then)
%           CaptionLines: a cell array of the caption's lines, as
%               fcn_AnimateCar3D_playScenario shows them: line 1 is
%               '<Name>: t = <time> s; <CameraFollow> speed <speed> m/s'
%               (the name and speed parts only when known), line 2 the
%               scenario's Description (when it has one)
%           Stats: the scene player's counts for this frame
%               (playerState.Stats: NumNear, NumMiddle, NumFar, ...,
%               UpdateSeconds)
%           SelectorStats: the selector's counts (selectorState.Stats)
%           DisplayList: what was drawn (fcn_AnimateCar3D_selectObjects)
%           NumReplayed: how many skipped frames the selector ran over
%               first (0 for an ordinary step)
%
% A CLEARED AXES: if the axes was cleared or deleted since the start (as
% fcn_AnimateCar3D_demoPanels does when a panel is entered), the scene and
% the player's graphics are gone. This function then deletes the player's
% leftovers (its hidden scratch figure) and stops with the error
%       AnimateCar3D:drawScenarioFrame:sceneCleared
% Check first, to avoid the error, with ~isgraphics(scenarioState.Anchor),
% and call fcn_AnimateCar3D_startScenario again (with
% PreviousState=scenarioState, so it reuses the meshes):
%
%       if isempty(scenarioState) || ~isgraphics(scenarioState.Anchor)
%           scenarioState = fcn_AnimateCar3D_startScenario(scenario, ...
%               AxesHandle=axesHandle, PreviousState=scenarioState);
%       end
%       [scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, k);
%
% DEPENDENCIES:
%
%      fcn_AnimateCar3D_getObjectState, fcn_AnimateCar3D_getRoadHeight,
%      fcn_AnimateCar3D_selectObjects, fcn_AnimateCar3D_playScene;
%      CarMesh3D: fcn_CarMesh3D_updateCamera
%
% EXAMPLES:
%
%       scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange');
%       scenarioState = fcn_AnimateCar3D_startScenario(scenario, FigNum=1);
%       [scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 100);
%       title(scenarioState.Axes, frameInfo.CaptionLines{1});
%
%       See the script: script_test_fcn_AnimateCar3D_drawScenarioFrame.m
%       for a full test suite.
%
% This function was written on 2026_12_17 by S. Brennan (drafted with
% Claude), from the frame loop of fcn_AnimateCar3D_playScenario
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnimateCar3D_drawScenarioFrame
%   % * Wrote the code originally, split from fcn_AnimateCar3D_playScenario
%   %   % (the body of its frame loop), for frames in any order: the
%   %   % selector's memory after each frame is kept, so a frame shown out
%   %   % of order matches forward play; a cleared axes is reported with
%   %   % an error ID (AnimateCar3D D027)
%   % * Checked by a second pass: a camera that follows an object which
%   %   % appears only after the first frames now matches forward play on
%   %   % those frames when they are reached out of order (it is put back
%   %   % where the start left it, scenarioState.StartCamera)

% TO-DO:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_drawScenarioFrame
%   % * (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults: it has no class, size, or validator checks, so it
% adds little time to each call. The real input checks are in the
% gated section below, which can be skipped with FigNum=-1 or with
% the MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS environment variable.
arguments

    scenarioState
    frameIndex
    options.FigNum = []                 % -1 for fast mode (no input checks)
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % % % % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % % % % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS");
    MATLABFLAG_ANIMATECAR3D_FLAG_DO_DEBUG = getenv("MATLABFLAG_ANIMATECAR3D_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_ANIMATECAR3D_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_ANIMATECAR3D_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        % The number of inputs and the option names are checked by the
        % arguments block above


        % Check the scenarioState
        if ~(isstruct(scenarioState) && isscalar(scenarioState) && all(isfield(scenarioState, {'Catalog','MeshSet','FrameTimes','Axes','Anchor','SelectorHistory'})))
            error('AnimateCar3D:drawScenarioFrame:badState', ...
                'scenarioState must come from fcn_AnimateCar3D_startScenario (or this function)');
        end

        % Check the frameIndex
        if ~(isnumeric(frameIndex) && isscalar(frameIndex) && frameIndex==round(frameIndex) ...
                && frameIndex >= 1 && frameIndex <= numel(scenarioState.FrameTimes))
            error('AnimateCar3D:drawScenarioFrame:badFrame', ...
                'frameIndex must be a whole number from 1 to %.0f (the number of frames)', numel(scenarioState.FrameTimes));
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed)
    temp = options.FigNum;
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp; %#ok<NASGU>
        flag_do_plots = 1;
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%% Is the scene still there? (A cleared axes deletes the marker the
%%%% start left in it, and the player's graphics with it.)
if ~isgraphics(scenarioState.Axes) || ~isgraphics(scenarioState.Anchor)
    if ~isempty(scenarioState.PlayerState)
        % (delete what is left: the player's hidden scratch figure)
        fcn_AnimateCar3D_playScene([], scenarioState.MeshSet, PlayerState=scenarioState.PlayerState, Action='clear', FigNum=-1);
    end
    error('AnimateCar3D:drawScenarioFrame:sceneCleared', ...
        ['The scenario''s axes was cleared (or deleted) after fcn_AnimateCar3D_startScenario drew it. ' ...
        'Call fcn_AnimateCar3D_startScenario again (check ~isgraphics(scenarioState.Anchor) first).']);
end

axesHandle = scenarioState.Axes;
catalog = scenarioState.Catalog;
frameTimes = scenarioState.FrameTimes;
thisTime = frameTimes(frameIndex);

%%%% The selector's memory just before this frame, as forward play from
%%%% frame 1 would have left it
history = scenarioState.SelectorHistory;
numReplayed = 0;
for ith_skipped = (numel(history)+1):(frameIndex-1)
    % A jump past the frames played so far: run the selector over the
    % frames skipped (camera set for each, nothing drawn)
    if ith_skipped==1
        skippedState = [];
    else
        skippedState = history{ith_skipped-1};
    end
    scenarioState = fcn_INTERNAL_cameraForFrame(scenarioState, ith_skipped);
    [~, history{ith_skipped}] = fcn_AnimateCar3D_selectObjects(catalog, frameTimes(ith_skipped), scenarioState.Criteria, ...
        SelectorState=skippedState, Camera=axesHandle, MeshSet=scenarioState.MeshSet);
    numReplayed = numReplayed + 1;
end
if frameIndex==1
    selectorState = [];
else
    selectorState = history{frameIndex-1};
end

%%%% The camera
scenarioState = fcn_INTERNAL_cameraForFrame(scenarioState, frameIndex);

%%%% The selector, then the player
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, thisTime, scenarioState.Criteria, SelectorState=selectorState, ...
    Camera=axesHandle, MeshSet=scenarioState.MeshSet);
if numel(history) < frameIndex
    history{frameIndex} = selectorState;
end
playerState = scenarioState.PlayerState;
if isempty(playerState)
    % (a new player draws into its figure's current axes: make that ours)
    figureHandle = ancestor(axesHandle, 'figure');
    set(groot, 'CurrentFigure', figureHandle);
    set(figureHandle, 'CurrentAxes', axesHandle);
end
flagNight = strcmp(scenarioState.TimeOfDay, 'night');
playerState = fcn_AnimateCar3D_playScene(displayList, scenarioState.MeshSet, PlayerState=playerState, ...
    FlagLightEffects=flagNight, FigNum=-1);

%%%% The followed object's speed, and the caption's lines
followSpeed = NaN;
followIndex = scenarioState.FollowIndex;
if ~isempty(followIndex)
    % (from its poses just before and after)
    nearTimes = min(max(thisTime + [-0.05 0.05], catalog.TimeStart), catalog.TimeEnd);
    nearStates = fcn_AnimateCar3D_getObjectState(catalog, followIndex, nearTimes(1), Detail='full', FigNum=-1);
    nearStates(2) = fcn_AnimateCar3D_getObjectState(catalog, followIndex, nearTimes(2), Detail='full', FigNum=-1);
    if diff(nearTimes) > 0 && all([nearStates.Exists])
        followSpeed = norm(nearStates(2).Pose(1:2) - nearStates(1).Pose(1:2))/diff(nearTimes);
    end
end
captionLines = fcn_INTERNAL_captionLines(scenarioState.Scenario, thisTime, followSpeed, scenarioState.CameraFollow);

%%%% Remember
scenarioState.SelectorState = selectorState;
scenarioState.SelectorHistory = history;
scenarioState.PlayerState = playerState;
scenarioState.LastFrame = frameIndex;

frameInfo = struct('FrameIndex',frameIndex, 'Time',thisTime, 'FollowSpeed',followSpeed, 'CaptionLines',{captionLines}, ...
    'Stats',playerState.Stats, 'SelectorStats',selectorState.Stats, 'DisplayList',displayList, 'NumReplayed',numReplayed);

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    % (the frame is drawn above, in scenarioState.Axes)
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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

%% fcn_INTERNAL_cameraForFrame
function scenarioState = fcn_INTERNAL_cameraForFrame(scenarioState, frameIndex)
% Points the camera as forward play leaves it at this frame: at the
% followed object now, or, while the object does not exist, where it was
% pointed last (at the latest earlier frame where the object existed), or,
% if it has not existed yet, where fcn_AnimateCar3D_startScenario left it
[scenarioState, followState] = fcn_INTERNAL_pointCamera(scenarioState, scenarioState.FrameTimes(frameIndex));
if ~isempty(followState) && ~followState.Exists
    flagFound = false;
    for ith_earlier = (frameIndex-1):-1:1
        [scenarioState, earlierState] = fcn_INTERNAL_pointCamera(scenarioState, scenarioState.FrameTimes(ith_earlier));
        if earlierState.Exists
            flagFound = true;
            break;
        end
    end
    if ~flagFound && isfield(scenarioState, 'StartCamera') && ~isempty(scenarioState.StartCamera)
        % (no earlier frame had the object: forward play still shows the
        % camera the start left)
        startCamera = scenarioState.StartCamera;
        set(scenarioState.Axes, 'CameraPosition', startCamera(1:3), 'CameraTarget', startCamera(4:6), ...
            'CameraUpVector', startCamera(7:9), 'CameraViewAngle', startCamera(10));
    end
end
end % Ends fcn_INTERNAL_cameraForFrame

%% fcn_INTERNAL_pointCamera
function [scenarioState, followState] = fcn_INTERNAL_pointCamera(scenarioState, thisTime)
% Points the axes' camera at the followed object at this time: the
% camera settings, turned about the object by the swing, raised with the
% object, and tilted by the pitch mode. followState is [] when there is
% no camera to set or no object to follow, and the object's state
% otherwise (its Exists field says whether it exists at this time).
followState = [];
cameraSettings = scenarioState.CameraSettings;
followIndex = scenarioState.FollowIndex;
if isempty(cameraSettings) || isempty(followIndex)
    return;
end
axesHandle = scenarioState.Axes;
swingFunction = scenarioState.SwingFunction;
pitchMode = scenarioState.PitchMode;
followState = fcn_AnimateCar3D_getObjectState(scenarioState.Catalog, followIndex, thisTime, Detail='pose', FigNum=-1);
if ~followState.Exists
    return;
end
cameraPose = followState.Pose;
if ~isempty(swingFunction)
    % (turn the camera about the object to the bearing: its own bearing at
    % heading 0, from the settings, is the rig bearing, found once)
    if isempty(scenarioState.RigBearing)
        rigPosition = fcn_CarMesh3D_updateCamera(cameraSettings, [0 0 0], Time=0, AxesHandle=axesHandle, FigNum=-1);
        scenarioState.RigBearing = atan2(rigPosition(2), rigPosition(1));
    end
    swingTurn = swingFunction(thisTime)*pi/180 - scenarioState.RigBearing;
    cameraPose(end) = cameraPose(end) + swingTurn;
end
fcn_CarMesh3D_updateCamera(cameraSettings, cameraPose, Time=thisTime, AxesHandle=axesHandle, ...
    FlagFollowHeight=false, FigNum=-1);
% (CarMesh3D's camera kept to z = 0 by FollowHeight=false: raised here
% with the followed object, once; CarMesh3D raises it by default since
% 2026_11_20, which raised it twice)
heightUp = [0 0 followState.Pose(3)];
set(axesHandle, 'CameraPosition', get(axesHandle, 'CameraPosition') + heightUp, ...
    'CameraTarget', get(axesHandle, 'CameraTarget') + heightUp);
if ~strcmp(pitchMode, 'none')
    % (turn the camera about the object by the pitch: yaw back, pitch, yaw
    % again; positive pitch is nose down)
    % (along the object's heading; with a swing, along the way the camera
    % looks: the object's slope that way, from its pitch and roll)
    yaw = followState.Pose(6);
    pitch = followState.Pose(5);
    if ~isempty(swingFunction)
        lookVector = get(axesHandle, 'CameraTarget') - get(axesHandle, 'CameraPosition');
        lookTurn = atan2(lookVector(2), lookVector(1)) - yaw;
        yaw = yaw + lookTurn;
        pitch = followState.Pose(5)*cos(lookTurn) - followState.Pose(4)*sin(lookTurn);
    end
    if strcmp(pitchMode, 'road')
        % (the road's grade at the camera, along the heading)
        cameraXY = get(axesHandle, 'CameraPosition');
        probeXY = cameraXY(1:2) + [1; -1]*1.4*[cos(yaw) sin(yaw)];
        probeZ = fcn_AnimateCar3D_getRoadHeight(scenarioState.Scenario.Road, probeXY, FigNum=-1);
        pitch = -atan((probeZ(1) - probeZ(2))/2.8);
    end
    rotationYaw = [cos(yaw) -sin(yaw) 0; sin(yaw) cos(yaw) 0; 0 0 1];
    rotationPitch = [cos(pitch) 0 sin(pitch); 0 1 0; -sin(pitch) 0 cos(pitch)];
    rotation = rotationYaw*rotationPitch*rotationYaw';
    pivot = followState.Pose(1:3);
    set(axesHandle, 'CameraPosition', pivot + (rotation*(get(axesHandle, 'CameraPosition') - pivot)')', ...
        'CameraTarget', pivot + (rotation*(get(axesHandle, 'CameraTarget') - pivot)')', ...
        'CameraUpVector', (rotation*[0; 0; 1])');
end
end % Ends fcn_INTERNAL_pointCamera

%% fcn_INTERNAL_captionLines
function captionLines = fcn_INTERNAL_captionLines(scenario, thisTime, followSpeed, followName)
% The caption's lines: the scenario's name, the time, and the followed
% object's speed; then its description
captionLines = {sprintf('t = %.1f s', thisTime)};
if isfield(scenario, 'Name')
    captionLines{1} = sprintf('%s: t = %.1f s', scenario.Name, thisTime);
end
if isfinite(followSpeed)
    captionLines{1} = sprintf('%s; %s speed %.1f m/s', captionLines{1}, followName, followSpeed);
end
if isfield(scenario, 'Description')
    captionLines{2} = scenario.Description;
end
end % Ends fcn_INTERNAL_captionLines
