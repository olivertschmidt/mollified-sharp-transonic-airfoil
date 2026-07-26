function drawCpMaeHistogram(ax, training_errors, testing_errors)
    cla(ax);
    training_values = predictionErrorVector(training_errors, "cp_mae");
    testing_values = predictionErrorVector(testing_errors, "cp_mae");
    training_values = training_values(isfinite(training_values));
    testing_values = testing_values(isfinite(testing_values));
    all_values = [training_values(:); testing_values(:)];
    if isempty(all_values)
        drawNoDataTile(ax, "Surface $C_p$ MAE distribution", ...
            "No finite surface C_p MAE values available.");
        return;
    end

    edges = histogramEdgesFromValues(all_values, 18);
    hold(ax, "on");
    if ~isempty(training_values)
        histogram(ax, training_values, edges, ...
            "Normalization", "probability", ...
            "FaceColor", [0.00, 0.45, 0.74], ...
            "FaceAlpha", 0.55, ...
            "EdgeColor", "none", ...
            "DisplayName", "training");
    end
    if ~isempty(testing_values)
        histogram(ax, testing_values, edges, ...
            "Normalization", "probability", ...
            "FaceColor", [0.85, 0.33, 0.10], ...
            "FaceAlpha", 0.55, ...
            "EdgeColor", "none", ...
            "DisplayName", "testing");
    end
    hold(ax, "off");
    grid(ax, "on");
    box(ax, "on");
    xlabel(ax, "$|C_p-C_{p,r}|_{\mathrm{MAE}}$", "Interpreter", "latex");
    ylabel(ax, "fraction", "Interpreter", "latex");
    title(ax, "Surface $C_p$ MAE distribution", "Interpreter", "latex");
    legend(ax, "Location", "best", "Interpreter", "latex", "FontSize", 7);
    set(ax, "TickLabelInterpreter", "latex");
end
