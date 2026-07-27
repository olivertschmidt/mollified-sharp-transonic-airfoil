function exportPublicationFigure(fig, output_file, width_inches, height_inches)
%EXPORTPUBLICATIONFIGURE Apply common sizing and export PNG and FIG.

if nargin < 3
    width_inches = 7.5;
end
if nargin < 4
    height_inches = 4.5;
end

set(fig, "Color", "w", "Units", "inches", ...
    "Position", [1, 1, width_inches, height_inches], ...
    "PaperUnits", "inches", ...
    "PaperPosition", [0, 0, width_inches, height_inches], ...
    "PaperSize", [width_inches, height_inches], ...
    "PaperPositionMode", "manual", ...
    "InvertHardcopy", "off");
drawnow;

[directory, name, extension] = fileparts(output_file);
if strlength(directory) > 0 && exist(directory, "dir") ~= 7
    mkdir(directory);
end
if strlength(extension) == 0
    output_file = fullfile(directory, name + ".png");
end
print(fig, output_file, "-dpng", "-r400");
savefig(fig, fullfile(directory, name + ".fig"));
end
