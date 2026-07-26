%% Fast analytical and data-contract checks

clear
close all
clc

project_directory = fileparts(mfilename("fullpath"));
addpath(fullfile(project_directory, "tests"));
runSmokeTests();
