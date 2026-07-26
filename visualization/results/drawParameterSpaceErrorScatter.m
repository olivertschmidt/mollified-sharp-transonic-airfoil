function drawParameterSpaceErrorScatter(ax, model, results, field_name, title_text, colorbar_label, no_data_message, color_limits)
    cla(ax);
    if isempty(results)
        drawNoDataTile(ax, title_text, "No samples available.");
        return;
    end

    mach_values = [results.mach];
    alpha_values = [results.alpha];
    error_values = predictionErrorVector(results, field_name);
    valid = isfinite(mach_values) & isfinite(alpha_values) & isfinite(error_values);
    if ~any(valid)
        drawNoDataTile(ax, title_text, no_data_message);
        return;
    end

    scatter(ax, mach_values(valid), alpha_values(valid), 28, error_values(valid), ...
        "filled", "MarkerEdgeColor", "none", ...
        "HandleVisibility", "off");
    colormap(ax, turbo(256));
    clim(ax, color_limits);
    cb = colorbar(ax);
    cb.TickLabelInterpreter = "latex";
    cb.Label.Interpreter = "latex";
    cb.Label.String = colorbar_label;
    xlabel(ax, "$M$", "Interpreter", "latex");
    ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
    title(ax, title_text, "Interpreter", "latex");
    xlim(ax, finiteRange([model.training_mach(:); model.testing_mach(:)], model.mach_range));
    ylim(ax, finiteRange([model.training_alpha(:); model.testing_alpha(:)], model.alpha_range));
    set(ax, "TickLabelInterpreter", "latex", "Layer", "top");
    grid(ax, "on");
    box(ax, "on");
end
