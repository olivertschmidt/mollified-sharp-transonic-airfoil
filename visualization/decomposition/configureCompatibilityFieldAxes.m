function configureCompatibilityFieldAxes(ax)
    axis(ax, "equal");
    axis(ax, "tight");
    xlabel(ax, "$x$", "Interpreter", "latex");
    ylabel(ax, "$y$", "Interpreter", "latex");
    set(ax, "Layer", "top", "TickLabelInterpreter", "latex");
end
