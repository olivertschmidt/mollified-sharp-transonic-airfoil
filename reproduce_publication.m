%% Reproduce the reported RAE2822 results and figures
% The numerical pipeline is run once. Its model, results, and intermediate
% fields are saved in output/publication_run.mat and reused by every figure
% generator. Set reuse_saved_run to true when only figure formatting or
% selection logic has changed.

clear
clear functions %#ok<CLFUNC> Discard functions cached from another checkout.
close all
clc

project_directory = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(project_directory, "src")), "-begin");
addpath(genpath(fullfile(project_directory, "visualization")), "-begin");
addpath(fullfile(project_directory, "publication"), "-begin");
rehash path

options = publicationOptions();
options.paths.output_directory = fullfile(project_directory, "output");

reuse_saved_run = false;
generate_all_publication_figures(options, reuse_saved_run);
