%% script_demo_AnimateCar3D_denseTraffic
% Demo: dense traffic from one file, with a panning camera. 300 vehicles
% on a four-lane road, read from ONE long-format traffic file; only what
% the camera sees is drawn, each at the detail its size on screen calls
% for (figure 7).
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_denseTraffic
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 6 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v1.0 (2026-12-06)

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
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
carID = demoMeshIDs.Car;
vanID = demoMeshIDs.Van;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, vanID, 'box'}, FigNum=-1);
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;
staticScene = fcn_AnimateCar3D_loadStaticScene(fullfile(repoRoot,'Data','staticScene_cubeGrid.csv'));


%% Dense traffic from one file, with a panning camera
% 300 vehicles on a four-lane road, read from ONE long-format traffic file
% (id, time, X, Y, yaw, plus a size: a few are trucks drawn as boxes).
% The camera pans slowly along the road while the ego vehicle drives
% faster, so the ego enters the view and then leaves it. The selector
% follows the camera's view: only what the camera sees is drawn, with
% detail set by distance from the camera.
trafficFile = fullfile(repoRoot,'Data','traffic_fourLaneRoad.csv');
if ~isfile(trafficFile)
    fcn_INTERNAL_writeDemoTraffic(trafficFile, 300);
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
egoTime = (0:0.05:15)';
egoDrive = fcn_INTERNAL_integrateMotion('ego', egoTime, [-10 -1.8 0], 0, @(t) 13+0*t, @(t) 0*t, carSpec);
egoRow = fcn_AnimateCar3D_loadSceneList(struct('instance','ego','role','ego','meshID',carID,'color',[0.05 0.2 0.6]));
sceneList = [egoRow; trafficList];
% (Motions as a cell array: the ego's has wheels and lights, the
% traffic's only poses)
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=[{egoDrive}; num2cell(trafficMotions)], StaticScene=staticScene, ...
    CacheFile=fullfile(tempdir,'AnimateCar3D_demoTrafficCatalog.mat'));
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=250);

figNum = 7;
figure(figNum); clf;
set(gcf, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=[-150 450 -90 90], GridSpacing=10, FigNum=figNum);
axis off;
for laneLineY = [-7.2 -3.6 0 3.6 7.2]
    line([-150 450], [laneLineY laneLineY], [0.02 0.02], 'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
end
set(gca, 'Projection', 'perspective');
cameraX = @(t) 20 + 6*t;          % the camera pans at 6 m/s; the ego drives at 13 m/s
playerState = [];
selectorState = [];
gifFile = fullfile(repoRoot,'Images','traffic_cameraPan.gif');
gifFrame = 0;
for ith_step = 1:numel(egoTime)
    t = egoTime(ith_step);
    campos([cameraX(t)-30 -42 24]); camtarget([cameraX(t)+25 0 0]); camva(42);
    [displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, ...
        SelectorState=selectorState, Camera=gca, MeshSet=meshSet);
    playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState, FigNum=figNum);
    stats = selectorState.Stats;
    fcn_INTERNAL_setCaption(gcf, sprintf('t = %.1f s: %d candidates; drawn %d near, %d middle, %d far (merged)', t, ...
        stats.NumCandidates, stats.NumNear, stats.NumMiddle, stats.NumFar));
    drawnow;
    if flagSaveGifs && mod(ith_step-1,3)==0
        gifFrame = gifFrame + 1;
        if gifFrame==1
            firstImage = getframe(gcf);
            [~, firstColors] = rgb2ind(firstImage.cdata, 40, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:)];
        end
        fcn_INTERNAL_saveGifFrameFixedColors(gcf, gifFile, gifFrame, gifColorMap, 0.15);
    end
end
fcn_AnimateCar3D_playScene([], meshSet, PlayerState=playerState, Action='clear');
fprintf(1,'Traffic demo: %d vehicles in the file; at the end, %d candidates near the camera\n', ...
    numel(trafficList), selectorState.Stats.NumCandidates);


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
