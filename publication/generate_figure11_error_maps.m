function generate_figure11_error_maps(~, results, output_directory)
%GENERATE_FIGURE11_ERROR_MAPS Parameter-space maps for both models.

sets = { ...
    results.mollified_sharp.training, results.mollified_sharp.testing, ...
    results.mollified_sharp.training, results.mollified_sharp.testing};
standard_sets = { ...
    results.standard.training, results.standard.testing, ...
    results.standard.training, results.standard.testing};
fields = ["pressure_l2_relative", "pressure_l2_relative", "cp_mae", "cp_mae"];
column_titles = [ ...
    "training relative $L^2$", "testing relative $L^2$", ...
    "training $C_p$ MAE", "testing $C_p$ MAE"];

fig = figure("Visible", "off");
layout = tiledlayout(fig, 3, 4, "TileSpacing", "compact", "Padding", "compact");
layout.OuterPosition = [0.075, 0, 0.925, 1];
for column = 1:4
    ms_values = fieldValues(sets{column}, fields(column));
    std_values = fieldValues(standard_sets{column}, fields(column));
    common_limits = [min([ms_values; std_values]), max([ms_values; std_values])];

    ax = nexttile(layout, column);
    parameterScatter(ax, sets{column}, ms_values, common_limits);
    title(ax, column_titles(column), "Interpreter", "latex");

    ax = nexttile(layout, 4 + column);
    parameterScatter(ax, standard_sets{column}, std_values, common_limits);

    ax = nexttile(layout, 8 + column);
    difference = ms_values - std_values;
    limit = max(abs(difference), [], "omitnan");
    parameterScatter(ax, sets{column}, difference, [-limit, limit]);
    colormap(ax, publicationDivergingMap(256));
end

annotation(fig, "textbox", [0.002, 0.77, 0.055, 0.08], ...
    "String", sprintf("(a)\nMS"), "EdgeColor", "none", ...
    "HorizontalAlignment", "center", "VerticalAlignment", "middle");
annotation(fig, "textbox", [0.002, 0.45, 0.055, 0.08], ...
    "String", sprintf("(b)\nstd"), "EdgeColor", "none", ...
    "HorizontalAlignment", "center", "VerticalAlignment", "middle");
annotation(fig, "textbox", [0.002, 0.13, 0.055, 0.10], ...
    "String", sprintf("(c)\ndiff."), "EdgeColor", "none", ...
    "HorizontalAlignment", "center", "VerticalAlignment", "middle");

exportPublicationFigure(fig, fullfile(output_directory, ...
    "error_comparison.png"), 7.5, 4.77);
close(fig);
end

function parameterScatter(ax, result_array, color_values, color_limits)
alpha = reshape([result_array.alpha], [], 1);
mach = reshape([result_array.mach], [], 1);
scatter(ax, mach, alpha, 22, color_values, "filled");
if all(isfinite(color_limits)) && diff(color_limits) > 0
    clim(ax, color_limits);
end
colorbar(ax);
colormap(ax, parula(256));
xlabel(ax, "$M_\infty$", "Interpreter", "latex");
ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
grid(ax, "on");
box(ax, "on");
set(ax, "TickLabelInterpreter", "latex");
end

function output = fieldValues(struct_array, field_name)
output = reshape([struct_array.(field_name)], [], 1);
end
