function playResult = fcn_AnimateCar3D_playScenario(scenario, options)
% fcn_AnimateCar3D_playScenario

% Plays a scenario held in memory (for example, from
% fcn_AnimateCar3D_fillExampleScenario) in one call: draws the scene
% (the ground and the road), the centerline options, and the objects
% moving, with a camera following one of them, and can save a GIF. The
% whole animation loop (catalog, camera, selector, player, frames) is
% done here, so a script needs only:
%
%       scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange');
%       fcn_AnimateCar3D_playScenario(scenario);
%
% It is made of two functions that can also be used on their own, to
% play a scenario one frame at a time in any axes (a demo panel, for
% example), in any order: fcn_AnimateCar3D_startScenario (the scene, the
% meshes, the catalog, the camera) and fcn_AnimateCar3D_drawScenarioFrame
% (one frame). This function adds the caption and the GIF.
%
% FORMAT:
%
%       playResult = fcn_AnimateCar3D_playScenario(scenario,...
%           (TimeStep=seconds), (CameraSettings=settings),...
%           (CameraFollow=instance), (FlagShowOptions=flag), (Caption=flag),...
%           (GifFile=fileName), (GifDelay=seconds), (Terrain=terrain),...
%           (CameraPitch=flag), (CameraSwing=degrees), (SwingRange=degrees),...
%           (SwingSeed=seed), (TimeOfDay=timeOfDay), (FigNum=figNum))
%
% INPUTS:
%
%      scenario: a structure with Road (a road or road network from
%      fcn_AnimateCar3D_fillRoad), SceneList, Motions, and optionally
%      CenterlineOptions, Name, Description, and CameraPitch.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      TimeStep: seconds of scenario time between frames. Default 0.1.
%
%      CameraSettings: a CarMesh3D camera (fcn_CarMesh3D_fillCameraSettings).
%      Default: 22 m behind the followed object, 16 m to its right, 10 m
%      up, looking 18 m ahead (the camera of the road pictures); [] keeps
%      the camera as it is.
%
%      CameraFollow: the instance the camera follows. Default 'ego'.
%
%      FlagShowOptions: draw the centerline options on the road (solid
%      colored lines, never white or yellow). Default true.
%
%      Caption: a caption with the scenario's name, description, time,
%      and the followed object's speed. Default true.
%
%      CameraPitch: how the camera tilts on hills (it always rises and
%      falls with the followed object):
%           [] (default): the scenario's own CameraPitch if it has one
%               (the 'mountainRoad' example: 'road'), else 'none'.
%           false or 'none': level; the horizon stays level and
%               the slopes show in the scenery.
%           true or 'vehicle': with the object's own pitch; the object
%               stays framed the same way (its pitch is hard to see).
%           'road': with the road's grade at the camera's own position
%               (along the object's heading); the camera follows the
%               road's surface, so the object's pitch shows against it
%               (for example, cresting a hill ahead of the camera).
%      The camera turns about the object in each case.
%
%      CameraSwing: a swinging kite camera: where the camera sits around
%      the followed object, as a bearing from the object relative to its
%      heading, in degrees (counterclockwise from above, as yaw): 180 or
%      -180 straight behind, -90 to its right, 90 to its left, 0 ahead
%      (looking back at it). The camera's distance, height, and look-
%      ahead come from CameraSettings; the whole camera turns about the
%      object to the bearing. Give:
%           [] (default): no swing (the camera as CameraSettings sets it).
%           a number: a fixed bearing.
%           [from to]: swinging steadily from one bearing to the other
%               over the scenario (for example, [-10 -170]: from ahead
%               and to the right, around to behind and to the right).
%           a function handle: degrees from the scenario time, @(t) ...
%           'random': a smooth random swing within SwingRange, made from
%               SwingSeed (the same seed, the same swing): a new bearing
%               about every 6 s, eased between.
%      It works with every CameraPitch: the tilt is taken along the
%      direction the camera looks.
%
%      SwingRange: [lowest highest] bearings, degrees, for 'random'.
%      Default [-170 -10] (the object's right side).
%
%      SwingSeed: the seed for 'random'. Default []: the scenario's Seed
%      (or 1).
%
%      TimeOfDay: 'day' or 'night'. Default []: the scenario's own
%      TimeOfDay if it has one, else 'day'. At night: a dark sky and
%      night lighting (fcn_CarMesh3D_plotScene), the road, buildings, and
%      ground in night colors with lit windows, and the vehicles' lights
%      glowing, with pools of light from their headlights and taillights
%      (fcn_CarMesh3D_plotVehicle's LightEffects, on near vehicles).
%
%      Terrain: the ground. 'auto' (default): when the road is not level
%      (hills or banking), the ground around it from
%      fcn_AnimateCar3D_fillTerrain (a mountain for the 'mountain'
%      preset), else flat ground; a terrain from fcn_AnimateCar3D_fillTerrain
%      to use that one; [] for flat ground always.
%
%      GifFile: a GIF to save ('' for none, the default); GifDelay:
%      seconds per GIF frame (default: TimeStep, real time).
%
%      FigNum: the figure to draw in. Default 1. (-1: fast mode, no
%      input checks, the current figure.)
%
% OUTPUTS:
%
%      playResult: Catalog, MeshSet, PlayerState, Figure, Axes, Times
%      (the frames' times), GifFrames, and RoadHandles.
%
% DEPENDENCIES:
%
%      fcn_AnimateCar3D_startScenario, fcn_AnimateCar3D_drawScenarioFrame
%      (and through them fcn_AnimateCar3D_loadMeshes,
%      fcn_AnimateCar3D_buildCatalog, fcn_AnimateCar3D_plotRoad,
%      fcn_AnimateCar3D_fillDisplayCriteria, fcn_AnimateCar3D_getObjectState,
%      fcn_AnimateCar3D_selectObjects, fcn_AnimateCar3D_playScene;
%      CarMesh3D: fcn_CarMesh3D_plotScene, fcn_CarMesh3D_fillCameraSettings,
%      fcn_CarMesh3D_updateCamera)
%
% EXAMPLES:
%
%       scenario = fcn_AnimateCar3D_fillExampleScenario('curvyVaryingSpeed');
%       fcn_AnimateCar3D_playScenario(scenario, GifFile='curvy.gif');
%
%       See the script: script_test_fcn_AnimateCar3D_playScenario.m for a
%       full test suite, and the examples demo,
%       DemoScripts/script_demo_AnimateCar3D_examples.m.
%
% This function was written on 2026_11_19 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_playScenario
%   % * Wrote the code originally (drafted with Claude)
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_playScenario
%   % * Added CameraSwing (a swinging kite camera: fixed, [from to], @(t), or 'random' from SwingSeed within SwingRange)
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_playScenario
%   % * Added the Terrain option: the ground around roads with hills or banking;
%   % * CameraPitch; TimeOfDay ('night': night lighting, colors, lit windows, light effects)
%
% 2026_11_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnimateCar3D_playScenario
%   % * The camera raised once on hills: fcn_CarMesh3D_updateCamera is
%   %   % called with FollowHeight=false, since this function raises the
%   %   % camera with the followed object itself (CarMesh3D's camera began
%   %   % following height by default on 2026_11_20, so it rose twice)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnimateCar3D_playScenario
%   % * Header only (W004): the examples script moved to
%   %   % DemoScripts/script_demo_AnimateCar3D_examples.m; no change to
%   %   % the code
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnimateCar3D_playScenario
%   % * Split in two (AnimateCar3D D027): everything before the frame
%   %   % loop is now fcn_AnimateCar3D_startScenario, and one pass of the
%   %   % loop fcn_AnimateCar3D_drawScenarioFrame, so a demo panel can play
%   %   % a scenario a frame at a time; this function keeps its inputs,
%   %   % outputs and pictures, and adds the caption and the GIF

% TO-DO:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_playScenario
%   % * Path lines (trails) for the moving objects; a top-down view option



% Declare the inputs. This block only names the inputs and sets the
% option defaults: it has no class, size, or validator checks, so it
% adds little time to each call. The real input checks are in the
% gated section below, which can be skipped with FigNum=-1 or with
% the MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS environment variable.
arguments

    scenario
    options.TimeStep = 0.1              % seconds between frames
    options.CameraSettings = 'default'  % fcn_CarMesh3D_fillCameraSettings; [] keeps the camera
    options.CameraFollow = 'ego'        % instance the camera follows
    options.FlagShowOptions = true          % draw the centerline options
    options.Caption = true              % name, description, and time
    options.GifFile = ''                % GIF to save
    options.GifDelay = []               % seconds per GIF frame; [] for TimeStep
    options.Terrain = 'auto'            % 'auto', a terrain (fcn_AnimateCar3D_fillTerrain), or [] for flat
    options.CameraPitch = []            % [] (the scenario's, else 'none'), false/'none', true/'vehicle', or 'road'
    options.CameraSwing = []            % camera bearing about the object, degrees (180 behind): [], value, [from to], @(t), or 'random'
    options.SwingRange = [-170 -10]     % degrees, for CameraSwing='random'
    options.SwingSeed = []              % seed for 'random'; [] for the scenario's
    options.TimeOfDay = []              % 'day' or 'night'; [] for the scenario's, else 'day'
    options.FigNum = 1                  % figure to draw in; -1 for fast mode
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


        % Check the scenario
        if ~(isstruct(scenario) && all(isfield(scenario, {'Road','SceneList','Motions'})))
            error('scenario must have Road, SceneList, and Motions (see fcn_AnimateCar3D_fillExampleScenario)');
        end

        % Check the options
        if ~(isnumeric(options.TimeStep) && isscalar(options.TimeStep) && options.TimeStep > 0)
            error('TimeStep must be a positive number of seconds');
        end
        if ~(ischar(options.CameraSettings) || isstruct(options.CameraSettings) || isempty(options.CameraSettings))
            error('CameraSettings must come from fcn_CarMesh3D_fillCameraSettings, or be []');
        end
        if ~isempty(options.GifDelay) && ~(isnumeric(options.GifDelay) && isscalar(options.GifDelay) && options.GifDelay > 0)
            error('GifDelay must be a positive number of seconds, or []');
        end
        if ~(isempty(options.TimeOfDay) || ((ischar(options.TimeOfDay) || isstring(options.TimeOfDay)) && any(strcmpi(char(options.TimeOfDay), {'day','night'}))))
            error('TimeOfDay must be ''day'' or ''night'', or []');
        end
        if ~(isempty(options.CameraPitch) || (islogical(options.CameraPitch) && isscalar(options.CameraPitch)) || any(strcmp(options.CameraPitch, {'none','vehicle','road'})))
            error('CameraPitch must be false, true, ''none'', ''vehicle'', or ''road''');
        end
        swing = options.CameraSwing;
        if ~(isempty(swing) || isa(swing, 'function_handle') || (ischar(swing) || isstring(swing)) && strcmpi(swing, 'random') ...
                || (isnumeric(swing) && any(numel(swing)==[1 2]) && all(isfinite(swing))))
            error('CameraSwing must be [], a number of degrees, [from to], a function handle, or ''random''');
        end
        if ~(isnumeric(options.SwingRange) && numel(options.SwingRange)==2 && options.SwingRange(1) <= options.SwingRange(2))
            error('SwingRange must be [lowest highest], degrees');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed)
    temp = options.FigNum;
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp;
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


%%%% The scene: meshes, catalog, ground, road, camera, frame times
% (into figure FigNum, cleared; -1 for the current figure)
scenarioState = fcn_AnimateCar3D_startScenario(scenario, TimeStep=options.TimeStep, CameraSettings=options.CameraSettings, ...
    CameraFollow=options.CameraFollow, FlagShowOptions=options.FlagShowOptions, Terrain=options.Terrain, ...
    CameraPitch=options.CameraPitch, CameraSwing=options.CameraSwing, SwingRange=options.SwingRange, ...
    SwingSeed=options.SwingSeed, TimeOfDay=options.TimeOfDay, FigNum=options.FigNum);
figureHandle = scenarioState.Figure;
axesHandle = scenarioState.Axes;
frameTimes = scenarioState.FrameTimes;

%%%% The frames
gifDelay = options.GifDelay;
if isempty(gifDelay)
    gifDelay = options.TimeStep;
end
gifColorMap = [];
gifFrames = 0;
for ith_frame = 1:numel(frameTimes)
    if ~isgraphics(figureHandle)
        break;      % (the figure was closed: stop playing)
    end
    % (the camera, the selector, and the player, for this frame)
    [scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, ith_frame, FigNum=-1);
    if options.Caption
        fcn_INTERNAL_caption(figureHandle, frameInfo.CaptionLines);
    end
    drawnow;
    if ~isempty(options.GifFile)
        [gifColorMap, gifFrames] = fcn_INTERNAL_gifFrame(figureHandle, char(options.GifFile), gifColorMap, gifFrames, gifDelay);
    end
end

playResult = struct('Catalog',scenarioState.Catalog, 'MeshSet',scenarioState.MeshSet, 'PlayerState',scenarioState.PlayerState, ...
    'Figure',figureHandle, 'Axes',axesHandle, 'Times',frameTimes, 'GifFrames',gifFrames, 'RoadHandles',scenarioState.RoadHandles);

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

    % (the scenario is drawn above, in figure FigNum)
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

%% fcn_INTERNAL_caption
function fcn_INTERNAL_caption(figureHandle, captionLines)
% A caption across the top of the figure: the lines
% fcn_AnimateCar3D_drawScenarioFrame gives (the scenario's name, the
% time, the followed object's speed, and the description)
caption = findall(figureHandle, 'Tag', 'AnimateCar3D scenario caption');
if isempty(caption)
    annotation(figureHandle, 'textbox', [0 0.9 1 0.1], 'String', captionLines, 'Tag', 'AnimateCar3D scenario caption', ...
        'EdgeColor','none', 'HorizontalAlignment','center', 'VerticalAlignment','middle', 'FontSize', 10, 'Interpreter','none', ...
        'Color', [1 1 1]*(1 - round(mean(get(figureHandle, 'Color')))));   % (dark text by day, light at night)
else
    set(caption(1), 'String', captionLines);
end
end % Ends fcn_INTERNAL_caption

%% fcn_INTERNAL_gifFrame
function [gifColorMap, gifFrames] = fcn_INTERNAL_gifFrame(figureHandle, gifFile, gifColorMap, gifFrames, gifDelay)
% One GIF frame, with one fixed color map (from the first frame, plus a
% color cube), so small colored details keep their colors
frame = getframe(figureHandle);
if isempty(gifColorMap)
    [~, firstColors] = rgb2ind(frame.cdata, 40, 'nodither');
    [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
    gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:)];
    imwrite(rgb2ind(frame.cdata, gifColorMap, 'nodither'), gifColorMap, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', gifDelay);
else
    imwrite(rgb2ind(frame.cdata, gifColorMap, 'nodither'), gifColorMap, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', gifDelay);
end
gifFrames = gifFrames + 1;
end % Ends fcn_INTERNAL_gifFrame
