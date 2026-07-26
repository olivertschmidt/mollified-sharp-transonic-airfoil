function configureShockGeometryAxes(ax, model)
    view(ax, 2);
    axis(ax, "equal");
    xlim(ax, [min(model.Xq(:)), max(model.Xq(:))]);
    ylim(ax, [min(model.Yq(:)), max(model.Yq(:))]);
    set(ax, "Layer", "top", "Color", "w");
    xlabel(ax, "$x$", "Interpreter", "latex");
    ylabel(ax, "$y$", "Interpreter", "latex");
    set(ax, "TickLabelInterpreter", "latex");
    grid(ax, "on");
    box(ax, "on");
end
