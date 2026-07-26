function tf = isAbsolutePath(path_value)
%ISABSOLUTEPATH True for POSIX, UNC, and drive-letter absolute paths.

path_value = char(string(path_value));
tf = startsWith(path_value, "/") || startsWith(path_value, "\\") || ...
    ~isempty(regexp(path_value, "^[A-Za-z]:[\\/]", "once"));
end
