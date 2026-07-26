%% RAE2822 shock-mollified parametric POD example
% This is the intended user entry point. Change the options below and run
% the script. The numerical implementation is contained in src/, and the
% interactive and publication plotting routines are in visualization/ and
% publication_figures/.

clear
close all
clc

project_directory = fileparts(fileparts(mfilename("fullpath")));
addpath(project_directory);
addpath(genpath(fullfile(project_directory, "src")));
addpath(genpath(fullfile(project_directory, "visualization")));

% This public example is reduced so a first run completes quickly. Set
% options.paths.data_root explicitly, set SMPOD_DATA_ROOT, or allow the
% default project-local data directory to be populated from Zenodo.
options = reducedRAE2822Options();

[model, results, artifacts] = trainRAE2822Model(options);
generateReducedValidationFigure(model, results, ...
    fullfile(options.paths.output_directory, "reduced_example"));
