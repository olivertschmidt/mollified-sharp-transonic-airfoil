function testRAE2822DataRootResolution()
%TESTRAE2822DATAROOTRESOLUTION Verify explicit/env/local precedence.

original = string(getenv("SMPOD_DATA_ROOT"));
cleanup = onCleanup(@() setenv("SMPOD_DATA_ROOT", original));
setenv("SMPOD_DATA_ROOT", fullfile(tempdir, "smpod_env_data"));

[explicit, source] = resolveRAE2822DataRoot( ...
    fullfile(tempdir, "smpod_explicit_data"));
assert(explicit == string(fullfile(tempdir, "smpod_explicit_data")));
assert(source == "options.paths.data_root");

[environment, source] = resolveRAE2822DataRoot("");
assert(environment == string(fullfile(tempdir, "smpod_env_data")));
assert(source == "SMPOD_DATA_ROOT");

setenv("SMPOD_DATA_ROOT", "");
[project_local, source] = resolveRAE2822DataRoot("");
assert(project_local == string(fullfile( ...
    projectDirectory(), "data", "RAE2822")));
assert(source == "project-local default");
clear cleanup
end
