function drawShockIndicatorIntegralScatterTile(ax, model)
    cla(ax);
    train_integral = shockIndicatorIntegralsForSummary(model);
    train_alpha = model.training_alpha(:);
    train_mach = model.training_mach(:);

    valid_train = isfinite(train_mach) & isfinite(train_alpha) & isfinite(train_integral);
    if ~any(valid_train)
        drawNoDataTile(ax, "$\int s\,dA$", "No finite shock-indicator integrals available.");
        return;
    end

    color_limits = errorScatterColorLimits(train_integral(valid_train));
    scatter(ax, train_mach(valid_train), train_alpha(valid_train), 24, ...
        train_integral(valid_train), "o", "filled", ...
        "MarkerEdgeColor", "k", "LineWidth", 0.25);

    colormap(ax, turbo(256));
    clim(ax, color_limits);
    cb = colorbar(ax);
    cb.TickLabelInterpreter = "latex";
    cb.Label.Interpreter = "latex";
    cb.Label.String = "$\int s\,dA$";
    xlabel(ax, "$M$", "Interpreter", "latex");
    ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
    xlim(ax, finiteRange(train_mach, model.mach_range));
    ylim(ax, finiteRange(train_alpha, model.alpha_range));
    set(ax, "TickLabelInterpreter", "latex", "Layer", "top");
    grid(ax, "on");
    box(ax, "on");
end
