%% Reproduce the reported RAE2822 results and figures
% The numerical pipeline is run once. Its model, results, and intermediate
% fields are saved in output/publication_run.mat and reused by every figure
% generator. Set reuse_saved_run to true when only figure formatting or
% selection logic has changed.

clear
close all
clc

project_directory = fileparts(mfilename("fullpath"));
addpath(project_directory);
addpath(fullfile(project_directory, "publication_figures"));

options = publicationOptions();
options.paths.output_directory = fullfile(project_directory, "output");

reuse_saved_run = false;
generate_all_publication_figures(options, reuse_saved_run);
