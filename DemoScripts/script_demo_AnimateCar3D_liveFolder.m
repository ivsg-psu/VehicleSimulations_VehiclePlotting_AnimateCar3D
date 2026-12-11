%% script_demo_AnimateCar3D_liveFolder
% Demo: live data from a watched folder, with the display criteria
% changed while running. A stand-in for a simulator writes one motion
% file per vehicle into a folder; the animation loop watches the folder,
% updates the catalog, and draws 1 s behind the newest data (figure 8).
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_liveFolder
%
% The watched folder is made in MATLAB's temporary folder (tempdir) and
% deleted at the end.
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 7 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v1.0 (2026-12-06)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Step 7 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 7, for the demo menu
%   % (template v1.4 migration, W001). What it draws is unchanged. It
%   % loads its own meshes and car colors (before, from step 6); files
%   % are found from the repo root, not the current folder; GIF saving
%   % is off by default (flagSaveGifs)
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

%% The vehicle meshes, with their detail levels, and the traffic's colors
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
carID = demoMeshIDs.Car;
vanID = demoMeshIDs.Van;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, vanID, 'box'}, FigNum=-1);
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;
carColors = [0.92 0.92 0.92; 0.70 0.71 0.74; 0.12 0.12 0.14; 0.75 0.12 0.10; 0.18 0.30 0.60; 0.45 0.47 0.50];


%% Live data from a watched folder, with criteria changed while running
% A live source (here the test helper fcn_AnimateCar3D_writeLiveTestFiles,
% standing in for a simulator) writes one motion file per vehicle into a
% folder: each file appears when its vehicle starts, grows as time goes
% on, and is deleted a second after its vehicle is gone. The animation
% loop watches the folder (fcn_AnimateCar3D_watchFolder), updates the
% catalog (fcn_AnimateCar3D_updateCatalog), and draws 1 s behind the
% newest data. Partway through, a person "edits" displayCriteria.txt in
% the folder: first all traffic is merged (each vehicle at its detail
% level, in one patch), then back to the defaults
% (fcn_AnimateCar3D_changeDisplayCriteria). The camera follows the ego.
liveFolder = fullfile(tempdir, 'AnimateCar3D_liveDemo');
if isfolder(liveFolder)
    rmdir(liveFolder, 's');
end
mkdir(liveFolder);

% The vehicles: the ego on the middle lane at 12 m/s; oncoming cars on
% the left lane; faster cars overtaking on the right lane. Each traffic
% vehicle starts at its own time (its time offset), so its file appears
% then. An overtaking car starts 35 m behind the ego (behind the camera)
% and drives long enough to pass the ego and pull far ahead, so it goes
% from near detail, to the low-detail mesh, to a box, and then out of
% the drawn region, by its distance from the camera.
dt = 0.1;
liveDuration = 22;
egoLive = fcn_INTERNAL_integrateMotion('ego', (0:dt:liveDuration)', [0 -1.8 0], 0, @(t) 12+0*t, @(t) 0*t, carSpec);
randomStream = RandStream('mt19937ar', 'Seed', 7);
liveRows = struct('instance','ego', 'role','ego', 'meshID',carID, 'color',[0.05 0.2 0.6], 'timeOffset',0);
liveMotions = egoLive;
for ith_car = 1:22
    flagOncoming = mod(ith_car,2)==1;
    startTime = 0.6*ith_car - 0.5;
    if flagOncoming
        lifeTime = (0:0.2:8)';                  % from 110 m ahead to well behind the camera
        speed = 11 + 3*rand(randomStream);
        startPose = [12*startTime + 110, 1.8, pi];
    else
        lifeTime = (0:0.2:20)';                 % from 35 m behind to 80 m or more ahead
        speed = 18 + 2*rand(randomStream);
        startPose = [12*startTime - 35, -5.4, 0];
    end
    pose = [startPose(1) + cos(startPose(3))*speed*lifeTime, startPose(2)*ones(size(lifeTime)), startPose(3)*ones(size(lifeTime))];
    carName = sprintf('car%02d', ith_car);
    if mod(ith_car,4)==0
        carMesh = vanID;
    else
        carMesh = carID;
    end
    liveRows(end+1) = struct('instance',carName, 'role','traffic', 'meshID',carMesh, ...
        'color',carColors(mod(5*ith_car, size(carColors,1))+1,:), 'timeOffset',startTime); %#ok<SAGROW>
    liveMotions(end+1,1) = struct('Instance',carName, 'Time',lifeTime, 'Pose',pose, 'WheelSpin',[], ...
        'SteerAngle',[], 'Signals',[]); %#ok<SAGROW>
end
liveList = fcn_AnimateCar3D_loadSceneList(liveRows);

% The display criteria at the start, and the "edits" made while running
% (Sizes on screen, in pixels: at 4 s every vehicle but the ego is
% merged, at its detail level; at 7 s back to the defaults.)
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=150);
criteriaFile = fullfile(liveFolder, 'displayCriteria.txt');
criteriaEdits = {4, ["% All traffic merged"; "TopScreenSize = 10000"; "MergeBelowSize = 10000"], 'edited: all traffic merged'; ...
                 7, ["% Back to the defaults"; "TopScreenSize = 105"; "MergeBelowSize = 37"], 'edited: defaults again'};
criteriaNote = 'criteria: as started';

figNum = 8;
figure(figNum); clf;
set(gcf, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=[-60 420 -40 40], GridSpacing=10, FigNum=figNum);
axis off;
for laneLineY = [-7.2 -3.6 0 3.6]
    line([-60 420], [laneLineY laneLineY], [0.02 0.02], 'Color', [0.95 0.95 0.95], 'LineWidth', 1.5);
end

% The live loop is one function, fcn_AnimateCar3D_playLive: it watches
% the folder, updates the catalog and the criteria, points the camera
% (a CarMesh3D 'kite' camera, moved back and to the side), selects,
% draws, and saves GIF frames. Here the data is written in the same loop,
% so it takes one step per call (Steps=1) and is told the time to show (1
% s behind the newest data). A program writing the folder on its own
% needs only one call, which runs until no new data comes:
%       fcn_AnimateCar3D_playLive(liveFolder, meshSet, Criteria=criteria);
cameraSettings = fcn_CarMesh3D_fillCameraSettings(Mode='kite', Position=[-22 -16 10], Target=[18 1 0], FieldOfView=40);
gifFile = '';
if flagSaveGifs
    gifFile = fullfile(repoRoot,'Images','live_watchedFolder.gif');
    if isfile(gifFile)
        delete(gifFile);
    end
end
writerState = [];
playState = [];
writerTimes = (0:dt:liveDuration)';
for ith_step = 1:numel(writerTimes)
    writerTime = writerTimes(ith_step);

    % The live source writes up to now, and a person edits the criteria
    writerState = fcn_AnimateCar3D_writeLiveTestFiles(liveFolder, liveList, liveMotions, writerTime, ...
        LiveState=writerState, DeleteAfter=1);
    for ith_edit = 1:size(criteriaEdits,1)
        if abs(writerTime - criteriaEdits{ith_edit,1}) < dt/2
            writelines(criteriaEdits{ith_edit,2}, criteriaFile);
            criteriaNote = criteriaEdits{ith_edit,3};
        end
    end

    % One step: check the folder every 0.5 s of scene time (a live run
    % would use CheckInterval, in clock time), show 1 s behind the data
    playState = fcn_AnimateCar3D_playLive(liveFolder, meshSet, LiveState=playState, Steps=1, ...
        Criteria=criteria, DefaultMeshID=carID, CheckInterval=Inf, FlagForceCheck=mod(ith_step-1, round(0.5/dt))==0, ...
        ShowTime=writerTime-1, CameraSettings=cameraSettings, Caption=criteriaNote, ...
        GifFile=gifFile, GifEvery=2, GifDelay=0.2, FigNum=figNum);
end
playState = fcn_AnimateCar3D_playLive(liveFolder, meshSet, LiveState=playState, Action='clear');
fprintf(1,'Live demo: %d steps (%d drawn), %d folder checks, %d criteria changes; %.0f ms per step on average\n', ...
    playState.Stats.Steps, playState.Stats.StepsDrawn, playState.Stats.Checks, playState.Stats.CriteriaChanges, ...
    1000*playState.Stats.StepSeconds);
rmdir(liveFolder, 's');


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
