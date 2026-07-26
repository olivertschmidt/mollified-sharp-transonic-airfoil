function figure_file = generateReducedValidationFigure(model, results, output_directory)
%GENERATEREDUCEDVALIDATIONFIGURE One compact reference/prediction/error plot.

if nargin < 3 || strlength(string(output_directory)) == 0
    output_directory = fullfile(projectDirectory(), ...
        "output", "reduced_example");
end
if exist(output_directory, "dir") ~= 7
    mkdir(output_directory);
end

reference = indexedReferenceSample(model, "testing", 1);
reference_pressure = referencePressureField(model, reference);
[~, ~, predicted_pressure] = predictSharpenedPressureFields( ...
    model, reference.alpha, reference.mach);
error_field = predicted_pressure - reference_pressure;

fig = figure("Color", "w", "Name", "Reduced RAE2822 validation", ...
    "Position", [100, 100, 1200, 390]);
layout = tiledlayout(fig, 1, 3, "TileSpacing", "compact", ...
    "Padding", "compact");
fields = {reference_pressure, predicted_pressure, error_field};
titles = {"Reference pressure", "ROM prediction", "Prediction error"};
for i = 1:3
    ax = nexttile(layout);
    imagesc(ax, model.Xq(:, 1), model.Yq(1, :), fields{i}');
    set(ax, "YDir", "normal");
    axis(ax, "image");
    hold(ax, "on");
    plot(ax, model.x_airfoil, model.y_airfoil, "k-", "LineWidth", 1);
    title(ax, titles{i});
    xlabel(ax, "x/c");
    ylabel(ax, "y/c");
    colorbar(ax);
end
title(layout, sprintf( ...
    "Reduced RAE2822 sample %d: alpha %.3g deg, Mach %.3g, relative L2 %.3g", ...
    reference.sample_id, reference.alpha, reference.mach, ...
    results.mollified_sharp.testing(1).pressure_l2_relative));
figure_file = fullfile(output_directory, "reduced_validation.png");
exportgraphics(fig, figure_file, "Resolution", 180);
end
