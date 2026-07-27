function generate_figure06_parameter_space(~, artifacts, output_directory)
%GENERATE_FIGURE06_PARAMETER_SPACE Training/testing samples and shock counts.

counts = sum(logical(artifacts.training.shock_presence), 2);
fig = figure("Visible", "off");
ax = axes(fig);
hold(ax, "on");

maximum_count = max([counts(:); 4]);
colors = lines(maximum_count + 1);
for count = 0:maximum_count
    mask = counts == count;
    scatter(ax, artifacts.training.mach(mask), artifacts.training.alpha(mask), ...
        18, colors(count + 1, :), "filled", ...
        "DisplayName", sprintf("%d shock sectors", count));
end
scatter(ax, artifacts.testing.mach, artifacts.testing.alpha, 22, ...
    "o", "MarkerEdgeColor", [0.25, 0.25, 0.25], ...
    "MarkerFaceColor", "none", "DisplayName", "testing");

selected_ids = [37, 159, 396, 474, 853];
markers = {'s', 'd', 'v', '^', 'o'};
for k = 1:numel(selected_ids)
    index = find(double(artifacts.testing.sample_id(:)) == selected_ids(k), 1);
    if isempty(index)
        continue;
    end
    plot(ax, artifacts.testing.mach(index), artifacts.testing.alpha(index), ...
        markers{k}, "Color", [0.85, 0, 0.75], ...
        "MarkerFaceColor", [0.85, 0, 0.75], "MarkerSize", 7, ...
        "HandleVisibility", "off");
end
hold(ax, "off");
xlabel(ax, "$M_\infty$", "Interpreter", "latex");
ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
legend(ax, "Location", "eastoutside", "Interpreter", "latex", "FontSize", 8);
grid(ax, "on");
box(ax, "on");
set(ax, "TickLabelInterpreter", "latex");
exportPublicationFigure(fig, fullfile(output_directory, ...
    "parameter_space.png"), 7.5, 1.94);
close(fig);
end
