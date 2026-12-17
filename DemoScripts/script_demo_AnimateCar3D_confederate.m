%% script_demo_AnimateCar3D_confederate
% Demo: a confederate with branches, and the ego vehicle's responses. The
% full pipeline: scene list and motions -> object catalog -> selector
% (with display criteria) -> scene player (figure 6).
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_confederate
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 5 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v1.0 (2026-12-06)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Step 5 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 5, for the demo menu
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


%% A confederate with branches, and the ego vehicle's responses
% A confederate van comes up a side street toward the ego's road. At
% 2.5 s it splits into three possible maneuvers: (1) it stops, (2) it
% crosses the road, (3) it turns right onto the road, ahead of the ego.
% At 3 s the ego splits into three responses, each linked (respondsTo) to
% the confederate branch it answers: (1) carry on, (2) brake hard,
% (3) slow and change lanes to the left. Each confederate branch and the
% ego response to it share a color. Brake lights come on when slowing.
vanSpec = meshSet.(matlab.lang.makeValidName(vanID)).Full.VehicleSpec;
dt = 0.05;

% The motions (simple kinematics: speed and curvature over time)
egoMotion  = fcn_INTERNAL_integrateMotion('ego', (0:dt:3)', [0 0 0], 0, @(t) 10+0*t, @(t) 0*t, carSpec);
egoEnd = [egoMotion.Pose(end,:), egoMotion.WheelSpin(end,1)];
responseTime = (3:dt:9)';
laneChange = @(t) (t>=3.3 & t<=5.3) .* (2*pi*3.6/(9*2)^2) .* sin(2*pi*(t-3.3)/2);
egoResponses = [ ...
    fcn_INTERNAL_integrateMotion('ego_carryOn', responseTime, egoEnd(1:3), egoEnd(4), @(t) 10+0*t, @(t) 0*t, carSpec); ...
    fcn_INTERNAL_integrateMotion('ego_brake',   responseTime, egoEnd(1:3), egoEnd(4), @(t) max(0, 10-6*(t-3)), @(t) 0*t, carSpec); ...
    fcn_INTERNAL_integrateMotion('ego_swerve',  responseTime, egoEnd(1:3), egoEnd(4), @(t) max(8, 10-1.5*(t-3)), laneChange, carSpec)];
vanMotion = fcn_INTERNAL_integrateMotion('van', (0:dt:2.5)', [70 -45 pi/2], 0, @(t) 8+0*t, @(t) 0*t, vanSpec);
vanEnd = [vanMotion.Pose(end,:), vanMotion.WheelSpin(end,1)];
maneuverTime = (2.5:dt:9)';
rightTurn = @(t) -(1/10) * (t >= 2.5+15/8 & t < 2.5+15/8+(pi*10/2)/8);
vanManeuvers = [ ...
    fcn_INTERNAL_integrateMotion('van_stops',   maneuverTime, vanEnd(1:3), vanEnd(4), @(t) max(0, 8-5*(t-2.5)), @(t) 0*t, vanSpec); ...
    fcn_INTERNAL_integrateMotion('van_crosses', maneuverTime, vanEnd(1:3), vanEnd(4), @(t) 8+0*t, @(t) 0*t, vanSpec); ...
    fcn_INTERNAL_integrateMotion('van_turns',   maneuverTime, vanEnd(1:3), vanEnd(4), @(t) 8+0*t, rightTurn, vanSpec)];

% The scene list (in memory here; it could equally be a CSV file read
% with fcn_AnimateCar3D_loadSceneList)
pairColors = [0.20 0.65 0.25; 0.95 0.55 0.10; 0.55 0.30 0.80];
sceneRows = struct('instance', {'ego','ego_carryOn','ego_brake','ego_swerve','van','van_stops','van_crosses','van_turns'}, ...
    'role', {'ego','ego','ego','ego','confederate','confederate','confederate','confederate'}, ...
    'meshID', {carID, carID, carID, carID, vanID, vanID, vanID, vanID}, ...
    'branchOf', {'','ego','ego','ego','','van','van','van'}, 'branchID', {0,1,2,3,0,1,2,3}, ...
    'respondsTo', {'','van_stops','van_crosses','van_turns','','','',''}, ...
    'color', {[],pairColors(1,:),pairColors(2,:),pairColors(3,:),[],pairColors(1,:),pairColors(2,:),pairColors(3,:)});
sceneList = fcn_AnimateCar3D_loadSceneList(sceneRows);

% The catalog, with the cube grid as the static scene
staticScene = fcn_AnimateCar3D_loadStaticScene(fullfile(repoRoot,'Data','staticScene_cubeGrid.csv'));
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=[egoMotion; egoResponses; vanMotion; vanManeuvers], ...
    StaticScene=staticScene, FigNum=5);

% Display criteria: the camera's view (the default), out to 250 m; each
% object's detail is set by its size on screen. Confederates are drawn
% in full, like the ego. Path lines are on by default: each branch's
% trail, in its color, from the split point (and each parent's, up to it).
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=250, ...
    FixedTiers={'ego','near'; 'confederate','near'}, BranchAlpha=0.55);

% The scene, camera, and loop
figNum = 6;
figure(figNum); clf;
set(gcf, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=[-60 200 -80 80], GridSpacing=10, FigNum=figNum);
axis off;
line([-60 200], [-1.8 -1.8], [0.02 0.02], 'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);   % road edges
line([-60 200], [5.4 5.4], [0.02 0.02], 'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
campos([42 34 21]); camtarget([70 -10 0]); camva(44);
set(gca, 'Projection', 'perspective');
timeSteps = (0:dt:9)';
playerState = [];
selectorState = [];
gifFile = fullfile(repoRoot,'Images','confederate_branchesAndResponses.gif');
gifFrame = 0;
for ith_step = 1:numel(timeSteps)
    t = timeSteps(ith_step);
    [displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, ...
        SelectorState=selectorState, Camera=gca, MeshSet=meshSet);
    playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState, FigNum=figNum);

    fcn_INTERNAL_setCaption(gcf, sprintf('t = %.2f s', t));
    drawnow;
    if flagSaveGifs && mod(ith_step-1,2)==0
        gifFrame = gifFrame + 1;
        if gifFrame==1
            firstImage = getframe(gcf);
            [~, firstColors] = rgb2ind(firstImage.cdata, 30, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:); pairColors; criteria.ConfederateColor];
        end
        fcn_INTERNAL_saveGifFrameFixedColors(gcf, gifFile, gifFrame, gifColorMap, 0.1);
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
