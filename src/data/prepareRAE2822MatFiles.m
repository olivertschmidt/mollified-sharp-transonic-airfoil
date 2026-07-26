function prepareRAE2822MatFiles(source_directory, output_directory, python_executable)
%PREPARERAE2822MATFILES Run the audited NumPy-to-MAT conversion helper.

if nargin < 3
    python_executable = "";
end
python_executable = detectPythonExecutable(python_executable);
script_file = fullfile(projectDirectory(), ...
    "tools", "prepare_rae2822_data.py");

command = sprintf('"%s" "%s" --input "%s" --output "%s"', ...
    escapeDoubleQuotes(python_executable), ...
    escapeDoubleQuotes(script_file), ...
    escapeDoubleQuotes(source_directory), ...
    escapeDoubleQuotes(output_directory));
[status, output] = system(command, "-echo");
if status ~= 0
    requirements_file = fullfile(projectDirectory(), ...
        "tools", "requirements-data.txt");
    error("RAE2822:PythonConversionFailed", ...
        ["RAE2822 conversion failed with status %d.\n%s\nCreate an " ...
        "isolated Python environment using %s and set " ...
        "options.data.python_executable to that interpreter."], ...
        status, output, requirements_file);
end
end

function executable = detectPythonExecutable(requested)
requested = string(requested);
if strlength(requested) > 0
    candidates = requested;
elseif ispc
    candidates = "python";
else
    candidates = ["python3", "python"];
end

for candidate = candidates
    [status, ~] = system(sprintf('"%s" -c "import numpy, scipy"', ...
        escapeDoubleQuotes(candidate)));
    if status == 0
        executable = candidate;
        return;
    end
end
error("RAE2822:PythonUnavailable", ...
    ["A Python interpreter with NumPy and SciPy is required only for " ...
    "one-time data conversion. No environment was modified."]);
end

function value = escapeDoubleQuotes(value)
value = char(replace(string(value), '"', '\"'));
end
