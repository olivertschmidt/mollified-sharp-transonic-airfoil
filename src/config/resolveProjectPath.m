function resolved = resolveProjectPath(path_value)
%RESOLVEPROJECTPATH Resolve a configurable path relative to the project root.

path_value = string(path_value);
if strlength(path_value) == 0
    resolved = "";
elseif isAbsolutePath(path_value)
    resolved = path_value;
else
    resolved = string(fullfile(projectDirectory(), path_value));
end
end
