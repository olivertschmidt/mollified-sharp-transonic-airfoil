function generate_figure07_pod_spectra_modes(model, ~, output_directory)
%GENERATE_FIGURE07_POD_SPECTRA_MODES POD spectra, means, and leading modes.

old_visibility = get(groot, "DefaultFigureVisible");
cleanup = onCleanup(@() set(groot, "DefaultFigureVisible", old_visibility));
set(groot, "DefaultFigureVisible", "off");
before = findall(groot, "Type", "figure");
plotPodSpectrumAndModeDiagnostics(model);
after = findall(groot, "Type", "figure");
fig = setdiff(after, before);
if isempty(fig)
    error("POD diagnostic routine did not create a figure.");
end
fig = fig(1);
exportPublicationFigure(fig, fullfile(output_directory, ...
    "POD_mollified_secI_complete.png"), 7.5, 7.875);
close(fig);
clear cleanup
end
