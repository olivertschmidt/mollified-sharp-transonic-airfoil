function generate_figure09_shock_features(model, results, ~, output_directory)
%GENERATE_FIGURE09_SHOCK_FEATURES Compare detected shock geometry and jumps.

ms = results.mollified_sharp.shock_features;
standard = collectStandardShockFeatureResults(model);
ms = sortrows(ms, ["sample_id", "sector_index"]);
standard = sortrows(standard, ["sample_id", "sector_index"]);
if ~isequal(ms.sample_id, standard.sample_id) || ...
        ~isequal(ms.sector_index, standard.sector_index)
    error("Shock-feature tables do not contain matching rows.");
end

blue = [0.00, 0.45, 0.74];
orange = [0.85, 0.33, 0.10];
fig = figure("Visible", "off");
layout = tiledlayout(fig, 2, 2, "TileSpacing", "compact", "Padding", "compact");

ax = nexttile(layout);
ms_values = ms.location_error(ms.ref_active & ms.pred_active);
standard_values = standard.location_error( ...
    standard.ref_active & standard.pred_active);
edges = commonEdges([ms_values; standard_values], 20);
hold(ax, "on");
histogram(ax, ms_values, edges, "Normalization", "probability", ...
    "FaceColor", blue, "FaceAlpha", 0.55, "EdgeColor", "none");
histogram(ax, standard_values, edges, "Normalization", "probability", ...
    "FaceColor", orange, "FaceAlpha", 0.45, "EdgeColor", "none");
hold(ax, "off");
xlabel(ax, "$\|\widehat{\mathbf{x}}^\star_\ell-\mathbf{x}^\star_\ell\|$", ...
    "Interpreter", "latex");
ylabel(ax, "fraction", "Interpreter", "latex");
title(ax, "(a) shock-location error", "Interpreter", "latex");
legend(ax, ["mollified--sharp", "standard POD--GPR"], ...
    "Interpreter", "latex", "Location", "best", "FontSize", 7);
formatAxes(ax);

ax = nexttile(layout);
sector_indices = unique(ms.sector_index(:)');
hold(ax, "on");
for k = 1:numel(sector_indices)
    sector = sector_indices(k);
    ms_mask = ms.sector_index == sector & ms.ref_active & ms.pred_active;
    std_mask = standard.sector_index == sector & ...
        standard.ref_active & standard.pred_active;
    swarmchart(ax, repmat(k - 0.15, nnz(ms_mask), 1), ...
        ms.x_error(ms_mask), 9, blue, "filled", ...
        "MarkerFaceAlpha", 0.4, "XJitterWidth", 0.16);
    swarmchart(ax, repmat(k + 0.15, nnz(std_mask), 1), ...
        standard.x_error(std_mask), 9, orange, "filled", ...
        "MarkerFaceAlpha", 0.35, "XJitterWidth", 0.16);
    plotMedian(ax, k - 0.15, ms.x_error(ms_mask), blue);
    plotMedian(ax, k + 0.15, standard.x_error(std_mask), orange);
end
yline(ax, 0, "k:");
hold(ax, "off");
xticks(ax, 1:numel(sector_indices));
xticklabels(ax, ["I", "II", "III", "IV"]);
xlabel(ax, "sector $\ell$", "Interpreter", "latex");
ylabel(ax, "$\widehat{x}^\star_\ell-x^\star_\ell$", ...
    "Interpreter", "latex");
title(ax, "(b) signed streamwise error", "Interpreter", "latex");
formatAxes(ax);

ax = nexttile(layout);
percentages = zeros(numel(sector_indices), 4);
for k = 1:numel(sector_indices)
    mask = ms.sector_index == sector_indices(k);
    n = max(nnz(mask), 1);
    percentages(k, :) = 100 / n * [ ...
        sum(ms.ref_active(mask) & ~ms.pred_active(mask)), ...
        sum(standard.ref_active(mask) & ~standard.pred_active(mask)), ...
        sum(~ms.ref_active(mask) & ms.pred_active(mask)), ...
        sum(~standard.ref_active(mask) & standard.pred_active(mask))];
end
bars = bar(ax, percentages, "grouped");
bars(1).FaceColor = blue;
bars(2).FaceColor = orange;
bars(3).FaceColor = 0.55 * blue + 0.45;
bars(4).FaceColor = 0.55 * orange + 0.45;
xticks(ax, 1:numel(sector_indices));
xticklabels(ax, ["I", "II", "III", "IV"]);
xlabel(ax, "sector $\ell$", "Interpreter", "latex");
ylabel(ax, "testing cases [\%]", "Interpreter", "latex");
title(ax, "(c) missed and false detections", "Interpreter", "latex");
legend(ax, ["MS missed", "std missed", "MS false", "std false"], ...
    "Location", "northwest", "Interpreter", "latex", "FontSize", 7);
formatAxes(ax);

ax = nexttile(layout);
ms_values = ms.delta_cp_error(ms.ref_active & ms.pred_active);
standard_values = standard.delta_cp_error( ...
    standard.ref_active & standard.pred_active);
edges = commonEdges([ms_values; standard_values], 20);
hold(ax, "on");
histogram(ax, ms_values, edges, "Normalization", "probability", ...
    "FaceColor", blue, "FaceAlpha", 0.55, "EdgeColor", "none");
histogram(ax, standard_values, edges, "Normalization", "probability", ...
    "FaceColor", orange, "FaceAlpha", 0.45, "EdgeColor", "none");
xline(ax, 0, "k:");
hold(ax, "off");
xlabel(ax, "$\Delta\widehat C_{p,\ell}-\Delta C_{p,\ell}$", ...
    "Interpreter", "latex");
ylabel(ax, "fraction", "Interpreter", "latex");
title(ax, "(d) pressure-jump error", "Interpreter", "latex");
formatAxes(ax);

exportPublicationFigure(fig, fullfile(output_directory, ...
    "shockFeature_comparison.png"), 7.5, 5.59);
close(fig);
end

function edges = commonEdges(values, n_bins)
values = values(isfinite(values));
limits = [min(values), max(values)];
if limits(1) == limits(2)
    limits = limits + [-1, 1] * max(abs(limits(1)), 1) * 0.05;
end
padding = 0.03 * diff(limits);
edges = linspace(limits(1) - padding, limits(2) + padding, n_bins + 1);
end

function plotMedian(ax, x, values, color)
values = values(isfinite(values));
if ~isempty(values)
    plot(ax, x, median(values), "_", "Color", color, ...
        "MarkerSize", 11, "LineWidth", 1.4);
end
end

function formatAxes(ax)
grid(ax, "on");
box(ax, "on");
set(ax, "TickLabelInterpreter", "latex", "Layer", "top");
end
