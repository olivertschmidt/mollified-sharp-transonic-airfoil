%% RAE2822 shock-mollified parametric POD example
% This is the intended user entry point. Change the options below and run
% the script. The numerical implementation is contained in src/, and the
% interactive and publication plotting routines are in visualization/ and
% publication/.

clear
clear functions %#ok<CLFUNC> Discard functions cached from another checkout.
close all
clc

project_directory = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(project_directory, "src")), "-begin");
addpath(genpath(fullfile(project_directory, "visualization")), "-begin");
rehash path

% This public example is reduced so a first run completes quickly. Set
% options.paths.data_root explicitly, set SMPOD_DATA_ROOT, or allow the
% default project-local data directory to be populated from Zenodo.
options = reducedRAE2822Options();

[model, results, artifacts] = trainRAE2822Model(options);
generateReducedValidationFigure(model, results, ...
    fullfile(options.paths.output_directory, "reduced_example"));
