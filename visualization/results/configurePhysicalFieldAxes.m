function configurePhysicalFieldAxes(ax, model, cmap)
    view(ax, 2);
    axis(ax, "equal");
    xlim(ax, [min(model.Xq(:)), max(model.Xq(:))]);
    ylim(ax, [min(model.Yq(:)), max(model.Yq(:))]);
    set(ax, "Layer", "top");
    xlabel(ax, "$x$", "Interpreter", "latex");
    ylabel(ax, "$y$", "Interpreter", "latex");
    set(ax, "TickLabelInterpreter", "latex");
    colormap(ax, cmap);
    cb = colorbar(ax);
    cb.TickLabelInterpreter = "latex";
    setappdata(ax, "physical_field_axes_configured", true);
end
