function openErrorFigure(model, show_airfoil_surface_error_figure)
    if nargin < 2 || isempty(show_airfoil_surface_error_figure)
        show_airfoil_surface_error_figure = true;
    end
    show_airfoil_surface_error_figure = sanitizeLogicalScalar( ...
        show_airfoil_surface_error_figure, "show_airfoil_surface_error_figure");

    fprintf("Evaluating prediction errors for Error figure...\n");
    training_errors = evaluatePredictionErrorSet(model, "training", true);
    testing_errors = evaluatePredictionErrorSet(model, "testing", true);

    [best_pressure, worst_pressure] = bestWorstPredictionErrorResult( ...
        testing_errors, "pressure_l2_relative");
    [best_cp_mae, worst_cp_mae] = bestWorstPredictionErrorResult( ...
        testing_errors, "cp_mae");

    fig = figure( ...
        "Name", "Error figure - pressure and surface Cp prediction errors", ...
        "Color", "w", ...
        "Units", "pixels", ...
        "Position", [60, 50, 1760, 1040]);
    layout = tiledlayout(fig, 3, 4, ...
        "Padding", "compact", ...
        "TileSpacing", "compact");
    title(layout, "Prediction Error Diagnostics", "Interpreter", "latex");

    pressure_error_limits = errorScatterColorLimits([ ...
        predictionErrorVector(training_errors, "pressure_l2_relative"), ...
        predictionErrorVector(testing_errors, "pressure_l2_relative")]);
    cp_mae_limits = errorScatterColorLimits([ ...
        predictionErrorVector(training_errors, "cp_mae"), ...
        predictionErrorVector(testing_errors, "cp_mae")]);

    ax_train = nexttile(layout);
    drawPressureErrorScatter(ax_train, model, training_errors, ...
        "Training pressure error", pressure_error_limits);
    ax_test = nexttile(layout);
    drawPressureErrorScatter(ax_test, model, testing_errors, ...
        "Testing pressure error", pressure_error_limits);
    plotSelectedErrorMarkers(ax_test, best_pressure, worst_pressure, best_cp_mae, worst_cp_mae);
    ax_cp_train = nexttile(layout);
    drawCpMaeErrorScatter(ax_cp_train, model, training_errors, ...
        "Training surface $C_p$ MAE", cp_mae_limits);
    ax_cp_test = nexttile(layout);
    drawCpMaeErrorScatter(ax_cp_test, model, testing_errors, ...
        "Testing surface $C_p$ MAE", cp_mae_limits);
    plotSelectedErrorMarkers(ax_cp_test, best_pressure, worst_pressure, best_cp_mae, worst_cp_mae);

    pressure_axes = gobjects(1, 4);
    if isValidPredictionErrorResult(best_pressure) && isValidPredictionErrorResult(worst_pressure)
        best_pressure_case = predictionCaseFields(model, best_pressure);
        worst_pressure_case = predictionCaseFields(model, worst_pressure);

        pressure_axes(1) = nexttile(layout);
        drawPressureFieldTile(pressure_axes(1), model, best_pressure_case.reference_p, ...
            "Best testing pressure: true", pressureCaseLabel(best_pressure), best_pressure.alpha);
        pressure_axes(2) = nexttile(layout);
        drawPressureFieldTile(pressure_axes(2), model, best_pressure_case.predicted_p, ...
            "Best testing pressure: model", pressureErrorLabel(best_pressure), best_pressure.alpha);
        pressure_axes(3) = nexttile(layout);
        drawPressureFieldTile(pressure_axes(3), model, worst_pressure_case.reference_p, ...
            "Worst testing pressure: true", pressureCaseLabel(worst_pressure), worst_pressure.alpha);
        pressure_axes(4) = nexttile(layout);
        drawPressureFieldTile(pressure_axes(4), model, worst_pressure_case.predicted_p, ...
            "Worst testing pressure: model", pressureErrorLabel(worst_pressure), worst_pressure.alpha);

        pressure_limits = sharedPressureColorLimitsOutsideAirfoil(model, { ...
            best_pressure_case.reference_p, best_pressure_case.predicted_p, ...
            worst_pressure_case.reference_p, worst_pressure_case.predicted_p});
        setFiniteAxesCLim(pressure_axes, pressure_limits);
    else
        for k = 1:4
            pressure_axes(k) = nexttile(layout);
            drawNoDataTile(pressure_axes(k), "Testing pressure field", ...
                "No finite testing pressure-error cases are available.");
        end
    end

    ax_best_cp = nexttile(layout);
    drawCpMaePressureProfileTile(ax_best_cp, model, best_cp_mae, ...
        "Best testing surface $C_p$ MAE");
    ax_worst_cp = nexttile(layout);
    drawCpMaePressureProfileTile(ax_worst_cp, model, worst_cp_mae, ...
        "Worst testing surface $C_p$ MAE");
    ax_pressure_hist = nexttile(layout);
    drawPredictionErrorHistogram(ax_pressure_hist, training_errors, testing_errors);
    ax_cp_hist = nexttile(layout);
    drawCpMaeHistogram(ax_cp_hist, training_errors, testing_errors);

    if show_airfoil_surface_error_figure
        openErrorSurfaceFigure(model, training_errors, testing_errors, ...
            pressure_error_limits, cp_mae_limits);
    else
        fprintf("Skipping airfoil surface error figure because show_airfoil_surface_error_figure is false.\n");
    end
end
