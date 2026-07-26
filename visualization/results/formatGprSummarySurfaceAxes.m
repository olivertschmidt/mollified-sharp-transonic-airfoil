function formatGprSummarySurfaceAxes(ax, model, title_text, colorbar_label)
    xlabel(ax, "$M$", "Interpreter", "latex");
    ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
    title(ax, title_text, "Interpreter", "latex");
    xlim(ax, model.mach_range);
    ylim(ax, model.alpha_range);
    colormap(ax, turbo(256));
    cb = colorbar(ax);
    cb.TickLabelInterpreter = "latex";
    cb.Label.Interpreter = "latex";
    cb.Label.String = colorbar_label;
    set(ax, "TickLabelInterpreter", "latex", "Layer", "top");
    grid(ax, "on");
    box(ax, "on");
end
