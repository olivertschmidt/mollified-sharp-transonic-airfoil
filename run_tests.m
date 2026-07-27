%% Fast analytical and data-contract checks

clear
clear functions %#ok<CLFUNC> Discard functions cached from another checkout.
close all
clc

project_directory = fileparts(mfilename("fullpath"));
addpath(fullfile(project_directory, "tests"), "-begin");
rehash path
runSmokeTests();
