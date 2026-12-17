function scenarioState = fcn_AnimateCar3D_startScenario(scenario, options)
% fcn_AnimateCar3D_startScenario
% Sets up a scenario (for example, from fcn_AnimateCar3D_fillExampleScenario)
% so it can be played one frame at a time with
% fcn_AnimateCar3D_drawScenarioFrame: loads the meshes, builds the
% catalog, draws the ground (or the terrain), the road and the centerline
% options, sets the axis limits, and works out the camera and the frame
% times. It draws no moving objects: each frame call does that.
%
% It is the first half of fcn_AnimateCar3D_playScenario, which is now:
%
%       scenarioState = fcn_AnimateCar3D_startScenario(scenario, ...);
%       for k = 1:numel(scenarioState.FrameTimes)
%           scenarioState = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, k);
%           drawnow;
%       end
%
% Use it directly to play a scenario inside your own axes, for example a
% panel of a demo (fcn_AnimateCar3D_demoPanels with KeepAxes=true), where
% the frames may be shown in any order.
%
% FORMAT:
%
%       scenarioState = fcn_AnimateCar3D_startScenario(scenario,...
%           (AxesHandle=axesHandle), (TimeStep=seconds),...
%           (CameraSettings=settings), (CameraFollow=instance),...
%           (FlagShowOptions=flag), (Terrain=terrain), (CameraPitch=flag),...
%           (CameraSwing=degrees), (SwingRange=degrees), (SwingSeed=seed),...
%           (TimeOfDay=timeOfDay), (PreviousState=scenarioState),...
%           (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      input, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      scenario: a structure with Road (a road or road network from
%      fcn_AnimateCar3D_fillRoad), SceneList, Motions, and optionally
%      CenterlineOptions, Name, Description, CameraPitch, TimeOfDay and
%      Seed.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      AxesHandle: the axes to draw the scenario in. Everything already in
%      this axes is deleted first, and its camera is set back to automatic;
%      nothing outside it is touched: the figure is not cleared, the axes
%      is not moved (its Position stays), and the figure's color is not
%      changed (at night, set the figure's color to scenarioState.SkyColor
%      yourself if you want a dark sky behind the scene). Default []: the
%      figure FigNum is cleared and a new axes is made filling the figure
%      below a caption band, as fcn_AnimateCar3D_playScenario does.
%
%      TimeStep: seconds of scenario time between frames. Default 0.1.
%
%      CameraSettings: a CarMesh3D camera (fcn_CarMesh3D_fillCameraSettings).
%      Default: 22 m behind the followed object, 16 m to its right, 10 m
%      up, looking 18 m ahead; [] keeps the camera as it is.
%
%      CameraFollow: the instance the camera follows. Default 'ego'.
%
%      FlagShowOptions: draw the centerline options on the road (solid
%      colored lines). Default true.
%
%      Terrain: the ground. 'auto' (default): when the road is not level,
%      the ground around it from fcn_AnimateCar3D_fillTerrain, else flat
%      ground; a terrain from fcn_AnimateCar3D_fillTerrain to use that one;
%      [] for flat ground always.
%
%      CameraPitch, CameraSwing, SwingRange, SwingSeed, TimeOfDay: as in
%      fcn_AnimateCar3D_playScenario (how the camera tilts on hills, a
%      swinging kite camera, and day or night).
%
%      PreviousState: a scenarioState from an earlier call, or [] (the
%      default). Give it when starting again after the axes was cleared:
%      the old player's leftover graphics (and its hidden scratch figure)
%      are deleted, and when the scenario is the same, its meshes, catalog
%      and terrain are reused instead of being made again (faster).
%
%      FigNum: the figure to draw in when AxesHandle is []. Default 1.
%      (-1: fast mode, no input checks, the current figure.)
%
% OUTPUTS:
%
%      scenarioState: a structure to pass to
%      fcn_AnimateCar3D_drawScenarioFrame, with the fields
%           Scenario: the scenario given
%           Catalog, MeshSet: the catalog and the meshes
%           FrameTimes: the frames' times (a column), from the catalog's
%               start to its end, TimeStep apart
%           Axes, Figure: where the scenario is drawn
%           Anchor: a hidden marker line in the axes. If
%               ~isgraphics(scenarioState.Anchor), the axes was cleared
%               (or deleted): call this function again.
%           RoadHandles: the road's graphics (fcn_AnimateCar3D_plotRoad)
%           Terrain: the terrain drawn ([] for flat ground)
%           TimeOfDay ('day' or 'night'), SkyColor (the figure color
%               playScenario uses: white by day, dark blue at night)
%           CameraSettings, CameraFollow, FollowIndex (the followed
%               object's index in the catalog, [] if none), PitchMode
%               ('none', 'vehicle' or 'road'), SwingFunction ([] or a
%               function of time, degrees), RigBearing ([] until the first
%               frame needs it), StartCamera (the camera as this function
%               leaves it, [position target upVector viewAngle], 1 x 10:
%               shown until the followed object first exists)
%           Criteria: the selector's criteria
%               (fcn_AnimateCar3D_fillDisplayCriteria)
%           SelectorState, PlayerState: [] until the first frame
%           SelectorHistory: the selector's state after each frame played
%               in order from frame 1 ({} to start), so a frame shown out
%               of order matches forward play (see
%               fcn_AnimateCar3D_drawScenarioFrame)
%           LastFrame: the frame drawn last (0: none yet)
%
% DEPENDENCIES:
%
%      fcn_AnimateCar3D_loadMeshes, fcn_AnimateCar3D_buildCatalog,
%      fcn_AnimateCar3D_fillTerrain, fcn_AnimateCar3D_plotTerrain,
%      fcn_AnimateCar3D_plotRoad, fcn_AnimateCar3D_getRoadHeight,
%      fcn_AnimateCar3D_fillDisplayCriteria, fcn_AnimateCar3D_playScene;
%      CarMesh3D: fcn_CarMesh3D_plotScene, fcn_CarMesh3D_fillCameraSettings
%
% EXAMPLES:
%
%       scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange');
%       figure(1); axesHandle = axes;
%       scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=axesHandle);
%       scenarioState = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, 50);
%
%       See the script: script_test_fcn_AnimateCar3D_startScenario.m for a
%       full test suite.
%
% This function was written on 2026_12_17 by S. Brennan (drafted with
% Claude), from the first half of fcn_AnimateCar3D_playScenario
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnimateCar3D_startScenario
%   % * Wrote the code originally, split from fcn_AnimateCar3D_playScenario
%   %   % (everything before its frame loop), drawing into a given axes
%   %   % (AxesHandle) so demo panels can play a scenario a frame at a time
%   %   % (AnimateCar3D D027)
%   % * Second pass: a StartCamera field (the camera as the start leaves
%   %   % it), so fcn_AnimateCar3D_drawScenarioFrame can show it again on
%   %   % frames before the followed object exists, out of order

% TO-DO:
%
% 2026_12_17 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_startScenario
%   % * (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults: it has no class, size, or validator checks, so it
% adds little time to each call. The real input checks are in the
% gated section below, which can be skipped with FigNum=-1 or with
% the MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS environment variable.
arguments

    scenario
    options.AxesHandle = []             % axes to draw in; [] to clear figure FigNum and make one
    options.TimeStep = 0.1              % seconds between frames
    options.CameraSettings = 'default'  % fcn_CarMesh3D_fillCameraSettings; [] keeps the camera
    options.CameraFollow = 'ego'        % instance the camera follows
    options.FlagShowOptions = true      % draw the centerline options
    options.Terrain = 'auto'            % 'auto', a terrain (fcn_AnimateCar3D_fillTerrain), or [] for flat
    options.CameraPitch = []            % [] (the scenario's, else 'none'), false/'none', true/'vehicle', or 'road'
    options.CameraSwing = []            % camera bearing about the object, degrees (180 behind): [], value, [from to], @(t), or 'random'
    options.SwingRange = [-170 -10]     % degrees, for CameraSwing='random'
    options.SwingSeed = []              % seed for 'random'; [] for the scenario's
    options.TimeOfDay = []              % 'day' or 'night'; [] for the scenario's, else 'day'
    options.PreviousState = []          % an earlier scenarioState: its player is cleaned up, its meshes reused
    options.FigNum = 1                  % figure to draw in (when AxesHandle is []); -1 for fast mode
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

        % Check the axes
        if ~isempty(options.AxesHandle) && ~(isscalar(options.AxesHandle) && isgraphics(options.AxesHandle, 'axes'))
            error('AxesHandle must be one axes handle, or []');
        end

        % Check the options
        if ~(isnumeric(options.TimeStep) && isscalar(options.TimeStep) && options.TimeStep > 0)
            error('TimeStep must be a positive number of seconds');
        end
        if ~(ischar(options.CameraSettings) || isstruct(options.CameraSettings) || isempty(options.CameraSettings))
            error('CameraSettings must come from fcn_CarMesh3D_fillCameraSettings, or be []');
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
        if ~isempty(options.PreviousState) && ~(isstruct(options.PreviousState) && isfield(options.PreviousState, 'Anchor'))
            error('PreviousState must be a scenarioState from fcn_AnimateCar3D_startScenario, or []');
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


%%%% Day or night
timeOfDay = options.TimeOfDay;
if isempty(timeOfDay)
    timeOfDay = 'day';
    if isfield(scenario, 'TimeOfDay') && ~isempty(scenario.TimeOfDay)
        timeOfDay = scenario.TimeOfDay;
    end
end
timeOfDay = lower(char(timeOfDay));
flagNight = strcmp(timeOfDay, 'night');
skyColor = [1 1 1];
if flagNight
    skyColor = [0.03 0.04 0.08];                        % (the night sky, also behind the caption)
end

%%%% How the camera swings (a bearing in degrees, as a function of time)
swingFunction = fcn_INTERNAL_swingFunction(options.CameraSwing, options.SwingRange, options.SwingSeed, scenario);

%%%% How the camera tilts
pitchMode = options.CameraPitch;
if isempty(pitchMode)
    pitchMode = 'none';
    if isfield(scenario, 'CameraPitch') && ~isempty(scenario.CameraPitch)
        pitchMode = scenario.CameraPitch;
    end
end
if islogical(pitchMode)
    pitchModes = {'none','vehicle'};
    pitchMode = pitchModes{pitchMode + 1};
end

%%%% An earlier start: clean up its player; reuse its meshes and catalog
%%%% when the scenario is the same
previousState = options.PreviousState;
flagSameScenario = false;
if ~isempty(previousState)
    if isfield(previousState, 'PlayerState') && ~isempty(previousState.PlayerState)
        fcn_AnimateCar3D_playScene([], previousState.MeshSet, PlayerState=previousState.PlayerState, Action='clear', FigNum=-1);
    end
    if isgraphics(previousState.Anchor)
        delete(previousState.Anchor);
    end
    flagSameScenario = isequaln(previousState.Scenario, scenario);
end

%%%% Meshes and the catalog
sceneList = scenario.SceneList;
if flagSameScenario
    meshSet = previousState.MeshSet;
    catalog = previousState.Catalog;
else
    meshIDs = unique({sceneList.MeshID});
    meshSet = fcn_AnimateCar3D_loadMeshes(meshIDs, FigNum=-1);
    catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=scenario.Motions, FigNum=-1);
end

%%%% The figure and axes
axesHandle = options.AxesHandle;
if isempty(axesHandle)
    % As fcn_AnimateCar3D_playScenario: clear the figure; the ground makes
    % a new axes, which is then placed under the caption band
    if isequal(options.FigNum, -1)
        figureHandle = gcf;
    else
        figureHandle = figure(options.FigNum);
    end
    clf(figureHandle);
    set(figureHandle, 'Color', skyColor);
else
    % The given axes: empty it, and set its camera and lighting back to
    % automatic, so nothing from an earlier drawing carries over. Nothing
    % outside it is changed.
    figureHandle = ancestor(axesHandle, 'figure');
    delete(allchild(axesHandle));
    set(axesHandle, 'CameraPositionMode','auto', 'CameraTargetMode','auto', 'CameraUpVectorMode','auto', ...
        'CameraViewAngleMode','auto', 'AmbientLightColor',get(groot,'DefaultAxesAmbientLightColor'), ...
        'Color',get(groot,'DefaultAxesColor'));
    % (fcn_CarMesh3D_plotScene draws into the figure's current axes)
    set(groot, 'CurrentFigure', figureHandle);
    set(figureHandle, 'CurrentAxes', axesHandle);
    figureColor = get(figureHandle, 'Color');
end

%%%% The ground (no grid lines), the road, the centerline options
pathPoints = cell2mat(cellfun(@(motion) motion.Pose(:,1:2), scenario.Motions(:), 'UniformOutput', false));
if isfield(scenario, 'CenterlineOptions') && ~isempty(scenario.CenterlineOptions)
    pathPoints = [pathPoints; cell2mat(cellfun(@(option) option.XY, scenario.CenterlineOptions(:), 'UniformOutput', false))];
end
extent = [min(pathPoints(:,1)) - 150, max(pathPoints(:,1)) + 150, min(pathPoints(:,2)) - 150, max(pathPoints(:,2)) + 150];
terrain = options.Terrain;
if ischar(terrain) && strcmp(terrain, 'auto')
    terrain = [];
    if ~fcn_INTERNAL_isLevel(scenario.Road)
        if flagSameScenario && isfield(previousState, 'Terrain') && ~isempty(previousState.Terrain)
            terrain = previousState.Terrain;
        else
            terrain = fcn_AnimateCar3D_fillTerrain(scenario.Road, FigNum=-1);
        end
    end
end
groundColor = [0.55 0.62 0.48];
if flagNight
    groundColor = 0.40*groundColor;                     % (as dark as the road's night grass, under the night lighting)
end
if isempty(axesHandle)
    fcn_CarMesh3D_plotScene(GroundExtent=extent, GridSpacing=0, GroundColor=groundColor, TimeOfDay=timeOfDay, FigNum=figureHandle.Number);
    axesHandle = get(figureHandle, 'CurrentAxes');
    set(axesHandle, 'Position', [0 0 1 0.9]);
else
    fcn_CarMesh3D_plotScene(GroundExtent=extent, GridSpacing=0, GroundColor=groundColor, TimeOfDay=timeOfDay, FigNum=-1);
    set(figureHandle, 'Color', figureColor);            % (plotScene darkens the figure at night: put it back)
end
zLimits = [-0.5 40];
if ~isempty(terrain)
    delete(findall(axesHandle, 'Type', 'patch'));      % (the flat ground: the terrain replaces it)
    fcn_AnimateCar3D_plotTerrain(terrain, TimeOfDay=timeOfDay, AxesHandle=axesHandle, FigNum=-1);
    extent = [terrain.X([1 end]) terrain.Y([1 end])];
    zLimits = [min(terrain.Z(:)) - 1, max(terrain.Z(:)) + 40];
end
roadHandles = fcn_AnimateCar3D_plotRoad(scenario.Road, FlagShowBanks=isempty(terrain), TimeOfDay=timeOfDay, AxesHandle=axesHandle, FigNum=-1);
if options.FlagShowOptions && isfield(scenario, 'CenterlineOptions')
    pathColors = [0.10 0.35 0.85; 0.85 0.33 0.10; 0.49 0.18 0.56; 0.47 0.67 0.19; 0.30 0.75 0.93; 0.64 0.08 0.18];
    for ith_option = 1:numel(scenario.CenterlineOptions)
        thisOption = scenario.CenterlineOptions{ith_option};
        optionZ = 0.04*ones(size(thisOption.S));
        if ~isempty(terrain)
            optionZ = fcn_AnimateCar3D_getRoadHeight(scenario.Road, thisOption.XY, FigNum=-1) + 0.06;
        end
        line(axesHandle, thisOption.XY(:,1), thisOption.XY(:,2), optionZ, 'LineWidth', 1.5, ...
            'Color', pathColors(mod(ith_option-1, size(pathColors,1))+1,:), 'Tag', 'AnimateCar3D centerline option');
    end
end
axis(axesHandle, 'equal');
axis(axesHandle, 'off');
set(axesHandle, 'XLim', extent(1:2), 'YLim', extent(3:4), 'ZLim', zLimits, 'Projection', 'perspective');

% A hidden marker: if it is gone, the axes was cleared (the frame
% function checks it). (No points, so it never shows or changes limits.)
anchor = line(axesHandle, NaN, NaN, NaN, 'Visible', 'off', 'Tag', 'AnimateCar3D scenario anchor');

%%%% The camera
cameraSettings = options.CameraSettings;
if ischar(cameraSettings) && strcmp(cameraSettings, 'default')
    cameraSettings = fcn_CarMesh3D_fillCameraSettings(Mode='kite', Position=[-22 -16 10], Target=[18 1 0], FieldOfView=45, FigNum=-1);
end
followIndex = find(strcmp({catalog.Objects.Instance}, options.CameraFollow), 1);
% (the camera as the start leaves it: forward play shows it until the
% followed object first exists, so a frame drawn out of order can put it
% back)
startCamera = [get(axesHandle, 'CameraPosition') get(axesHandle, 'CameraTarget') ...
    get(axesHandle, 'CameraUpVector') get(axesHandle, 'CameraViewAngle')];

%%%% The frames
frameTimes = (catalog.TimeStart:options.TimeStep:catalog.TimeEnd)';

scenarioState = struct;
scenarioState.Scenario = scenario;
scenarioState.Catalog = catalog;
scenarioState.MeshSet = meshSet;
scenarioState.FrameTimes = frameTimes;
scenarioState.Axes = axesHandle;
scenarioState.Figure = figureHandle;
scenarioState.Anchor = anchor;
scenarioState.RoadHandles = roadHandles;
scenarioState.Terrain = terrain;
scenarioState.TimeOfDay = timeOfDay;
scenarioState.SkyColor = skyColor;
scenarioState.CameraSettings = cameraSettings;
scenarioState.CameraFollow = options.CameraFollow;
scenarioState.FollowIndex = followIndex;
scenarioState.PitchMode = pitchMode;
scenarioState.SwingFunction = swingFunction;
scenarioState.RigBearing = [];
scenarioState.StartCamera = startCamera;
scenarioState.Criteria = fcn_AnimateCar3D_fillDisplayCriteria();
scenarioState.SelectorState = [];
scenarioState.PlayerState = [];
scenarioState.SelectorHistory = {};
scenarioState.LastFrame = 0;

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

    % (the scene is drawn above, in its axes)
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

%% fcn_INTERNAL_isLevel
function flagLevel = fcn_INTERNAL_isLevel(road)
% True when no road in it has hills or banking
if isfield(road, 'Roads')
    roads = road.Roads;
else
    roads = road;
end
flagLevel = true;
for ith_road = 1:numel(roads)
    if isfield(roads(ith_road), 'ElevationProfile') && ~isempty(roads(ith_road).ElevationProfile)
        records = roads(ith_road).ElevationProfile;
        flagLevel = flagLevel && all([records.A records.B records.C records.D]==0);
    end
    if isfield(roads(ith_road), 'LateralProfile') && isfield(roads(ith_road).LateralProfile, 'Superelevation')
        records = roads(ith_road).LateralProfile.Superelevation;
        flagLevel = flagLevel && all([records.A records.B records.C records.D]==0);
    end
end
end % Ends fcn_INTERNAL_isLevel

%% fcn_INTERNAL_swingFunction
function swingFunction = fcn_INTERNAL_swingFunction(swing, swingRange, swingSeed, scenario)
% The camera's bearing (degrees) as a function of scenario time, or []
% for no swing. Bearings are from the object, relative to its heading:
% 180 behind.
startTime = 0; endTime = 1;
if isfield(scenario, 'Motions') && ~isempty(scenario.Motions)
    startTime = min(cellfun(@(m) m.Time(1), scenario.Motions));
    endTime = max(cellfun(@(m) m.Time(end), scenario.Motions));
end
duration = max(endTime - startTime, eps);
if isempty(swing)
    swingFunction = [];
elseif isa(swing, 'function_handle')
    swingFunction = swing;
elseif ischar(swing) || isstring(swing)
    % (random: a new bearing about every 6 s, eased between, from the seed)
    if isempty(swingSeed)
        swingSeed = 1;
        if isfield(scenario, 'Seed') && ~isempty(scenario.Seed)
            swingSeed = scenario.Seed;
        end
    end
    randomStream = RandStream('mt19937ar', 'Seed', swingSeed);
    Nknots = max(2, ceil(duration/6) + 1);
    knotTimes = linspace(startTime, endTime, Nknots)';
    knotBearings = swingRange(1) + diff(swingRange)*randomStream.rand(Nknots, 1);
    swingFunction = @(t) interp1(knotTimes, knotBearings, min(max(t, startTime), endTime), 'pchip');
elseif isscalar(swing)
    swingFunction = @(t) swing + 0*t;
else
    swingFunction = @(t) swing(1) + (swing(2) - swing(1))*min(max((t - startTime)/duration, 0), 1);
end
end % Ends fcn_INTERNAL_swingFunction
