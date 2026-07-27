function plotPublicationField(ax, model, field, title_text, color_limits, cmap)
%PLOTPUBLICATIONFIELD Plot a Cartesian field with a consistent airfoil overlay.

if nargin < 5 || isempty(color_limits)
    values = field(isfinite(field) & ~model.inside_airfoil);
    color_limits = [min(values), max(values)];
end
if nargin < 6 || isempty(cmap)
    cmap = publicationJetWhiteMap(256);
end

surf(ax, model.Xq, model.Yq, zeros(size(field)), field, ...
    "EdgeColor", "none", "FaceColor", "flat");
view(ax, 2);
axis(ax, "equal", "tight");
xlim(ax, [min(model.Xq(:)), max(model.Xq(:))]);
ylim(ax, [min(model.Yq(:)), max(model.Yq(:))]);
clim(ax, color_limits);
colormap(ax, cmap);
hold(ax, "on");
patch(ax, model.x_airfoil, model.y_airfoil, [0.88, 0.88, 0.88], ...
    "EdgeColor", "k", "LineWidth", 0.5);
hold(ax, "off");
title(ax, title_text, "Interpreter", "latex");
xlabel(ax, "$x/c$", "Interpreter", "latex");
ylabel(ax, "$y/c$", "Interpreter", "latex");
set(ax, "TickLabelInterpreter", "latex", "Layer", "top");
box(ax, "on");
end
