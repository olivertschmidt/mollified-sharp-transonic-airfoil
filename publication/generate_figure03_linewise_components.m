function generate_figure03_linewise_components(model, artifacts, output_directory)
%GENERATE_FIGURE03_LINEWISE_COMPONENTS One-dimensional construction details.

grid = artifacts.grid;
target_y = 0.15;
[~, j] = min(abs(grid.y - target_y));
index = closestTrainingIndexWithLineSupport( ...
    artifacts, model.eta_support_tol, j, 2.0, 0.86);
p = reshape(double(artifacts.training.pressure(index, :)), size(grid.X));
p_tilde = reshape(double( ...
    artifacts.training.mollified_pressure(index, :)), size(grid.X));
eta = reshape(double(artifacts.training.eta(index, :)), size(grid.X));
trace = reshape(double( ...
    artifacts.training.indicator_trace(index, :)), size(grid.X));

supported_rows = any(eta > model.eta_support_tol, 1);
if ~supported_rows(j)
    supported_indices = find(supported_rows);
    if isempty(supported_indices)
        error("Selected Figure 3 sample has no mollification support.");
    end
    [~, nearest] = min(abs(grid.y(supported_indices) - target_y));
    j = supported_indices(nearest);
end

x = grid.x(:);
p_line = p(:, j);
p_tilde_line = p_tilde(:, j);
p_star_line = p_line - p_tilde_line;
eta_line = eta(:, j);
dpdx = gradient(p_line, x);

n_sectors = size(artifacts.training.eta_components, 3);
eta_components = reshape(double( ...
    artifacts.training.eta_components(index, :, :)), ...
    [size(grid.X), n_sectors]);
shock_gradient = zeros(size(x));
for sector_index = 1:n_sectors
    component = eta_components(:, j, sector_index);
    mass = trapz(x, component);
    if mass <= eps
        continue;
    end
    density = component / mass;
    pressure_change = trapz(x, component .* dpdx);
    shock_gradient = shock_gradient + pressure_change * density;
end
shock_cdf = cumtrapz(x, shock_gradient);
background = p_tilde_line - shock_cdf;

active = trace(:, j) > 0;
if any(active)
    x_star = sum(x(active) .* trace(active, j)) / sum(trace(active, j));
else
    [~, location] = max(abs(dpdx));
    x_star = x(location);
end
support = eta_line > model.eta_support_tol;
x_minus = min(x(support));
x_plus = max(x(support));
x_relative = x - x_star;

fig = figure("Visible", "off");
layout = tiledlayout(fig, 1, 2, "TileSpacing", "compact", "Padding", "compact");
ax = nexttile(layout);
hold(ax, "on");
plot(ax, x_relative, p_line, "k-", "LineWidth", 1.2, "DisplayName", "$p$");
plot(ax, x_relative, background, "-", "Color", [0.2, 0.55, 0.2], ...
    "LineWidth", 1.1, "DisplayName", "$q$");
plot(ax, x_relative, shock_cdf, "-", "Color", [0.75, 0.25, 0.75], ...
    "LineWidth", 1.1, "DisplayName", "$\sum_\ell\Delta p_\ell F_\ell$");
plot(ax, x_relative, p_tilde_line, "b-", "LineWidth", 1.2, ...
    "DisplayName", "$\widetilde p$");
plot(ax, x_relative, p_star_line, "r-", "LineWidth", 1.1, ...
    "DisplayName", "$p^\star$");
addLocationLines(ax, x_star, x_minus, x_plus);
hold(ax, "off");
title(ax, "(a) pressure contributions", "Interpreter", "latex");
xlabel(ax, "$x-x^\star$", "Interpreter", "latex");
legend(ax, "Location", "best", "Interpreter", "latex", "FontSize", 7);
formatAxes(ax);

ax = nexttile(layout);
hold(ax, "on");
plot(ax, x_relative, dpdx, "k-", "LineWidth", 1.2, ...
    "DisplayName", "$\partial p/\partial x$");
plot(ax, x_relative, gradient(background, x), "-", ...
    "Color", [0.2, 0.55, 0.2], "LineWidth", 1.1, ...
    "DisplayName", "$\partial q/\partial x$");
plot(ax, x_relative, shock_gradient, "-", "Color", [0.75, 0.25, 0.75], ...
    "LineWidth", 1.1, "DisplayName", "$\sum_\ell\Delta p_\ell f_\ell$");
plot(ax, x_relative, gradient(p_tilde_line, x), "b-", "LineWidth", 1.2, ...
    "DisplayName", "$\partial\widetilde p/\partial x$");
plot(ax, x_relative, gradient(p_star_line, x), "r-", "LineWidth", 1.1, ...
    "DisplayName", "$\partial p^\star/\partial x$");
addLocationLines(ax, x_star, x_minus, x_plus);
hold(ax, "off");
title(ax, "(b) gradient contributions", "Interpreter", "latex");
xlabel(ax, "$x-x^\star$", "Interpreter", "latex");
legend(ax, "Location", "best", "Interpreter", "latex", "FontSize", 7);
formatAxes(ax);

exportPublicationFigure(fig, fullfile(output_directory, ...
    "d_dpdx_profiles_examples.png"), 7.5, 1.875);
close(fig);
end

function index = closestTrainingIndexWithLineSupport( ...
    artifacts, support_tolerance, j, alpha, mach)
grid_size = size(artifacts.grid.X);
line_indices = sub2ind(grid_size, (1:grid_size(1))', ...
    repmat(j, grid_size(1), 1));
has_support = any( ...
    double(artifacts.training.eta(:, line_indices)) > support_tolerance, 2);

if ~any(has_support)
    index = closestTrainingIndex(artifacts, alpha, mach);
    return;
end

da = (double(artifacts.training.alpha(:)) - alpha) / 9;
dm = (double(artifacts.training.mach(:)) - mach) / 0.9;
distance_squared = da.^2 + dm.^2;
distance_squared(~has_support) = Inf;
[~, index] = min(distance_squared);
end

function addLocationLines(ax, x_star, x_minus, x_plus)
xline(ax, 0, "k--", "HandleVisibility", "off");
xline(ax, x_minus - x_star, "k:", "HandleVisibility", "off");
xline(ax, x_plus - x_star, "k:", "HandleVisibility", "off");
end

function formatAxes(ax)
grid(ax, "on");
box(ax, "on");
set(ax, "TickLabelInterpreter", "latex");
end
