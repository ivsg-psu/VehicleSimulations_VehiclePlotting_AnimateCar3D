%% script_demo_AnimateCar3D_pathLines
% Demo: path lines, the defaults and some options. The same scenario
% twice, side by side (figures 9 and 10): (a) the defaults; (b) thin
% previews, ribbons with a center line, a branch palette, and markers.
%
% How to run: first run script_demo_AnimateCar3D from the repo root (it
% installs the libraries and puts this repo's folders on the path), then
% either choose this demo from its menu, or type:
%       script_demo_AnimateCar3D_pathLines
%
% This script was written on 2026_11_20 by S. Brennan (drafted with
% Claude), as step 9 of script_demo_AnimateCar3D
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v1.0 (2026-12-06)

% REVISION HISTORY:
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - Step 9 of script_demo_AnimateCar3D (drafted with Claude)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from script_demo_AnimateCar3D, step 9, for the demo menu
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
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();   % the demo car (the Fit) and van
carID = demoMeshIDs.Car;
vanID = demoMeshIDs.Van;
meshSet = fcn_AnimateCar3D_loadMeshes({carID, vanID, 'box'}, FigNum=-1);


%% Path lines: the defaults, and some options
% The selector lists path lines (displayList.Paths) and the player draws
% them. The same scenario twice, side by side:
%   (a) the defaults: trails only, each in its object's tint; the ego's
%       path (PathRoles) colored by its own speed (its motion's
%       PathColor, a value at each instant, through PathColormap)
%   (b) thin previews (where each will go), ribbons with a center line,
%       branch colors from a palette, and markers on both (the ego's
%       motion's PathMarker: style 1 at 2 s, style 2 at 5 s)
% The ego speeds up from 8 to 14 m/s; a van ahead in the left lane has
% three maneuvers from 3 s: keep its lane, move left, or cut in.
pathTime = (0:0.1:8)';
pathSpeed = 8 + 6*min(pathTime/6, 1);
pathX = cumtrapz(pathTime, pathSpeed);
egoMarker = zeros(size(pathTime));
egoMarker(abs(pathTime-2) < 1e-9) = 1;
egoMarker(abs(pathTime-5) < 1e-9) = 2;
egoPath = struct('Instance','ego', 'Time',pathTime, 'Pose',[pathX, -1.8*ones(size(pathTime)), zeros(size(pathTime))], ...
    'WheelSpin',repmat(pathX/0.317,1,4), 'PathColor',pathSpeed, 'PathMarker',egoMarker);
smoothStep = @(u) min(1,max(0,u)).^2.*(3 - 2*min(1,max(0,u)));
parentTime = (0:0.1:3)';
vanPath = struct('Instance','van', 'Time',parentTime, 'Pose',[22+10*parentTime, 1.8*ones(size(parentTime)), zeros(size(parentTime))]);
branchTime = (3:0.1:8)';
branchY = {1.8*ones(size(branchTime)), 1.8 + 3.6*smoothStep((branchTime-3)/2.5), 1.8 - 3.6*smoothStep((branchTime-3)/2)};
pathMotions = {egoPath, vanPath};
for ith_branch = 1:3
    pathMotions{end+1} = struct('Instance',sprintf('van_branch%d',ith_branch), 'Time',branchTime, ...
        'Pose',[22+10*branchTime, branchY{ith_branch}, atan2(gradient(branchY{ith_branch}, branchTime), 10*ones(size(branchTime)))]); %#ok<SAGROW>
end
pathRows = struct('instance',{'ego','van','van_branch1','van_branch2','van_branch3'}, ...
    'role',{'ego','confederate','confederate','confederate','confederate'}, 'meshID',{carID,vanID,vanID,vanID,vanID}, ...
    'branchOf',{'','','van','van','van'}, 'branchID',{0,0,1,2,3});
catalog = fcn_AnimateCar3D_buildCatalog(fcn_AnimateCar3D_loadSceneList(pathRows), Motions=pathMotions);
markerStyles = {{'Marker','o','MarkerSize',8}, {'Marker','s','MarkerSize',12,'Color',[0.8 0 0.8],'MarkerFaceColor',[0.8 0 0.8]}};
pathCriteria = {fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={'ego'}, MarkerStyles=markerStyles), ...
    fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={'ego'}, MarkerStyles=markerStyles, PathPreview='thin', ...
    PathLineType='ribbonAndLine', PathColorPolicy='branch', MarkerOn='both')};
pathCaptions = {'(a) defaults: trails, object tints; the ego colored by its speed', ...
    '(b) thin previews, ribbons with a center line, branch palette, markers on both'};
pathStates = cell(2,2);          % {player, selector} for each side
for ith_side = 1:2
    figure(8+ith_side); clf;
    set(gcf, 'Position', [100+660*(ith_side-1) 100 640 360], 'Color', 'w');
    fcn_CarMesh3D_plotScene(GroundExtent=[-20 200 -25 25], GridSpacing=10, FigNum=8+ith_side);
    axis off;
    set(gca, 'Projection', 'perspective');
    fcn_INTERNAL_setCaption(gcf, pathCaptions{ith_side});
end
gifFile = fullfile(repoRoot,'Images','pathLines_options.gif');
gifColorMap = [];
for ith_step = 1:2:numel(pathTime)
    sideImages = cell(1,2);
    cameraPosition = [pathX(ith_step)-18 -12 12];
    cameraTarget = [pathX(ith_step)+30 0 0];
    for ith_side = 1:2
        figure(8+ith_side);
        campos(cameraPosition); camtarget(cameraTarget); camva(40);
        [displayList, pathStates{ith_side,2}] = fcn_AnimateCar3D_selectObjects(catalog, pathTime(ith_step), pathCriteria{ith_side}, ...
            SelectorState=pathStates{ith_side,2}, Camera=gca, MeshSet=meshSet);
        pathStates{ith_side,1} = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=pathStates{ith_side,1}, FigNum=8+ith_side);
        campos(cameraPosition); camtarget(cameraTarget); camva(40);
        drawnow;
        frame = getframe(gcf);
        sideImages{ith_side} = frame.cdata;
    end
    if flagSaveGifs
        rows = min(size(sideImages{1},1), size(sideImages{2},1));
        bothSides = [sideImages{1}(1:rows,:,:), sideImages{2}(1:rows,:,:)];
        if isempty(gifColorMap)
            [frameIndexed, gifColorMap] = rgb2ind(bothSides, 255, 'nodither');
            imwrite(frameIndexed, gifColorMap, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.15);
        else
            imwrite(rgb2ind(bothSides, gifColorMap, 'nodither'), gifColorMap, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.15);
        end
    end
end
for ith_side = 1:2
    fcn_AnimateCar3D_playScene([], meshSet, PlayerState=pathStates{ith_side,1}, Action='clear');
end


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
