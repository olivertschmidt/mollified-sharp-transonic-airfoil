%% Reduced RAE2822 preprocessing-to-figure integration check
% This non-production run covers interpolation, the RAE2822 data adapter,
% shock preprocessing, POD/GPR training, prediction, error evaluation, and
% figure export. Missing source data are prepared from the pinned Zenodo
% record. Use reproduce_publication for reported results.

clear
close all
clc

project_directory = fileparts(fileparts(mfilename("fullpath")));
addpath(project_directory);
addpath(genpath(fullfile(project_directory, "src")));
addpath(genpath(fullfile(project_directory, "visualization")));

options = reducedRAE2822Options();
[model, results] = trainRAE2822Model(options);
figure_file = generateReducedValidationFigure( ...
    model, results, fullfile(options.paths.output_directory, ...
    "reduced_integration"));
fprintf("Reduced integration figure: %s\n", figure_file);
