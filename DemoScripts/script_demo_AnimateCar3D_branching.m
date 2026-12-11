%% script_demo_AnimateCar3D_branching
% Demo: one vehicle splitting into ten decision branches. First the
% vehicle meshes are loaded with their detail levels (figure 2 shows
% them); then the ego drives straight for 2 s and splits into ten possible
% paths, from a hard left to a hard right (figure 4).
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_branching
%
% This script was written on 2026_11_19 by S. Brennan (drafted with
% Claude), as step 3 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v1.0 (2026-12-06)

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - Steps 2 and 3 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, steps 2 and 3, for the
%   % demo menu (template v1.4 migration, W001). What it draws is
%   % unchanged. Files are found from the repo root, not the current
%   % folder; GIF saving is off by default (flagSaveGifs)
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The car is the demo car from fcn_AnimateCar3D_fillDemoMeshIDs (the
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


%% Load the vehicle meshes, with their detail levels
% Each vehicle is kept as its finished CarMesh3D mesh (drawn when it is
% large on screen) and its ladder of detail levels from CarMesh3D (each
% made for a largest size on screen, down to a box). Figure 2 shows them.
% ('box' is a plain box: for static objects, and for vehicles known only
% by their size)
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
meshSet = fcn_AnimateCar3D_loadMeshes({demoMeshIDs.Car, demoMeshIDs.Van, 'box'}, FigNum=2);


%% One vehicle splitting into ten decision branches
% The ego vehicle drives straight for 2 s, then splits into ten possible
% paths, from a hard left to a hard right. Each branch is drawn
% see-through in its own color, except the chosen one (solid); a line on
% the ground traces each path. The scene player draws whatever the
% display list holds at each step: here the list is built directly from
% the motions (later, the selector will build it).
carID = demoMeshIDs.Car;
carSpec = meshSet.(matlab.lang.makeValidName(carID)).Full.VehicleSpec;
branchMotions = fcn_AnimateCar3D_fillBranchMotions(NumBranches=10, SplitTime=2, Duration=6, ...
    Speed=8, MaxCurvature=1/16, VehicleSpec=carSpec, FigNum=3);
chosenBranch = 4;
Nbranches = numel(branchMotions.Branches);
fraction = linspace(0,1,Nbranches)';
branchColors = [0.15+0.75*fraction, 0.35*ones(Nbranches,1), 0.9-0.75*fraction];   % blue (left) to red (right)
branchAlpha = 0.35*ones(Nbranches,1);
branchAlpha(chosenBranch) = 1;

% The scene and camera
figNum = 4;
figure(figNum); clf;
set(gcf, 'Position', [100 100 800 450], 'Color', 'w');
fcn_CarMesh3D_plotScene(GroundExtent=[-10 70 -40 40], GridSpacing=5, FigNum=figNum);
axis off;
campos([-4 -34 24]); camtarget([30 0 0]); camva(25);
set(gca, 'Projection', 'perspective');

% The animation loop: one display list per step, drawn by the player
timeSteps = (0:0.05:6)';
pathLines = gobjects(Nbranches,1);
playerState = [];
gifFile = fullfile(repoRoot,'Images','branching_tenChoices.gif');
gifFrame = 0;
totalCreated = 0;
totalReused = 0;
for ith_step = 1:numel(timeSteps)
    t = timeSteps(ith_step);
    if t < branchMotions.Parent.SplitTime - 1e-9
        % Before the split: only the ego vehicle
        parent = branchMotions.Parent;
        row = find(parent.Time <= t + 1e-9, 1, 'last');
        displayList = fcn_AnimateCar3D_fillDisplayList(Time=t, Instance=parent.Instance, MeshID=carID, ...
            Pose=parent.Pose(row,:), WheelSpin=parent.WheelSpin(row,:), SteerAngle=parent.SteerAngle(row,:));
    else
        % After the split: every branch, at the same time
        branches = branchMotions.Branches;
        row = find(branches(1).Time <= t + 1e-9, 1, 'last');
        poses = cell2mat(arrayfun(@(b) b.Pose(row,:), branches, 'UniformOutput', false));
        spins = cell2mat(arrayfun(@(b) b.WheelSpin(row,:), branches, 'UniformOutput', false));
        steers = cell2mat(arrayfun(@(b) b.SteerAngle(row,:), branches, 'UniformOutput', false));
        displayList = fcn_AnimateCar3D_fillDisplayList(Time=t, Instance={branches.Instance}, MeshID=carID, ...
            Pose=poses, WheelSpin=spins, SteerAngle=steers, Color=branchColors, Alpha=branchAlpha);

        % Path lines on the ground (drawn by this script for now)
        for ith_branch = 1:Nbranches
            pathXY = branches(ith_branch).Pose(1:row,1:2);
            if ~isgraphics(pathLines(ith_branch))
                pathLines(ith_branch) = line(pathXY(:,1), pathXY(:,2), 0.02*ones(row,1), ...
                    'Color', branchColors(ith_branch,:), 'LineWidth', 1.5 + 1.5*(ith_branch==chosenBranch));
            else
                set(pathLines(ith_branch), 'XData', pathXY(:,1), 'YData', pathXY(:,2), 'ZData', 0.02*ones(row,1));
            end
        end
    end
    playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState, FigNum=figNum);
    totalCreated = totalCreated + playerState.Stats.NumCreated;
    totalReused = totalReused + playerState.Stats.NumReused;
    fcn_INTERNAL_setCaption(gcf, sprintf('t = %.2f s', t));
    drawnow;
    if flagSaveGifs && mod(ith_step-1,2)==0
        % A GIF has only 256 colors. A fixed set (the first frame's 30
        % main colors, an even spread of 216, and the branch colors) keeps
        % the thin colored paths from turning gray.
        gifFrame = gifFrame + 1;
        if gifFrame==1
            firstImage = getframe(gcf);
            [~, firstColors] = rgb2ind(firstImage.cdata, 30, 'nodither');
            [cubeR, cubeG, cubeB] = ndgrid(linspace(0,1,6));
            gifColorMap = [firstColors; cubeR(:) cubeG(:) cubeB(:); branchColors];
        end
        fcn_INTERNAL_saveGifFrameFixedColors(gcf, gifFile, gifFrame, gifColorMap, 0.1);
    end
end
fprintf(1,'Branching demo: %d steps; %d vehicles drawn new, %d reused (the ego''s graphics become a branch).\n', ...
    numel(timeSteps), totalCreated, totalReused);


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
