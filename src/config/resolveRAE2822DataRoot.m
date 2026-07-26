function [data_root, source] = resolveRAE2822DataRoot(explicit_root)
%RESOLVERAE2822DATAROOT Apply the public RAE2822 data-root precedence.
%
% Precedence:
%   1. nonempty options.paths.data_root
%   2. SMPOD_DATA_ROOT
%   3. project-local data/RAE2822

if nargin < 1
    explicit_root = "";
end
explicit_root = string(explicit_root);
environment_root = string(getenv("SMPOD_DATA_ROOT"));

if strlength(explicit_root) > 0
    data_root = explicit_root;
    source = "options.paths.data_root";
elseif strlength(environment_root) > 0
    data_root = environment_root;
    source = "SMPOD_DATA_ROOT";
else
    data_root = fullfile(projectDirectory(), "data", "RAE2822");
    source = "project-local default";
end

if ~isAbsolutePath(data_root)
    data_root = resolveProjectPath(data_root);
end
data_root = string(data_root);
end
