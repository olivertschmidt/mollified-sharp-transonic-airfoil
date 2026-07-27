function generate_figure01_decomposition(model, artifacts, output_directory)
%GENERATE_FIGURE01_DECOMPOSITION Field-level decomposition overview.

index = closestTrainingIndex(artifacts, 2.7779, 0.79187);
grid_size = size(model.Xq);
p = reshape(double(artifacts.training.pressure(index, :)), grid_size);
p_tilde = reshape(double( ...
    artifacts.training.mollified_pressure(index, :)), grid_size);
p_star = p - p_tilde;
s = reshape(double(artifacts.training.indicator_raw(index, :)), grid_size);
trace = reshape(double( ...
    artifacts.training.indicator_trace(index, :)), grid_size);
eta = reshape(double(artifacts.training.eta(index, :)), grid_size);
n_sectors = size(artifacts.training.eta_components, 3);
eta_components = reshape(double( ...
    artifacts.training.eta_components(index, :, :)), ...
    [grid_size, n_sectors]);
shock_pdf = etaLComponentsToDetectedShockPdf( ...
    eta_components, artifacts.grid.x, model);

p_values = p(~model.inside_airfoil & isfinite(p));
p_limits = [min(p_values), max(p_values)];
pstar_limit = max(abs(p_star(~model.inside_airfoil)), [], "all");

fig = figure("Visible", "off");
layout = tiledlayout(fig, 1, 3, "TileSpacing", "compact", "Padding", "compact");
plotPublicationField(nexttile(layout), model, p, "(a) $p$", ...
    p_limits, publicationJetWhiteMap(256));
plotPublicationField(nexttile(layout), model, p_tilde, "(b) $\widetilde{p}$", ...
    p_limits, publicationJetWhiteMap(256));
plotPublicationField(nexttile(layout), model, p_star, "(c) $p^\star$", ...
    [-pstar_limit, pstar_limit], publicationDivergingMap(256));
exportPublicationFigure(fig, fullfile(output_directory, ...
    "p_ptilde_pstar_examples_singleShock.png"), 7.5, 2.46);
close(fig);

fig = figure("Visible", "off");
layout = tiledlayout(fig, 1, 3, "TileSpacing", "compact", "Padding", "compact");
plotPublicationField(nexttile(layout), model, s, "(d) $s$", [0, 1], ...
    flipud(gray(256)));
ax = nexttile(layout);
plotPublicationField(ax, model, eta, "(e) $\eta$ and $\delta^\star$", ...
    [0, 1], whiteToMagentaColormap(256));
hold(ax, "on");
contour(ax, model.Xq, model.Yq, trace, [0.5, 0.5], ...
    "Color", [0, 0.35, 0.95], "LineWidth", 1.1);
hold(ax, "off");
plotPublicationField(nexttile(layout), model, shock_pdf, ...
    "(f) $f_\sigma\ast\delta^\star$", [], whiteToMagentaColormap(256));
exportPublicationFigure(fig, fullfile(output_directory, ...
    "s_eta_sumfl_examples_singleShock.png"), 7.5, 2.46);
close(fig);
end
