%% Introduction to and Purpose of the Code
% This is the explanation of the code that can be found by running
%       script_demo_AnimateCar3D.m
% This is a script to demonstrate the functions within the AnimateCar3D code
% library. This code repo is typically located at:
%   https://github.com/ivsg-psu/VehicleSimulations_VehiclePlotting_AnimateCar3D
%
% If you have questions or comments, please contact Sean Brennan at
% sbrennan@psu.edu
%
% IVSG template: main demo v1.4 (2026-12-06)
% IVSG template release: v1.4 (2026-12-06)
%
% The purpose of the code is to animate mesh representations of vehicles
% in 3D scenes, quickly, without needing to install extra toolboxes or
% use 3D immersive visualization toolsets (CARLA, RoadRunner, Simscape,
% etc.).
%
% AnimateCar3D uses the CarMesh3D library for its vehicle meshes and its
% single-vehicle plotting functions. CarMesh3D is installed like any other
% library: its newest GitHub release goes into the Utilities folder (it
% is listed in dependencies.json). This script installs the libraries,
% checks that the installed CarMesh3D still provides what AnimateCar3D
% uses, then opens a menu of the demos in the DemoScripts folder.

% REVISION HISTORY:
%
% 2026_11_19 by Sean Brennan, sbrennan@psu.edu
% - In script_demo_AnimateCar3D
%   % * First prototype of the library (drafted with Claude)
%   % * Core include repos are: {'CarMesh3D'}
%   % * Naming: each function fcn_AnimateCar3D_<name> is tested by
%   %   % script_test_fcn_AnimateCar3D_<name> in the Functions folder;
%   %   % scripts that demonstrate the code more generally are named
%   %   % script_AnimateCar3D_<name>
%   % * Removed the BreakDataIntoLaps template leftovers
%   % * Exactly one copy of CarMesh3D is kept on the path: the installed
%   %   % release (default), or a working copy (flagUseWorkingCarMesh3D)
%
% 2026_11_20 by Sean Brennan, sbrennan@psu.edu
% - In script_demo_AnimateCar3D
%   % * Detail levels set by size on screen (CarMesh3D 2026_11_20): the
%   %   % meshes load with their levels, the selector gets the mesh set,
%   %   % and the display criteria use sizes on screen, not distances
%   % * Motions given as cell arrays where they have different fields
%   %   % (steps 6 and 8), with no empty fields added
%   % * Path lines drawn by the selector and player (step 5 no longer
%   %   % draws its own); step 9, path line options
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Template v1.4 migration (W001; decisions D007 to D009)
%   % * Settings each repo changes are in "Settings for this repo (EDIT
%   %   % HERE)"; the install code is the verbatim IVSG BOOTSTRAP v1.3
%   %   % block at the end of this file, which replaces the older
%   %   % installer functions
%   % * CarMesh3D is listed in dependencies.json and installed like any
%   %   % other library. The code that picked one copy of CarMesh3D
%   %   % (flagUseWorkingCarMesh3D, ANIMATECAR3D_CARMESH3D_PATH,
%   %   % fcn_INTERNAL_selectCarMesh3DCopy) is gone: the bootstrap's
%   %   % fcn_DebugTools_cleanPath keeps other copies off the path (D009)
%   % * The CarMesh3D contract check runs after the install and reports
%   %   % (no longer stops) when the installed CarMesh3D lacks something
%   % * New folder DemoScripts, on the path. The demo steps moved there,
%   %   % one script each, unchanged in what they draw: branching (steps
%   %   % 2 and 3), confederate (5), denseTraffic (6), liveFolder (7),
%   %   % pedestriansGate (8), pathLines (9); and from the root,
%   %   % script_examples_AnimateCar3D.m (now _examples) and
%   %   % script_AnimateCar3D_frameRateTest.m (now _frameRate). Each saves
%   %   % GIFs and results only when its flag is set, so a menu run does
%   %   % not rewrite the README's committed images
%   % * The demo opens with a menu of the demo scripts, copied from the
%   %   % Templates repo's script_demo_Templates (D008); skipped under
%   %   % matlab -batch unless a test scripts its answers
%   % * .gitignore: the menu's memory, Data/answersSoFar_*.mat

% TO-DO:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - Retell each demo in the narrated, assertion-evidence style (W002)
% - Install the CarMesh3D release asked for in W003, then rerun the
%   % contract check


%% Make sure we are running out of root directory
st = dbstack;
thisFile = which(st(1).file);
[filepath,~,~] = fileparts(thisFile);
cd(filepath);


%% Settings for this repo (EDIT HERE)
% Everything a repo changes is in this section. The bootstrap block at the
% end of this file reads these settings; it must not be edited.

% Short name of this repo, as used in function names (fcn_AnimateCar3D_...)
% and in its environment flags (MATLABFLAG_ANIMATECAR3D_...). The bootstrap
% sets the two flags every function reads,
% MATLABFLAG_ANIMATECAR3D_FLAG_CHECK_INPUTS and
% MATLABFLAG_ANIMATECAR3D_FLAG_DO_DEBUG, from this name. (They are spelled
% out here because fcn_DebugTools_testRepoForRelease looks for them as
% text.)
repoSettings.RepoShortName = 'AnimateCar3D';

% The MATLAB release this code is tested on. Users on another release are
% warned at install.
repoSettings.ExpectedRelease = '2025b';

% Folders of this repo to add to the MATLAB path
repoSettings.ProjectFolders = {'Functions','Data','DemoScripts'};

% Class repos only: set to true to create the Submissions and StudentWork
% folders. Folders go on the path only if listed in ProjectFolders above
% (for example 'Assignments' or 'Submissions')
repoSettings.FlagClassRepo = false;

% Dependencies: the GitHub repos this repo needs are listed in the file
% dependencies.json at the repo root, not here (see README.md,
% "Dependencies", for its format).


%% Settings for installed libraries (EDIT HERE)
% Uncomment a line only to override. The live defaults are set by the
% library named on each line.

% (none: AnimateCar3D overrides no library settings)


%% START OF STANDARD INSTALLER CODE %%%%%%%%%
% Only the two flag names below carry the repo's short name.

%%% Clear paths and folders, if needed
if 1==1
	clear flag_AnimateCar3D_Folders_Initialized
end

if 1==0
	fcn_INTERNAL_clearUtilitiesFromPathAndFolders;
end

if 1==0
	% Resets all paths to factory default
	restoredefaultpath;
end


% Do we need to set up the work space?
if ~exist('flag_AnimateCar3D_Folders_Initialized','var') || 0==flag_AnimateCar3D_Folders_Initialized
	fcn_INTERNAL_setupWorkspace(repoSettings);
	flag_AnimateCar3D_Folders_Initialized = 1;
else
	fprintf(1,'Skipping installs as it appears this was completed previously in this session.\n');
end

%%%% END OF STANDARD INSTALLER CODE %%%%%%%%%


%% Check that the installed CarMesh3D provides what AnimateCar3D needs
% (This repo's own step, not part of the template.) The check lists
% anything AnimateCar3D uses that the installed CarMesh3D lacks (see
% README.md, "Checking CarMesh3D"). It reports rather than stops, so the
% menu still opens; demos that need a missing piece will fail until a
% newer CarMesh3D release is installed.
% Older versions of this script stored a working copy's folder in this
% variable, which the check would use; clear it so the installed release
% is checked.
setenv('MATLABFLAG_ANIMATECAR3D_CARMESH3D_ROOT','');
checkReport = fcn_AnimateCar3D_checkCarMesh3D(FlagThrowError=false);
if ~checkReport.Passed
	warning('AnimateCar3D:carMesh3DContract', ...
		'The installed CarMesh3D (%s) lacks %d thing(s) that AnimateCar3D uses (listed above). Some demos may fail until a newer CarMesh3D release is installed.', ...
		checkReport.CarMesh3DName, checkReport.NumFailed);
end


%% Check if repo is ready for release
% Slow: runs every test script in the repo. Use before a release only.
if 1==0
	figNum = 999999;
	repoShortName = ['_' repoSettings.RepoShortName '_'];
	fcn_DebugTools_testRepoForRelease(repoShortName, (figNum));
end

%% Start of Demo Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____ _             _            __   _____                          _____          _
%  / ____| |           | |          / _| |  __ \                        / ____|        | |
% | (___ | |_ __ _ _ __| |_    ___ | |_  | |  | | ___ _ __ ___   ___   | |     ___   __| | ___
%  \___ \| __/ _` | '__| __|  / _ \|  _| | |  | |/ _ \ '_ ` _ \ / _ \  | |    / _ \ / _` |/ _ \
%  ____) | || (_| | |  | |_  | (_) | |   | |__| |  __/ | | | | | (_) | | |___| (_) | (_| |  __/
% |_____/ \__\__,_|_|   \__|  \___/|_|   |_____/ \___|_| |_| |_|\___/   \_____\___/ \__,_|\___|
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Start%20of%20Demo%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

disp('Welcome to the demo code for the AnimateCar3D library!')
disp('(New to AnimateCar3D? Start with demo 1, the examples: the simplest uses, one call each.)')

%% The demo menu
% A menu, in the Command Window, of the demos in the DemoScripts folder:
% type an option's number and press Enter. Each option says about how long
% it takes. The menu runs the demo in the base workspace, so its results
% are there afterward, then prints the one line that runs it outside the
% menu, so it can be copied. q leaves the menu; s clears the "shown"
% marks. The menu remembers which demos were shown in
% Data/answersSoFar_AnimateCar3D_demo.mat (git-ignored). It needs a person
% at the keyboard, so it is skipped when MATLAB was started with -batch,
% unless a test gives it scripted answers (see below). Copied from the
% Templates repo's script_demo_Templates (its rules for demo scripts:
% Errata_MATLAB_Templates, Documents/Documentation_Templates_DemoScripts.md).

% EDIT HERE: false skips the menu (for example, to only install)
flagShowDemoMenu = true;

% EDIT HERE: the demos, one row each: the script's name (in DemoScripts),
% its title, and about how long it takes. This is the only list of demos.
demoList = {
	'script_demo_AnimateCar3D_examples',        'The examples: one call to fill a scenario, one to play it (13 examples)', 'about 10 min';
	'script_demo_AnimateCar3D_branching',       'One vehicle splitting into ten decision branches',      'about 30 s';
	'script_demo_AnimateCar3D_confederate',     'A confederate with branches, and the ego''s responses',  'about 30 s';
	'script_demo_AnimateCar3D_denseTraffic',    'Dense traffic from one file, with a panning camera',     'about 1 min';
	'script_demo_AnimateCar3D_liveFolder',      'Live data from a watched folder, criteria changed while running', 'about 1 min';
	'script_demo_AnimateCar3D_pedestriansGate', 'Pedestrians at a crosswalk, and a parking gate that rises', 'about 30 s';
	'script_demo_AnimateCar3D_pathLines',       'Path lines: the defaults, and some options',              'about 30 s';
	'script_demo_AnimateCar3D_frameRate',       'How fast the player draws dense traffic (timing runs)',   'about 3 min';
	};

if flagShowDemoMenu
	% One menu entry per demo, then "s" and "q"
	demoMenu = struct('MenuChar', cell(1,size(demoList,1)));
	for ith_demo = 1:size(demoList,1)
		demoMenu(ith_demo).MenuChar = sprintf('%.0f', ith_demo);
		demoMenu(ith_demo).Text = sprintf('%s (%s)', demoList{ith_demo,2}, demoList{ith_demo,3});
		% Tells the demo its option number (for its figure's title), runs
		% it in the base workspace, marks it shown, then prints the one
		% line that runs it outside the menu and keeps it on screen until a
		% key is pressed. The menu passes this text through sprintf, so it
		% holds no % or \
		demoMenu(ith_demo).FunctionSubmission = sprintf(['assignin(''base'',''demoMenuChoice'',''%s''); ' ...
			'evalin(''base'',''%s''); answers{%.0f} = ''shown''; ' ...
			'disp('' ''); disp(''The previous demonstration can be run outside the menu via the following command:''); ' ...
			'disp(''    %s''); disp('' ''); disp(''Press any key to return to the menu.''); pause;'], ...
			demoMenu(ith_demo).MenuChar, demoList{ith_demo,1}, ith_demo, demoList{ith_demo,1});
	end
	demoMenu(end+1).MenuChar = 's';
	demoMenu(end).Text = 'Start over: clear the "shown" marks';
	demoMenu(end).FunctionSubmission = 'answers = cell(size(answers));';
	demoMenu(end+1).MenuChar = 'q';
	demoMenu(end).Text = 'Quit the menu';
	demoMenu(end).FunctionSubmission = 'flag_exitMain = 1;';
	[demoMenu.AnswerDefault] = deal(' ');
	[demoMenu.FunctionMore] = deal('');
	[demoMenu.isAllowableMenuOption] = deal(true);
	[demoMenu.AssignmentString] = deal('AnimateCar3D_demo');
	% No line submits anything, so "s" (start over) never asks "Do you
	% really want to submit this?"; Enter, once every demo has been shown,
	% picks "q" (these two fields need DebugTools 2026_12_07b or later;
	% the bootstrap installs the newest release)
	[demoMenu.IsSubmit] = deal(false);
	[demoMenu.IsDefaultWhenDone] = deal(false);
	demoMenu(end).IsDefaultWhenDone = true;

	% Under matlab -batch no one can type, so the menu is skipped, unless a
	% test has listed the answers in MATLABFLAG_DEBUGTOOLS_MENU_RESPONSES
	% (for example '3|q': run demo 3, then quit)
	if batchStartupOptionUsed && isempty(getenv('MATLABFLAG_DEBUGTOOLS_MENU_RESPONSES'))
		fprintf(1,'The demo menu is skipped: MATLAB was started with -batch, so no one can answer it.\n');
	else
		fcn_DebugTools_menuManageSelections(demoMenu);
	end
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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%§

%% IVSG BOOTSTRAP v1.3 (2026-12-06) BEGIN %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Copy this block verbatim from Errata_MATLAB_Templates. Do not edit it:
% everything a repo changes is in "Settings for this repo (EDIT HERE)" at
% the top of this file. A newer version of this block is copied over the
% whole block, from BEGIN to END.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% function fcn_INTERNAL_clearUtilitiesFromPathAndFolders
function fcn_INTERNAL_clearUtilitiesFromPathAndFolders
% Clear out the variables
clear global flag* FLAG*
clear flag*
clear path

% Clear out any path directories under Utilities. pathsep is ';' on
% Windows and ':' on Mac and Linux
path_dirs = regexp(path,pathsep,'split');
utilities_dir = fullfile(pwd,filesep,'Utilities');
for ith_dir = 1:length(path_dirs)
    utility_flag = strfind(path_dirs{ith_dir},utilities_dir);
    if ~isempty(utility_flag)
        rmpath(path_dirs{ith_dir});
    end
end

% Delete the Utilities folder, to be extra clean!
if  exist(utilities_dir,'dir')
    [status,message,message_ID] = rmdir(utilities_dir,'s');
    if 0==status
        error('Unable remove directory: %s \nReason message: %s \nand message_ID: %s\n',utilities_dir, message,message_ID);
    end
end

end % Ends fcn_INTERNAL_clearUtilitiesFromPathAndFolders

%% function fcn_INTERNAL_checkForPriorDebugInstall
function [flag_previousInstallFound, func_handle_autoInstallRepos] = fcn_INTERNAL_checkForPriorDebugInstall

% Initialize default outputs
flag_previousInstallFound = false;
func_handle_autoInstallRepos  = [];

% Look in the Utilities folder for installed DebugTools releases: folders
% only, named DebugTools_<date>, such as DebugTools_2026_12_05
utilitiesFolderSearch = fullfile(pwd,'Utilities');
if exist(utilitiesFolderSearch,'dir')
	listing = dir(fullfile(utilitiesFolderSearch,'DebugTools_*'));
	listing = listing([listing.isdir]);

	% Were any DebugTools installs found?
	if ~isempty(listing)
		% Pick the newest by the date in the folder name, not by
		% alphabetical order: an old DebugTools_v2023_01_18 sorts after
		% DebugTools_2026_12_05. A letter after the date (2026_12_04b)
		% counts as newer than the date alone.
		folderNames = {listing.name};
		sortKeys = cell(size(folderNames));
		for ith_name = 1:length(folderNames)
			dateParts = regexp(folderNames{ith_name}, '(\d{4})[_.](\d{2})[_.](\d{2})([a-z]?)', 'tokens', 'once');
			if isempty(dateParts)
				sortKeys{ith_name} = '';
			else
				sortKeys{ith_name} = cat(2, dateParts{:});
			end
		end
		[~, sortOrder] = sort(sortKeys);

		flag_previousInstallFound = true; % Mark flag that it was found
		mostRecentDebugInstall = fullfile(utilitiesFolderSearch, folderNames{sortOrder(end)}, 'Functions');

		currentFolder = pwd; % Save the current folder

		cd(mostRecentDebugInstall); % Move into the utilities folder

		% Create the function handle
		func_handle_autoInstallRepos = @fcn_DebugTools_autoInstallRepos;

		% Return to the root directory
		cd(currentFolder);
	end
end
end % Ends fcn_INTERNAL_checkForPriorDebugInstall


%% function fcn_INTERNAL_checkForAutoinstall
function [flag_previousInstallFound, func_handle_autoInstallRepos] = fcn_INTERNAL_checkForAutoinstall

flag_previousInstallFound = false;

% Navigate to the Utilities directory
autoinstallFolderSearch = fullfile(pwd,'Installer');
if exist(autoinstallFolderSearch,'dir')
	flag_previousInstallFound = true;% Set flag to indicate it was found
	currentFolder = pwd; % Save the current folder
	cd(autoinstallFolderSearch); % Move into the Installer folder
	func_handle_autoInstallRepos = @fcn_DebugTools_autoInstallRepos; % Create function handle
	cd(currentFolder); % Return to the root directory
end
end % fcn_INTERNAL_checkForAutoinstall

%% fcn_INTERNAL_setupWorkspace
function fcn_INTERNAL_setupWorkspace(repoSettings)

%% Install dependencies
% The repos this repo needs are listed in dependencies.json at its root.
% Only direct dependencies are listed there: each library lists its own,
% and the installer installs those too. DebugTools is always installed
% first and is never listed.
[dependencyURLs, dependencySubfolders, dependencyNames] = fcn_INTERNAL_readDependencyList(fullfile(pwd,'dependencies.json'));
fprintf(1,'This %s repo needs (dependencies.json): %s\n', repoSettings.RepoShortName, ...
	strjoin([{'DebugTools'}, dependencyNames], ', '));

% Check if prior installs exist
[flag_previousDebugFound, func_handle_autoInstallReposDebug] = fcn_INTERNAL_checkForPriorDebugInstall;
[flag_previousAutoinstallFound, func_handle_autoInstallReposAutoinstall] = fcn_INTERNAL_checkForAutoinstall;

if ~flag_previousDebugFound && ~flag_previousAutoinstallFound
	error('Installers are missing. Irrecoverable error!');
else
	% Decide which autoInstaller to use, defaulting to the most recent
	% one
	if flag_previousDebugFound
		func_handle_autoInstallRepos = func_handle_autoInstallReposDebug;
	else
		func_handle_autoInstallRepos = func_handle_autoInstallReposAutoinstall;
	end
end

% Clear prior global variable flags
clear global FLAG_*

% Call the function to do the install. Offline (or near GitHub's hourly
% limit), the installer itself uses the newest installed release of each
% library, and stops with one error listing any that are missing.
func_handle_autoInstallRepos(dependencyURLs, dependencySubfolders, (0), (-1));

%% Class repos only: create the Submissions and StudentWork folders
% Done before the path is set, so that Submissions exists when it is added
if repoSettings.FlagClassRepo
	if ~exist(fullfile(pwd,'Submissions'),'dir')
		mkdir('Submissions');
	end
	if ~exist(fullfile(pwd,'StudentWork'),'dir')
		mkdir('StudentWork');
	end
end

% Add this repo's folders to the path. ProjectFolders is the only list of
% folders put on the path, including class folders such as Assignments
this_project_folders = repoSettings.ProjectFolders;
fprintf(1,'\tAdding this project folders to the path: \n');
for ith_folder = 1:length(this_project_folders)
	thisFolder = this_project_folders{ith_folder};
	fprintf(1,'\t\tAdding subfolder: %s\n',thisFolder);
end
fcn_DebugTools_addSubdirectoriesToPath(pwd,this_project_folders)

% Take off the path any folders that could hide this repo's functions
% (other repos' library copies, older releases, same-named functions).
% This session only: restarting MATLAB gives back the usual path. The
% check keeps this working with a DebugTools older than the function.
if exist('fcn_DebugTools_cleanPath','file')
	fcn_DebugTools_cleanPath(RepoRoot=pwd);
end


%% Set environment flags for input checking in this library
% These are values to set if we want to check inputs or do debugging
upperName = upper(repoSettings.RepoShortName);
setenv(sprintf('MATLABFLAG_%s_FLAG_CHECK_INPUTS',upperName),'1');
setenv(sprintf('MATLABFLAG_%s_FLAG_DO_DEBUG',upperName),'0');


%% Set up warnings
thisVersion = version('-release');
thisVersionYear = str2double(thisVersion(1:4));
expectedRelease = repoSettings.ExpectedRelease;
expectedYear = str2double(expectedRelease(1:4));

% Confirm that this is the expected release
if ~strcmpi(thisVersion,expectedRelease)

	% Save current backtrace state, turn it off, issue the warning, then restore
	saved = warning("query","backtrace");
	warning("off","backtrace");
	if thisVersionYear<expectedYear
		warning('Expected MATLAB release %s, but found older release %s instead.',expectedRelease,thisVersion);
		fcn_DebugTools_cprintf('*red','Many errors may be introduced by using an older MATLAB version.\n Users of out-of-date versions are far more likely to face additional challenges in running this code.\n');
	else
		warning('Expected MATLAB release %s, but found release %s instead.',expectedRelease,thisVersion);
		fcn_DebugTools_cprintf('*red','Other versions have not been tested yet but should work.\nPlease report any code discrepancies so that the code can remain up-to-date!\n');
	end
	warning(saved);
	fprintf(1,'Press any key to continue.\n');
	pause;
end

thisPath = pwd;

% Confirm that path contains no spaces
if contains(thisPath,' ')
	warning('A space character was found in the working path: %s. Spaces in file names and paths can cause evaluation errors in some of the functions within this code set.',thisPath);
	fcn_DebugTools_cprintf('*red','Please consider installing the code into a folder that has no spaces.');
	fprintf(1,'Press any key to continue.\n');
	pause;
end

% Confirm that path contains no minus signs
if contains(thisPath,'-')
	warning('A minus character was found in the working path: %s. Minus signs in file names and paths will cause evaluation errors in some of the functions within this code set.',thisPath);
	fcn_DebugTools_cprintf('*red','Please re-install the code into a folder that has no minus signs in the path name.');
	fprintf(1,'Press any key to continue.\n');
	pause;
end


end % Ends fcn_INTERNAL_setupWorkspace

%% fcn_INTERNAL_readDependencyList
function [dependencyURLs, dependencySubfolders, dependencyNames] = fcn_INTERNAL_readDependencyList(listFile)
% Reads dependencies.json, the list of the repos this repo needs. Uses
% only MATLAB's own jsondecode, because DebugTools may not be installed
% yet. The file holds a list, [] when there are none, such as:
%   [ {"Name": "PathClass",
%      "URL": "https://github.com/ivsg-psu/PathPlanning_PathTools_PathClassLibrary",
%      "Subfolders": ["Functions", "Data"]} ]
% A missing file counts as an empty list.
dependencyURLs = {};
dependencySubfolders = {};
dependencyNames = {};
if ~exist(listFile,'file')
	return;
end

dependencyList = jsondecode(fileread(listFile));

% jsondecode gives a struct array when every entry has the same fields,
% and a cell array of structs when they differ: make both a cell array
if isstruct(dependencyList)
	dependencyList = num2cell(dependencyList);
elseif ~iscell(dependencyList) && ~isempty(dependencyList)
	error('%s must hold a list of entries, [] when there are none.', listFile);
end

for ith_repo = 1:length(dependencyList)
	thisEntry = dependencyList{ith_repo};
	if ~isstruct(thisEntry) || ~all(isfield(thisEntry,{'Name','URL','Subfolders'}))
		error('Entry %d of %s needs the fields Name, URL and Subfolders.', ith_repo, listFile);
	end
	dependencyNames{ith_repo} = thisEntry.Name; %#ok<AGROW>
	dependencyURLs{ith_repo} = thisEntry.URL; %#ok<AGROW>
	% One subfolder decodes as text, several as a cell array: make both a
	% row cell array
	dependencySubfolders{ith_repo} = reshape(cellstr(thisEntry.Subfolders),1,[]); %#ok<AGROW>
end
end % Ends fcn_INTERNAL_readDependencyList

%% IVSG BOOTSTRAP v1.3 (2026-12-06) END %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
