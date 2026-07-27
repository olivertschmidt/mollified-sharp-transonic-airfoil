function generate_figure05_alignment_examples(model, artifacts, output_directory)
%GENERATE_FIGURE05_ALIGNMENT_EXAMPLES Representative shock-aligned frames.

targets = [ ...
    4.941077, 0.617539; ...
    1.999934, 0.859250; ...
    6.222075, 0.874016; ...
    8.657458, 0.874016];
indices = zeros(size(targets, 1), 1);
for k = 1:numel(indices)
    indices(k) = closestTrainingIndex( ...
        artifacts, targets(k, 1), targets(k, 2));
end

fig = figure("Visible", "off");
layout = tiledlayout(fig, 3, 4, "TileSpacing", "compact", "Padding", "compact");
for column = 1:4
    index = indices(column);
    sample_id = artifacts.training.sample_id(index);
    p = reshape(double(artifacts.training.pressure(index, :)), size(model.Xq));
    s = reshape(double(artifacts.training.indicator_raw(index, :)), size(model.Xq));

    ax = nexttile(layout, column);
    plotPublicationField(ax, model, p, sprintf( ...
        "(%s) $\\alpha=%.2f^\\circ$, $M_\\infty=%.3f$", ...
        char('a' + column - 1), artifacts.training.alpha(index), ...
        artifacts.training.mach(index)), [], publicationJetWhiteMap(256));

    ax = nexttile(layout, 4 + column);
    plotPublicationField(ax, model, s, "$s_\ell$, traces, and local frames", ...
        [0, 1], flipud(gray(256)));
    hold(ax, "on");
    drawSampleFrames(ax, model, artifacts, sample_id);
    hold(ax, "off");

    ax = nexttile(layout, 8 + column);
    drawEtaComponents(ax, model, artifacts, index);
    title(ax, "$\eta_\ell$", "Interpreter", "latex");
end

exportPublicationFigure(fig, fullfile(output_directory, ...
    "sectors_eta_ells.png"), 7.5, 5.40);
close(fig);
end

function drawSampleFrames(ax, ~, artifacts, sample_id)
for sector_index = 1:numel(artifacts.aligned_sectors)
    aligned = artifacts.aligned_sectors{sector_index};
    location = find(double(aligned.sample_id(:)) == sample_id, 1);
    if isempty(location)
        continue;
    end
    info = aligned.metadata(location);
    color = artifacts.sector_definitions(sector_index).color;
    center = info.centroid;
    tangent = info.major_axis;
    normal = info.minor_axis;
    [normal_half_width, tangent_half_width] = ...
        anisotropicAlignmentBoxScales( ...
            info, aligned.shock_domain_half_width_major_sigma, ...
            aligned.alignment_anisotropic_box_L, ...
            aligned.alignment_anisotropic_box_scale_mode);

    plot(ax, center(1), center(2), "o", "Color", color, ...
        "MarkerFaceColor", "w", "MarkerSize", 3.5, "LineWidth", 0.8);
    plotAxis(ax, center, tangent, tangent_half_width, color, "-");
    plotAxis(ax, center, normal, normal_half_width, color, "--");

    corners = [ ...
        -normal_half_width, -tangent_half_width; ...
         normal_half_width, -tangent_half_width; ...
         normal_half_width,  tangent_half_width; ...
        -normal_half_width,  tangent_half_width; ...
        -normal_half_width, -tangent_half_width];
    x_box = center(1) + corners(:, 1) * normal(1) + corners(:, 2) * tangent(1);
    y_box = center(2) + corners(:, 1) * normal(2) + corners(:, 2) * tangent(2);
    plot(ax, x_box, y_box, "-", "Color", color, "LineWidth", 0.6);
end
end

function plotAxis(ax, center, direction, half_width, color, style)
points = center + [-1; 1] * half_width .* direction;
plot(ax, points(:, 1), points(:, 2), style, "Color", color, ...
    "LineWidth", 0.8);
end

function drawEtaComponents(ax, model, artifacts, sample_index)
grid_size = size(model.Xq);
n_sectors = size(artifacts.training.eta_components, 3);
rgb = ones([grid_size, 3]);
for sector_index = 1:n_sectors
    eta = reshape(double(artifacts.training.eta_components( ...
        sample_index, :, sector_index)), grid_size);
    eta = min(max(eta, 0), 1);
    color = reshape(artifacts.sector_definitions(sector_index).color, 1, 1, 3);
    rgb = rgb .* (1 - 0.75 * eta) + color .* (0.75 * eta);
end
image(ax, artifacts.grid.x, artifacts.grid.y, permute(rgb, [2, 1, 3]));
set(ax, "YDir", "normal");
axis(ax, "equal", "tight");
xlim(ax, [-0.5, 1.5]);
ylim(ax, [-1, 1]);
hold(ax, "on");
patch(ax, model.x_airfoil, model.y_airfoil, [0.88, 0.88, 0.88], ...
    "EdgeColor", "k", "LineWidth", 0.5);
hold(ax, "off");
xlabel(ax, "$x/c$", "Interpreter", "latex");
ylabel(ax, "$y/c$", "Interpreter", "latex");
set(ax, "TickLabelInterpreter", "latex");
box(ax, "on");
end
