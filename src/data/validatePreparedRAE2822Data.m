function [is_valid, report] = validatePreparedRAE2822Data( ...
        data_root, training_file, testing_file)
%VALIDATEPREPAREDRAE2822DATA Validate file presence and array contracts.

training_path = fullfile(data_root, training_file);
testing_path = fullfile(data_root, testing_file);
report = struct( ...
    "training_path", string(training_path), ...
    "testing_path", string(testing_path), ...
    "training_samples", 0, ...
    "testing_samples", 0, ...
    "nodes_per_sample", 0, ...
    "message", "");

if exist(training_path, "file") ~= 2 || exist(testing_path, "file") ~= 2
    is_valid = false;
    report.message = "RAE2822_cyc.mat and/or RAE2822.mat is missing.";
    return;
end

required_fields = ["Alpha", "Vinf", "Pressure", "Mach", "Vx", "Vy", ...
    "Xcoordinate", "Ycoordinate"];
try
    training_info = whos("-file", training_path);
    testing_info = whos("-file", testing_path);
catch exception
    is_valid = false;
    report.message = "MAT-file inspection failed: " + ...
        string(exception.message);
    return;
end

[training_ok, training_samples, training_nodes, training_message] = ...
    validateDatasetInfo(training_info, required_fields, false);
[testing_ok, testing_samples, testing_nodes, testing_message] = ...
    validateDatasetInfo(testing_info, required_fields, true);
is_valid = training_ok && testing_ok && training_nodes == testing_nodes;
report.training_samples = training_samples;
report.testing_samples = testing_samples;
report.nodes_per_sample = training_nodes;
if ~training_ok
    report.message = "Training file: " + training_message;
elseif ~testing_ok
    report.message = "Testing file: " + testing_message;
elseif training_nodes ~= testing_nodes
    report.message = "Training and testing node counts differ.";
else
    report.message = "Prepared MAT files satisfy the RAE2822 array contract.";
end
end

function [ok, n_samples, n_nodes, message] = validateDatasetInfo( ...
        info, required_fields, require_airfoil)
names = string({info.name});
missing = required_fields(~ismember(required_fields, names));
if require_airfoil && ~ismember("Airfoil", names)
    missing(end + 1) = "Airfoil";
end
if ~isempty(missing)
    ok = false;
    n_samples = 0;
    n_nodes = 0;
    message = "missing fields: " + strjoin(missing, ", ");
    return;
end

pressure = info(names == "Pressure");
n_samples = pressure.size(1);
n_nodes = pressure.size(2);
ok = n_samples > 0 && n_nodes > 0;
for field_name = required_fields
    entry = info(names == field_name);
    if field_name == "Alpha" || field_name == "Vinf"
        field_samples = prod(entry.size);
        ok = ok && field_samples == n_samples;
    else
        ok = ok && isequal(entry.size, [n_samples, n_nodes]);
    end
end
if require_airfoil
    airfoil = info(names == "Airfoil");
    ok = ok && numel(airfoil.size) == 2 && airfoil.size(2) == 2;
end
if ok
    message = "valid";
else
    message = "one or more field dimensions violate the data contract";
end
end
