function launchMollifiedPressureGui(model)
    fig = figure( ...
        "Name", "Model Explorer - training and testing snapshots", ...
        "Color", "w", ...
        "Units", "pixels", ...
        "Position", [80, 60, 1480, 980]);
    control_layout = explorerControlLayout();

    field_w = 0.27;
    field_h = 0.24;
    left_x = 0.045;
    middle_x = 0.365;
    right_x = 0.685;
    top_y = 0.69;
    middle_y = 0.40;
    bottom_y = 0.13;

    ax = axes("Parent", fig, "Units", "normalized", "Position", [left_x, top_y, field_w, field_h]);
    p_star_ax = axes("Parent", fig, "Units", "normalized", "Position", [middle_x, top_y, field_w, field_h]);
    p_error_ax = axes("Parent", fig, "Units", "normalized", "Position", [right_x, top_y, field_w, field_h]);
    p_sharpened_ax = axes("Parent", fig, "Units", "normalized", "Position", [left_x, middle_y, field_w, field_h]);
    p_tilde_ax = axes("Parent", fig, "Units", "normalized", "Position", [middle_x, middle_y, field_w, field_h]);
    nearest_p_ax = axes("Parent", fig, "Units", "normalized", "Position", [right_x, middle_y, field_w, field_h]);
    s_isoline_ax = axes("Parent", fig, "Units", "normalized", "Position", [left_x, bottom_y, field_w, field_h]);
    wall_pressure_ax = axes("Parent", fig, "Units", "normalized", "Position", [middle_x, bottom_y, field_w, 0.20]);
    explorer_alpha_initial = min(max(5.4, model.alpha_range(1)), model.alpha_range(2));
    explorer_mach_initial = min(max(0.83, model.mach_range(1)), model.mach_range(2));
    [~, transforms0] = mappedCombinedSectorSupportWeights( ...
        model, explorer_alpha_initial, explorer_mach_initial);
    reference0 = nearestReferenceSample(model, explorer_alpha_initial, explorer_mach_initial, "testing");
    reference_p0 = referencePressureField(model, reference0);
    [p_tilde0, p_star0, p_sharpened0] = predictSharpenedPressureFields( ...
        model, explorer_alpha_initial, explorer_mach_initial, transforms0);
    p_error0 = p_sharpened0 - reference_p0;
    reference_s0 = referenceShockIndicatorField(model, reference0, reference_p0);
    predicted_s0 = predictedShockIndicatorField(model, [], p_sharpened0);
    drawRegressedShockGeometryPanel( ...
        ax, model, transforms0, explorer_alpha_initial, explorer_mach_initial);

    plotPredictionSurface(p_star_ax, model, p_star0);
    configurePhysicalFieldAxes(p_star_ax, model, redWhiteBlueColormap());
    hold(p_star_ax, "on");
    plotAirfoilOverlay(p_star_ax, model, "w");
    plotAngleOfAttackArrow(p_star_ax, explorer_alpha_initial);
    plotPStarGeometricObjects(p_star_ax, model, transforms0);
    hold(p_star_ax, "off");
    title(p_star_ax, "$p^\star(x,y)$ POD-GPR correction", "Interpreter", "latex");
    p_star_info_text = addAxisInfoText(p_star_ax, ...
        pStarPodRankEnergySummary(model.sector_models));

    plotPredictionSurface(p_error_ax, model, p_error0);
    configurePhysicalFieldAxes(p_error_ax, model, redWhiteBlueColormap());
    hold(p_error_ax, "on");
    plotAirfoilOverlay(p_error_ax, model, "w");
    plotAngleOfAttackArrow(p_error_ax, explorer_alpha_initial);
    hold(p_error_ax, "off");
    title(p_error_ax, "$p_r-p$", "Interpreter", "latex");
    p_error_info_text = addAxisInfoText(p_error_ax, ...
        predictionErrorLabel(model, p_error0, reference0));

    plotPredictionSurface(p_sharpened_ax, model, p_sharpened0);
    configurePhysicalFieldAxes(p_sharpened_ax, model, redWhiteBlueColormap());
    hold(p_sharpened_ax, "on");
    plotAirfoilOverlay(p_sharpened_ax, model, "w");
    plotAngleOfAttackArrow(p_sharpened_ax, explorer_alpha_initial);
    hold(p_sharpened_ax, "off");
    title(p_sharpened_ax, "$p_r(x,y)=\tilde{p}_r+{p_r^\star}$", ...
        "Interpreter", "latex");
    p_sharpened_info_text = addAxisInfoText(p_sharpened_ax, ...
        "$\tilde{p}+$ aligned $p^\star$");

    plotPredictionSurface(p_tilde_ax, model, p_tilde0);
    configurePhysicalFieldAxes(p_tilde_ax, model, redWhiteBlueColormap());
    hold(p_tilde_ax, "on");
    plotAirfoilOverlay(p_tilde_ax, model, "w");
    plotAngleOfAttackArrow(p_tilde_ax, explorer_alpha_initial);
    hold(p_tilde_ax, "off");
    title(p_tilde_ax, "$\tilde{p}_r(x,y)$ POD-GPR", "Interpreter", "latex");
    p_tilde_info_text = addAxisInfoText(p_tilde_ax, ...
        podRankEnergyLabel(model.p_tilde_pod_model));

    plotPredictionSurface(nearest_p_ax, model, reference_p0);
    configurePhysicalFieldAxes(nearest_p_ax, model, redWhiteBlueColormap());
    hold(nearest_p_ax, "on");
    plotAirfoilOverlay(nearest_p_ax, model, "w");
    plotAngleOfAttackArrow(nearest_p_ax, reference0.alpha);
    hold(nearest_p_ax, "off");
    title(nearest_p_ax, "Reference $p(x,y)$", "Interpreter", "latex");
    nearest_p_info_text = addAxisInfoText(nearest_p_ax, ...
        referenceSampleLabel(reference0));

    drawShockIndicatorIsolinePanel(s_isoline_ax, model, reference_s0, predicted_s0, reference0, ...
        explorer_alpha_initial);
    [pressure_ref_metrics0, pressure_pred_metrics0] = drawAirfoilPressureProfilePanel( ...
        wall_pressure_ax, model, reference_p0, p_sharpened0, p_tilde0, ...
        reference0, explorer_alpha_initial, explorer_mach_initial);

    updateSharedPColorLimit([p_tilde_ax, p_sharpened_ax, nearest_p_ax], ...
        p_tilde0, p_sharpened0, reference_p0);
    updatePStarColorLimit(p_star_ax, p_star0);
    updatePStarColorLimit(p_error_ax, p_error0);

    annotation(fig, "textbox", control_layout.alpha_label, ...
        "String", "$\alpha$", ...
        "Interpreter", "latex", ...
        "EdgeColor", "none", ...
        "BackgroundColor", "none", ...
        "HorizontalAlignment", "left", ...
        "VerticalAlignment", "middle");
    alpha_slider = uicontrol(fig, ...
        "Style", "slider", ...
        "Units", "normalized", ...
        "Position", control_layout.alpha_slider, ...
        "Min", model.alpha_range(1), ...
        "Max", model.alpha_range(2), ...
        "Value", explorer_alpha_initial, ...
        "SliderStep", sliderStepFromResolution(50));
    alpha_value = uicontrol(fig, ...
        "Style", "edit", ...
        "Units", "normalized", ...
        "Position", control_layout.alpha_edit, ...
        "BackgroundColor", "w", ...
        "HorizontalAlignment", "left");

    annotation(fig, "textbox", control_layout.mach_label, ...
        "String", "$M$", ...
        "Interpreter", "latex", ...
        "EdgeColor", "none", ...
        "BackgroundColor", "none", ...
        "HorizontalAlignment", "left", ...
        "VerticalAlignment", "middle");
    mach_slider = uicontrol(fig, ...
        "Style", "slider", ...
        "Units", "normalized", ...
        "Position", control_layout.mach_slider, ...
        "Min", model.mach_range(1), ...
        "Max", model.mach_range(2), ...
        "Value", explorer_mach_initial, ...
        "SliderStep", sliderStepFromResolution(50));
    mach_value = uicontrol(fig, ...
        "Style", "edit", ...
        "Units", "normalized", ...
        "Position", control_layout.mach_edit, ...
        "BackgroundColor", "w", ...
        "HorizontalAlignment", "left");

    annotation(fig, "textbox", control_layout.testing_sample_label, ...
        "String", "test #", ...
        "Interpreter", "none", ...
        "EdgeColor", "none", ...
        "BackgroundColor", "none", ...
        "HorizontalAlignment", "left", ...
        "VerticalAlignment", "middle");
    testing_sample_value = uicontrol(fig, ...
        "Style", "edit", ...
        "Units", "normalized", ...
        "Position", control_layout.testing_sample_edit, ...
        "BackgroundColor", "w", ...
        "HorizontalAlignment", "left");

    snap_training_checkbox = uicontrol(fig, ...
        "Style", "checkbox", ...
        "Units", "normalized", ...
        "Position", control_layout.snap_training_checkbox, ...
        "BackgroundColor", "w", ...
        "String", "snap training", ...
        "Value", 0);
    snap_testing_checkbox = uicontrol(fig, ...
        "Style", "checkbox", ...
        "Units", "normalized", ...
        "Position", control_layout.snap_testing_checkbox, ...
        "BackgroundColor", "w", ...
        "String", "snap testing", ...
        "Value", 1);

    pressure_metrics_table = createPressureIntegralTable(fig, control_layout.pressure_metrics_table);
    updatePressureIntegralTable(pressure_metrics_table, reference0, pressure_ref_metrics0, pressure_pred_metrics0);

    param_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", control_layout.fit_samples_panel);
    [current_marker, nearest_marker] = drawFitSamplesPanel( ...
        param_ax, model, model.training_mach, model.training_alpha, ...
        explorer_mach_initial, explorer_alpha_initial, ...
        reference0.mach, reference0.alpha, true, "query");

    snap_training_checkbox.TooltipString = "Snap the query to the nearest training sample.";
    snap_testing_checkbox.TooltipString = "Snap the query to the nearest testing sample.";
    alpha_value.TooltipString = "Type an angle of attack in degrees.";
    mach_value.TooltipString = "Type a Mach number.";
    testing_sample_value.TooltipString = "Type the testing sample number shown in the Reference p(x,y) tile.";
    alpha_slider.Callback = @updatePrediction;
    mach_slider.Callback = @updatePrediction;
    alpha_value.Callback = @updatePredictionFromManualInputs;
    mach_value.Callback = @updatePredictionFromManualInputs;
    testing_sample_value.Callback = @updatePredictionFromTestingSampleInput;
    snap_training_checkbox.Callback = @updatePrediction;
    snap_testing_checkbox.Callback = @updatePrediction;
    is_updating = false;
    requested_testing_reference = emptyReferenceSample();

    updatePrediction();

    function updatePredictionFromManualInputs(~, ~)
        raw_alpha = str2double(string(alpha_value.String));
        raw_mach = str2double(string(mach_value.String));
        if ~(isscalar(raw_alpha) && isfinite(raw_alpha))
            raw_alpha = alpha_slider.Value;
        end
        if ~(isscalar(raw_mach) && isfinite(raw_mach))
            raw_mach = mach_slider.Value;
        end
        alpha_slider.Value = min(max(raw_alpha, model.alpha_range(1)), model.alpha_range(2));
        mach_slider.Value = min(max(raw_mach, model.mach_range(1)), model.mach_range(2));
        updatePrediction();
    end

    function updatePredictionFromTestingSampleInput(~, ~)
        sample_number = str2double(strtrim(string(testing_sample_value.String)));
        reference = testingReferenceSampleBySampleId(model, sample_number);
        if ~isfinite(reference.index)
            testing_sample_value.String = "";
            return;
        end
        snap_training_checkbox.Value = 0;
        snap_testing_checkbox.Value = 1;
        alpha_slider.Value = min(max(reference.alpha, model.alpha_range(1)), model.alpha_range(2));
        mach_slider.Value = min(max(reference.mach, model.mach_range(1)), model.mach_range(2));
        requested_testing_reference = reference;
        updatePrediction();
    end

    function updatePrediction(~, ~)
        if is_updating
            return;
        end
        is_updating = true;
        try

        requested_reference = requested_testing_reference;
        requested_testing_reference = emptyReferenceSample();
        if isfinite(requested_reference.index)
            reference = requested_reference;
            alpha = reference.alpha;
            mach = reference.mach;
            alpha_slider.Value = min(max(alpha, model.alpha_range(1)), model.alpha_range(2));
            mach_slider.Value = min(max(mach, model.mach_range(1)), model.mach_range(2));
        else
            raw_alpha = quantizeSliderValue(alpha_slider.Value, model.alpha_range, 50);
            raw_mach = quantizeSliderValue(mach_slider.Value, model.mach_range, 50);
            alpha_slider.Value = raw_alpha;
            mach_slider.Value = raw_mach;
            snap_sets = selectedSnapSets();
            if isempty(snap_sets)
                reference = nearestReferenceSample(model, raw_alpha, raw_mach, ["training", "testing"]);
                alpha = raw_alpha;
                mach = raw_mach;
            else
                reference = nearestReferenceSample(model, raw_alpha, raw_mach, snap_sets);
                alpha = reference.alpha;
                mach = reference.mach;
            end
        end

        [~, transforms] = mappedCombinedSectorSupportWeights(model, alpha, mach);
        [p_tilde, p_star, p_sharpened] = predictSharpenedPressureFields( ...
            model, alpha, mach, transforms);
        reference_p = referencePressureField(model, reference);
        p_error = p_sharpened - reference_p;
        reference_s = referenceShockIndicatorField(model, reference, reference_p);
        predicted_s = predictedShockIndicatorField(model, [], p_sharpened);

        deleteCurrentPredictionGraphics(ax);
        deleteCurrentPredictionGraphics(p_tilde_ax);
        deleteCurrentPredictionGraphics(p_sharpened_ax);
        deleteCurrentPredictionGraphics(p_star_ax);
        deleteCurrentPredictionGraphics(nearest_p_ax);
        deleteCurrentPredictionGraphics(p_error_ax);

        drawRegressedShockGeometryPanel(ax, model, transforms, alpha, mach);

        hold(p_tilde_ax, "on");
        surface_handle = plotPredictionSurface(p_tilde_ax, model, p_tilde);
        plotAngleOfAttackArrow(p_tilde_ax, alpha);
        sendGraphicsToBack(surface_handle);
        hold(p_tilde_ax, "off");

        hold(p_sharpened_ax, "on");
        surface_handle = plotPredictionSurface(p_sharpened_ax, model, p_sharpened);
        plotAngleOfAttackArrow(p_sharpened_ax, alpha);
        sendGraphicsToBack(surface_handle);
        hold(p_sharpened_ax, "off");

        hold(p_star_ax, "on");
        surface_handle = plotPredictionSurface(p_star_ax, model, p_star);
        plotAngleOfAttackArrow(p_star_ax, alpha);
        plotPStarGeometricObjects(p_star_ax, model, transforms);
        sendGraphicsToBack(surface_handle);
        hold(p_star_ax, "off");

        hold(p_error_ax, "on");
        surface_handle = plotPredictionSurface(p_error_ax, model, p_error);
        plotAngleOfAttackArrow(p_error_ax, alpha);
        sendGraphicsToBack(surface_handle);
        hold(p_error_ax, "off");

        hold(nearest_p_ax, "on");
        surface_handle = plotPredictionSurface(nearest_p_ax, model, reference_p);
        plotAngleOfAttackArrow(nearest_p_ax, reference.alpha);
        sendGraphicsToBack(surface_handle);
        hold(nearest_p_ax, "off");

        drawShockIndicatorIsolinePanel(s_isoline_ax, model, reference_s, predicted_s, reference, alpha);
        [pressure_ref_metrics, pressure_pred_metrics] = drawAirfoilPressureProfilePanel( ...
            wall_pressure_ax, model, reference_p, p_sharpened, p_tilde, ...
            reference, alpha, mach);

        updateSharedPColorLimit([p_tilde_ax, p_sharpened_ax, nearest_p_ax], ...
            p_tilde, p_sharpened, reference_p);
        updatePStarColorLimit(p_star_ax, p_star);
        updatePStarColorLimit(p_error_ax, p_error);
        p_tilde_info_text.String = podRankEnergyLabel(model.p_tilde_pod_model);
        p_star_info_text.String = pStarPodRankEnergySummary(model.sector_models);
        p_sharpened_info_text.String = "$\tilde{p}+$ aligned $p^\star$";
        nearest_p_info_text.String = referenceSampleLabel(reference);
        p_error_info_text.String = predictionErrorLabel(model, p_error, reference);
        updatePressureIntegralTable(pressure_metrics_table, reference, pressure_ref_metrics, pressure_pred_metrics);
        alpha_value.String = sprintf("%.3f", alpha);
        mach_value.String = sprintf("%.4f", mach);
        if reference.dataset == "testing" && isfinite(reference.sample_id)
            testing_sample_value.String = sprintf("%d", reference.sample_id);
        else
            testing_sample_value.String = "";
        end
        current_marker.XData = mach;
        current_marker.YData = alpha;
        nearest_marker.XData = reference.mach;
        nearest_marker.YData = reference.alpha;
        exposeFigureHandles(fig, model);
        drawnow limitrate nocallbacks;
        catch update_error
            is_updating = false;
            rethrow(update_error);
        end
        is_updating = false;
    end

    function snap_sets = selectedSnapSets()
        snap_sets = strings(0, 1);
        if logical(snap_training_checkbox.Value)
            snap_sets(end + 1, 1) = "training";
        end
        if logical(snap_testing_checkbox.Value)
            snap_sets(end + 1, 1) = "testing";
        end
    end
end
