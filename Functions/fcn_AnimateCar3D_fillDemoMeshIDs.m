function demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs(options)
%% fcn_AnimateCar3D_fillDemoMeshIDs
% The vehicle meshes the AnimateCar3D demos and examples use, in one
% place: change a demo vehicle here, and every demo and example follows.
% The IDs are CarMesh3D vehicle IDs (folders under CarMesh3D's Data
% folder, each with a finished mesh and detail levels).
%
% FORMAT:
%
%      demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs((FigNum=figNum))
%
% INPUTS:
%
%      (none required)
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: a figure number to draw each demo vehicle and its detail
%      levels (as fcn_AnimateCar3D_loadMeshes draws them).
%      Empty (default) for no figure; -1 for fast mode (no input checks).
%
% OUTPUTS:
%
%      demoMeshIDs: a structure with fields
%           Car: the car every demo and example uses, ego and traffic
%               (the 2009 Honda Fit Sport, a validated mesh)
%           Van: the van some demos use for confederates and traffic
%               (the 2014 Ford Transit Connect cargo van)
%
% DEPENDENCIES:
%
%      fcn_AnimateCar3D_loadMeshes (only for the figure)
%
% EXAMPLES:
%
%       demoMeshIDs = fcn_AnimateCar3D_fillDemoMeshIDs();
%       meshSet = fcn_AnimateCar3D_loadMeshes({demoMeshIDs.Car, demoMeshIDs.Van, 'box'});
%
%       See the script: script_test_fcn_AnimateCar3D_fillDemoMeshIDs.m
%       for a full test suite.
%
% This function was written on 2026_12_11 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnimateCar3D_fillDemoMeshIDs
%   % * Wrote the code originally (W016, D018): the demos and examples
%   %   % move from CarMesh3D's sample car and the 2013 Prius to the
%   %   % validated 2009 Honda Fit Sport. The frame-rate test keeps the
%   %   % Prius, so its timings stay comparable (D019)

% TO-DO:
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu
% - In fcn_AnimateCar3D_fillDemoMeshIDs
%   % * Add more validated vehicles here (for variety in traffic) as
%   %   % CarMesh3D validates them



% Declare the inputs. This block only names the inputs and sets the
% option defaults: it has no class, size, or validator checks, so it
% adds little time to each call. The real input checks are in the
% gated section below, which can be skipped with FigNum=-1 or with
% the MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS environment variable.
arguments

    options.FigNum = []           % figure to draw the demo vehicles; -1 for fast mode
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
        % arguments block above; there are no other inputs to check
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

%%%% EDIT HERE: the demo vehicles (CarMesh3D vehicle IDs)
demoMeshIDs.Car = '2009_Honda_Fit_Sport';
demoMeshIDs.Van = '2014_Ford_TransitConnect_XLTCargoLWB';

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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots
    % Each demo vehicle and its detail levels, as fcn_AnimateCar3D_loadMeshes
    % draws them
    fcn_AnimateCar3D_loadMeshes(struct2cell(demoMeshIDs)', FigNum=figNum);
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
