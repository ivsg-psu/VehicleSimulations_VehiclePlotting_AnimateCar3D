%% script_demo_AnimateCar3D_pedestriansGate
% Demo: pedestrians and a moving item. Seven pedestrians cross the road;
% the ego stops for them, then drives on to a parking gate whose arm
% rises as the ego comes near (figure 9). Objects with no vehicle mesh
% are simple shapes (fcn_AnimateCar3D_fillSimpleShape).
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_pedestriansGate
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 8 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v1.0 (2026-12-06)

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

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell in the narrated, assertion-evidence style: one figure, titled
%   % with the menu option (W002)


%% Settings for this demo
% Save the animation as a GIF in the Images folder? (true rewrites the
% README's committed GIF)
flagSaveGifs = false;
% (a script that remakes all the README's GIFs turns saving on by setting
% the environment variable MATLABFLAG_ANIMATECAR3D_SAVE_GIFS to '1')
if strcmp(getenv('MATLABFLAG_ANIMATECAR3D_SAVE_GIFS'), '1')
    flagSaveGifs = true;
end

%% Check that this repo is set up
if ~exist('fcn_AnimateCar3D_playScene','file') || ~exist('fcn_CarMesh3D_plotVehicle','file')
    error('Run script_demo_AnimateCar3D first, from the repo root: it installs CarMesh3D and puts this repo''s folders on the path.');
end
repoRoot = fileparts(fileparts(mfilename('fullpath')));   % this script is in <repo>/DemoScripts

%% The vehicle meshes, with their detail levels
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit)
carID = demoMeshIDs.Car;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, 'box'}, FigNum=-1);
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;


%% Pedestrians and a moving item: a crosswalk and a parking gate
% Simple shapes (fcn_AnimateCar3D_fillSimpleShape) for objects that have
% no vehicle mesh. Seven pedestrians (role 'pedestrian', shape
% 'pedestrian') cross the road; the ego stops for them, then drives on to
% a parking gate (role 'movingItem', shape 'bar'), whose arm rises as the
% ego comes near: its pitch changes over time. Posts along the sidewalks
% are static cylinders. Simple shapes are drawn with the far boxes and
% shapes, all in one patch, so a crowd costs little.
dt = 0.1;
egoSpeed = @(t) 10*(t<1.5) + max(0, 10-(10/3)*(t-1.5)).*(t>=1.5 & t<4.5) + ...
    min(10, 2.5*max(0,t-6.5)).*(t>=6.5);
egoGate = fcn_INTERNAL_integrateMotion('ego', (0:dt:16)', [0 -1.8 0], 0, egoSpeed, @(t) 0*t, carSpec);

% The pedestrians: from the south sidewalk to the north one (and one the
% other way), each starting at its own time
walkerColors = [0.80 0.20 0.20; 0.20 0.55 0.25; 0.95 0.75 0.10; 0.45 0.25 0.65; 0.10 0.45 0.75; 0.90 0.45 0.15; 0.30 0.30 0.30];
walkerStarts = [0 0.4 0.9 1.3 1.6 2.0 0.2];
walkerX = [36.4 37.6 36.9 38.2 37.2 36.6 38.0];
gateRows = struct('instance','ego', 'role','ego', 'meshID',carID, 'color',[0.05 0.2 0.6], 'timeOffset',0, 'height',NaN);
gateMotions = {struct('Instance','ego', 'Time',egoGate.Time, 'Pose',egoGate.Pose, 'WheelSpin',egoGate.WheelSpin, ...
    'SteerAngle',egoGate.SteerAngle, 'Signals',egoGate.Signals)};      % a cell array: each motion has only its own fields
for ith_walker = 1:numel(walkerStarts)
    walkTime = (0:0.2:8.5)';
    if ith_walker < numel(walkerStarts)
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
% between 11.2 and 12.6 s
gateTime = (0:0.2:16)';
gatePitch = -1.45*min(1, max(0, (gateTime-11.2)/1.4));
gateRows(end+1) = struct('instance','gate', 'role','movingItem', 'meshID','bar', 'color',[0.95 0.85 0.10], ...
    'timeOffset',0, 'height',NaN);
gateMotions{end+1,1} = struct('Instance','gate', 'Time',gateTime, ...
    'Pose',[85*ones(size(gateTime)), -4.0*ones(size(gateTime)), ones(size(gateTime)), zeros(size(gateTime)), gatePitch, (pi/2)*ones(size(gateTime))]);
gateList = fcn_AnimateCar3D_loadSceneList(gateRows);

% Static: posts along both sidewalks, the gate's post, and two buildings
postX = [0:6:30, 46:6:80];
staticRows = struct('x', num2cell([postX, postX, 85, 20, 70]), ...
    'y', num2cell([-4.4*ones(size(postX)), 4.4*ones(size(postX)), -4.0, 16, 17]), ...
    'meshID', [repmat({'cylinder'}, 1, 2*numel(postX)+1), {'box','box'}], ...
    'length', num2cell([0.25*ones(1,2*numel(postX)), 0.3, 24, 30]), ...
    'width', num2cell([0.25*ones(1,2*numel(postX)), 0.3, 12, 14]), ...
    'height', num2cell([0.9*ones(1,2*numel(postX)), 1.1, 9, 6]), ...
    'color', [repmat({'0.35 0.35 0.38'}, 1, 2*numel(postX)+1), {'0.75 0.70 0.62','0.62 0.66 0.72'}]);
gateStatic = fcn_AnimateCar3D_loadStaticScene(staticRows);
meshSet = fcn_AnimateCar3D_loadMeshes({'pedestrian','bar','cylinder'}, MeshSet=meshSet);
catalog = fcn_AnimateCar3D_buildCatalog(gateList, Motions=gateMotions, StaticScene=gateStatic);
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=200);

figNum = 9;
figure(figNum); clf;
set(gcf, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=[-20 120 -30 30], GridSpacing=10, FigNum=figNum);
axis off;
patch([-20 120 120 -20], [-3.6 -3.6 3.6 3.6], 0.01*[1 1 1 1], [0.35 0.36 0.38], 'EdgeColor','none');   % the road
line([-20 120], [0 0], [0.02 0.02], 'Color', [0.95 0.85 0.3], 'LineWidth', 1.5);
for stripeY = -3.2:0.8:3.2
    patch([35.5 39 39 35.5], stripeY + [-0.2 -0.2 0.2 0.2], 0.02*[1 1 1 1], [0.95 0.95 0.95], 'EdgeColor','none');
end
set(gca, 'Projection', 'perspective');
camva(40);
egoIndex = find(strcmp({catalog.Objects.Instance}, 'ego'), 1);
timeSteps = (0:dt:16)';
playerState = [];
selectorState = [];
gifFile = fullfile(repoRoot,'Images','pedestrians_crosswalkGate.gif');
gifFrame = 0;
for ith_step = 1:numel(timeSteps)
    t = timeSteps(ith_step);
    egoState = fcn_AnimateCar3D_getObjectState(catalog, egoIndex, t, Detail='pose', FigNum=-1);
    campos([egoState.Pose(1)-6, -21, 8]); camtarget([egoState.Pose(1)+13, 1, 0.5]);   % follow the ego
    [displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, ...
        SelectorState=selectorState, Camera=gca, MeshSet=meshSet);
    playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState, FigNum=figNum);
    numWalkers = sum(strcmp(displayList.Boxes.MeshID, 'pedestrian'));
    fcn_INTERNAL_setCaption(gcf, sprintf('t = %.1f s: %d pedestrians; ego speed %.1f m/s; gate arm at %.0f deg', ...
        t, numWalkers, egoSpeed(t), -rad2deg(interp1(gateTime, gatePitch, min(t, gateTime(end))))));
    drawnow;
    if flagSaveGifs && mod(ith_step-1,2)==0
        gifFrame = gifFrame + 1;
        if gifFrame==1
            firstImage = getframe(gcf);
            [~, firstColors] = rgb2ind(firstImage.cdata, 30, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:); walkerColors];   % at most 256 colors
        end
        fcn_INTERNAL_saveGifFrameFixedColors(gcf, gifFile, gifFrame, gifColorMap, 0.2);
    end
end
fcn_AnimateCar3D_playScene([], meshSet, PlayerState=playerState, Action='clear');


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
