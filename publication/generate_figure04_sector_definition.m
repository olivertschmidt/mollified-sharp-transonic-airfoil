function generate_figure04_sector_definition(model, artifacts, output_directory)
%GENERATE_FIGURE04_SECTOR_DEFINITION Fixed four-sector spatial partition.

fig = figure("Visible", "off");
ax = axes(fig);
hold(ax, "on");
for index = 1:numel(artifacts.sector_definitions)
    definition = artifacts.sector_definitions(index);
    field = double(definition.mask);
    surface(ax, model.Xq, model.Yq, zeros(size(field)), field, ...
        "EdgeColor", "none", "FaceColor", definition.color, ...
        "FaceAlpha", 0.23);
end
patch(ax, model.x_airfoil, model.y_airfoil, [0.85, 0.85, 0.85], ...
    "EdgeColor", "k", "LineWidth", 0.8);
xline(ax, 0, "k:", "LineWidth", 0.8);
xline(ax, 1, "k--", "LineWidth", 0.8);
yline(ax, 0, "k-", "LineWidth", 0.6);
text(ax, 0.48, 0.45, "$\mathcal{S}_{\mathrm{I}}$", ...
    "Interpreter", "latex", "HorizontalAlignment", "center");
text(ax, 0.48, -0.45, "$\mathcal{S}_{\mathrm{II}}$", ...
    "Interpreter", "latex", "HorizontalAlignment", "center");
text(ax, 1.25, 0.45, "$\mathcal{S}_{\mathrm{III}}$", ...
    "Interpreter", "latex", "HorizontalAlignment", "center");
text(ax, 1.25, -0.45, "$\mathcal{S}_{\mathrm{IV}}$", ...
    "Interpreter", "latex", "HorizontalAlignment", "center");
hold(ax, "off");
axis(ax, "equal");
xlim(ax, [-0.5, 1.5]);
ylim(ax, [-1, 1]);
xlabel(ax, "$x/c$", "Interpreter", "latex");
ylabel(ax, "$y/c$", "Interpreter", "latex");
set(ax, "TickLabelInterpreter", "latex");
box(ax, "on");
exportPublicationFigure(fig, fullfile(output_directory, "sectors_def.png"), ...
    7.5, 1.70);
close(fig);
end
