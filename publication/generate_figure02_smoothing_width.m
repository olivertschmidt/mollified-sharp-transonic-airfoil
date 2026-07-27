function generate_figure02_smoothing_width(model, artifacts, output_directory)
%GENERATE_FIGURE02_SMOOTHING_WIDTH Compare two Wendland smoothing widths.

target_alpha = 6.222075446;
mach_values = [0.762434, 0.791868, 0.817978, 0.840511, 0.859250];
indices = arrayfun(@(mach) closestTrainingIndex( ...
    artifacts, target_alpha, mach), mach_values);

raw_profiles = cell(size(indices));
wide_profiles = cell(size(indices));
narrow_profiles = cell(size(indices));
x_profiles = cell(size(indices));
for k = 1:numel(indices)
    index = indices(k);
    p = reshape(double(artifacts.training.pressure(index, :)), size(model.Xq));
    p_wide = reshape(double( ...
        artifacts.training.mollified_pressure(index, :)), size(model.Xq));
    p_narrow = remollifyTrainingSample(model, artifacts, index, 0.0375);
    reference = struct("mach", artifacts.training.mach(index));
    [x_wall, ~, cp_raw, cp_wide, ~] = ...
        airfoilPressureCoefficientProfiles( ...
            model, p, p_wide, p_wide, reference.mach, reference.mach);
    [~, ~, ~, cp_narrow, ~] = airfoilPressureCoefficientProfiles( ...
        model, p, p_narrow, p_narrow, reference.mach, reference.mach);
    x_profiles{k} = x_wall;
    raw_profiles{k} = cp_raw;
    wide_profiles{k} = cp_wide;
    narrow_profiles{k} = cp_narrow;
end

fig = figure("Visible", "off");
layout = tiledlayout(fig, 1, 3, "TileSpacing", "compact", "Padding", "compact");
plotProfileFamily(nexttile(layout), x_profiles, raw_profiles, [0, 0.1, 0.95], ...
    sprintf("(a) $\\alpha=6.222^\\circ$, $%.4f\\leq M_\\infty\\leq%.4f$", ...
    mach_values(1), mach_values(end)));
plotProfileFamilyWithKernel(nexttile(layout), x_profiles, wide_profiles, ...
    0.075, "(b) Wendland $C^4$, $\sigma=0.075$");
plotProfileFamilyWithKernel(nexttile(layout), x_profiles, narrow_profiles, ...
    0.0375, "(c) Wendland $C^4$, $\sigma=0.0375$");
exportPublicationFigure(fig, fullfile(output_directory, ...
    "cp_spacing_training.png"), 7.5, 1.88);
close(fig);
end

function plotProfileFamily(ax, x_profiles, profiles, color, title_text)
hold(ax, "on");
for k = 1:numel(profiles)
    plot(ax, x_profiles{k}, profiles{k}, "Color", color, "LineWidth", 1.0);
end
hold(ax, "off");
formatProfileAxes(ax, title_text);
end

function plotProfileFamilyWithKernel(ax, x_profiles, profiles, sigma, title_text)
yyaxis(ax, "left");
hold(ax, "on");
for k = 1:numel(profiles)
    plot(ax, x_profiles{k}, profiles{k}, "Color", [0.45, 0.45, 0.45], ...
        "LineWidth", 1.0);
end
hold(ax, "off");
formatProfileAxes(ax, title_text);

yyaxis(ax, "right");
x = linspace(0, 1, 1000);
radius = sigma * sqrt(132 / 7);
rho = abs(x - 0.5) / radius;
kernel = zeros(size(x));
inside = rho < 1;
kernel(inside) = (1 - rho(inside)).^6 .* ...
    (35 * rho(inside).^2 + 18 * rho(inside) + 3);
kernel = kernel / trapz(x, kernel);
plot(ax, x, kernel, "r-", "LineWidth", 1.2);
ylabel(ax, "$f_\sigma$", "Interpreter", "latex", "Color", "r");
ax.YAxis(2).Color = "r";
end

function formatProfileAxes(ax, title_text)
xlim(ax, [0, 1]);
ylim(ax, [-2, 1.35]);
set(ax, "YDir", "reverse", "TickLabelInterpreter", "latex");
xlabel(ax, "$x/c$", "Interpreter", "latex");
ylabel(ax, "$C_p$", "Interpreter", "latex");
title(ax, title_text, "Interpreter", "latex");
grid(ax, "on");
box(ax, "on");
end
