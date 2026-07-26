function project_directory = projectDirectory()
%PROJECTDIRECTORY Absolute path to this MATLAB project.

config_directory = fileparts(mfilename("fullpath"));
src_directory = fileparts(config_directory);
project_directory = fileparts(src_directory);
end
