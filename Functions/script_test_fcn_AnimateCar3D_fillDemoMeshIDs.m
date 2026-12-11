% script_test_fcn_AnimateCar3D_fillDemoMeshIDs
% Tests: fcn_AnimateCar3D_fillDemoMeshIDs

% REVISION HISTORY:
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_AnimateCar3D_fillDemoMeshIDs
%   % * Wrote the code originally (W016)

% TO-DO:
%
% (none)

%% Set up the workspace
close all

%% Code demos start here
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: the demo vehicles, drawn with their detail levels
figNum = 10001;
titleString = sprintf('DEMO case: the demo vehicles, drawn with their detail levels');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% The vehicle IDs every demo and example uses (FigNum: the figure to draw them in)
demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs(FigNum=figNum);

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isstruct(demoMeshIDs));
assert(isfield(demoMeshIDs,'Car') && ischar(demoMeshIDs.Car));
assert(isfield(demoMeshIDs,'Van') && ischar(demoMeshIDs.Van));

% Check variable values: the validated Fit is the demo car (D018)
assert(strcmp(demoMeshIDs.Car, '2009_Honda_Fit_Sport'));

% Make sure plot opened up
assert(isequal(get(gcf,'Number'),figNum));

%% Test cases start here. These are very simple, usually trivial
%  _______ ______  _____ _______ _____
% |__   __|  ____|/ ____|__   __/ ____|
%    | |  | |__  | (___    | | | (___
%    | |  |  __|  \___ \   | |  \___ \
%    | |  | |____ ____) |  | |  ____) |
%    |_|  |______|_____/   |_| |_____/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=TESTS
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');

%% TEST case: every demo vehicle is in the installed CarMesh3D, with a finished mesh
figNum = 20001;
titleString = sprintf('TEST case: every demo vehicle is in the installed CarMesh3D, with a finished mesh');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();
meshSet = fcn_AnimateCar3D_loadMeshes(struct2cell(demoMeshIDs)', FigNum=-1);
vehicleNames = fieldnames(demoMeshIDs);
for ith_vehicle = 1:numel(vehicleNames)
    fieldName = matlab.lang.makeValidName(demoMeshIDs.(vehicleNames{ith_vehicle}));
    assert(isfield(meshSet, fieldName), 'Demo vehicle %s did not load', demoMeshIDs.(vehicleNames{ith_vehicle}));
    assert(~isempty(meshSet.(fieldName).Full), 'Demo vehicle %s has no finished mesh', demoMeshIDs.(vehicleNames{ith_vehicle}));
end

%% Fast Mode Tests
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs(FigNum=[]);
assert(isstruct(demoMeshIDs));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs(FigNum=-1);
assert(isstruct(demoMeshIDs));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum); close(figNum);

Niterations = 50;
tic;
for ith_test = 1:Niterations
    demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs(FigNum=[]); %#ok<NASGU>
end
slowModeTime = toc;
tic;
for ith_test = 1:Niterations
    demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs(FigNum=-1); %#ok<NASGU>
end
fastModeTime = toc;
fprintf(1,'Fast mode response time (%.0f calls): slow mode %.3f s, fast mode %.3f s\n', ...
    Niterations, slowModeTime, fastModeTime);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% BUG cases
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
% Figures start with 9

close all;
fprintf(1,'Figure: 9XXXXXX: BUG cases\n');

% (none)

%% Fail conditions
if 1==0
    %% An option that does not exist
    fcn_AnimateCar3D_fillDemoMeshIDs(Vehicle='2009_Honda_Fit_Sport');
end

%% Functions follow
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions

% (none)
