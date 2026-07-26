function drawPredictionErrorHistogram(ax, training_errors, testing_errors)
    cla(ax);
    training_values = predictionErrorVector(training_errors, "pressure_l2_relative");
    testing_values = predictionErrorVector(testing_errors, "pressure_l2_relative");
    training_values = training_values(isfinite(training_values));
    testing_values = testing_values(isfinite(testing_values));
    all_values = [training_values(:); testing_values(:)];
    if isempty(all_values)
        drawNoDataTile(ax, "Pressure-error distribution", ...
            "No finite pressure errors available.");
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
    xlabel(ax, "$\|p_r-p\|_2/\|p\|_2$", "Interpreter", "latex");
    ylabel(ax, "fraction", "Interpreter", "latex");
    title(ax, "Pressure-error distribution", "Interpreter", "latex");
    legend(ax, "Location", "best", "Interpreter", "latex", "FontSize", 7);
    set(ax, "TickLabelInterpreter", "latex");
end
