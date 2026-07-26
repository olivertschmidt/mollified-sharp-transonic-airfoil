function testRAE2822PreparedDataContract()
%TESTRAE2822PREPAREDDATACONTRACT Check MAT-field and dimension validation.

directory = string(tempname);
mkdir(directory);
cleanup = onCleanup(@() rmdir(directory, "s"));

n_samples = 3;
n_nodes = 11;
Alpha = 1:n_samples;
Vinf = 200 + (1:n_samples);
Pressure = zeros(n_samples, n_nodes);
Mach = zeros(n_samples, n_nodes);
Vx = zeros(n_samples, n_nodes);
Vy = zeros(n_samples, n_nodes);
Xcoordinate = zeros(n_samples, n_nodes);
Ycoordinate = zeros(n_samples, n_nodes);
save(fullfile(directory, "RAE2822_cyc.mat"), ...
    "Alpha", "Vinf", "Pressure", "Mach", "Vx", "Vy", ...
    "Xcoordinate", "Ycoordinate");
Airfoil = [0, 0; 1, 0; 0, 0];
save(fullfile(directory, "RAE2822.mat"), ...
    "Alpha", "Vinf", "Pressure", "Mach", "Vx", "Vy", ...
    "Xcoordinate", "Ycoordinate", "Airfoil");

[is_valid, report] = validatePreparedRAE2822Data( ...
    directory, "RAE2822_cyc.mat", "RAE2822.mat");
assert(is_valid);
assert(report.training_samples == n_samples);
assert(report.testing_samples == n_samples);
assert(report.nodes_per_sample == n_nodes);
clear cleanup
end
