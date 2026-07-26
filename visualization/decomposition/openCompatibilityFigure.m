function openCompatibilityFigure(model, train_data, sectors)
%OPENCOMPATIBILITYFIGURE Training-snapshot compatibility-condition explorer.
%   This diagnostic uses only stored training snapshots. Slider values snap
%   to the nearest training case; no POD-GPR prediction is performed.

    alpha_train = train_data.alpha(:);
    mach_train = train_data.mach(:);
    n_snapshots = numel(alpha_train);
    if n_snapshots == 0
        error("openCompatibilityFigure:EmptyTrainingData", ...
            "train_data must contain at least one training snapshot.");
    end

    Xq = double(train_data.x_grid);
    Yq = double(train_data.y_grid);
    initial_idx = nearestTrainingSnapshot(model.alpha_initial, model.mach_initial);

    fig = figure( ...
        "Name", "Compatibility Condition Explorer - training snapshots only", ...
        "Color", "w", ...
        "Units", "pixels", ...
        "Position", [80, 60, 1480, 980]);
    control_layout = explorerControlLayout();

    field_w = 0.21;
    field_h = 0.24;
    left_x = 0.045;
    mid_left_x = 0.285;
    mid_right_x = 0.525;
    right_x = 0.765;
    top_y = 0.64;
    bottom_y = 0.31;

    p_tilde_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [left_x, top_y, field_w, field_h]);
    s_field_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [mid_left_x, top_y, field_w, field_h]);
    eta_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [mid_right_x, top_y, field_w, field_h]);
    f_eta_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [right_x, top_y, field_w, field_h]);
    p_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [left_x, bottom_y, field_w, field_h]);
    profile_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [mid_left_x, bottom_y, field_w, field_h]);
    gradient_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [mid_right_x, bottom_y, field_w, field_h]);
    residual_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", [right_x, bottom_y, field_w, field_h]);
    sector_eta_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", control_layout.sector_eta_panel);
    fit_samples_ax = axes("Parent", fig, "Units", "normalized", ...
        "Position", control_layout.fit_samples_panel);
    axes_handles = [p_tilde_ax, s_field_ax, eta_ax, f_eta_ax, p_ax, ...
        profile_ax, gradient_ax, residual_ax, sector_eta_ax, fit_samples_ax];
    set(axes_handles, "FontSize", 11, "Color", "w", "LineWidth", 0.8);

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
        "Min", min(alpha_train), ...
        "Max", max(alpha_train), ...
        "Value", alpha_train(initial_idx), ...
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
        "Min", min(mach_train), ...
        "Max", max(mach_train), ...
        "Value", mach_train(initial_idx), ...
        "SliderStep", sliderStepFromResolution(50));
    mach_value = uicontrol(fig, ...
        "Style", "edit", ...
        "Units", "normalized", ...
        "Position", control_layout.mach_edit, ...
        "BackgroundColor", "w", ...
        "HorizontalAlignment", "left");
    annotation(fig, "textbox", control_layout.profile_y_label, ...
        "String", "$y$", ...
        "Interpreter", "latex", ...
        "EdgeColor", "none", ...
        "BackgroundColor", "none", ...
        "HorizontalAlignment", "left", ...
        "VerticalAlignment", "middle");
    profile_y_value = uicontrol(fig, ...
        "Style", "edit", ...
        "Units", "normalized", ...
        "Position", control_layout.profile_y_edit, ...
        "BackgroundColor", "w", ...
        "HorizontalAlignment", "left");
    fit_current_marker = drawFitSamplesPanel( ...
        fit_samples_ax, model, mach_train, alpha_train, ...
        mach_train(initial_idx), alpha_train(initial_idx), ...
        [], [], false, "current");
    profile_y_override = NaN;
    alpha_slider.Callback = @updateFromSliders;
    mach_slider.Callback = @updateFromSliders;
    alpha_value.Callback = @updateFromManualInputs;
    mach_value.Callback = @updateFromManualInputs;
    profile_y_value.Callback = @updateFromProfileYInput;
    alpha_value.TooltipString = "Type an angle of attack in degrees.";
    mach_value.TooltipString = "Type a Mach number.";
    profile_y_value.TooltipString = "Type a y position for the profile line; clear to use the upper-shock centroid.";

    updateFigure(initial_idx);

    function updateFromSliders(~, ~)
        updateFigure(nearestTrainingSnapshot(alpha_slider.Value, mach_slider.Value));
    end

    function updateFromManualInputs(~, ~)
        alpha_val = str2double(string(alpha_value.String));
        mach_val = str2double(string(mach_value.String));
        if ~(isscalar(alpha_val) && isfinite(alpha_val))
            alpha_val = alpha_slider.Value;
        end
        if ~(isscalar(mach_val) && isfinite(mach_val))
            mach_val = mach_slider.Value;
        end
        updateFigure(nearestTrainingSnapshot(alpha_val, mach_val));
    end

    function updateFromProfileYInput(~, ~)
        y_text = strtrim(string(profile_y_value.String));
        if strlength(y_text) == 0
            profile_y_override = NaN;
        else
            y_val = str2double(y_text);
            if isscalar(y_val) && isfinite(y_val)
                profile_y_override = y_val;
            end
        end
        updateFigure(nearestTrainingSnapshot(alpha_slider.Value, mach_slider.Value));
    end

    function i_snap = nearestTrainingSnapshot(alpha_val, mach_val)
        [~, i_snap] = min((alpha_train - alpha_val).^2 + (mach_train - mach_val).^2);
    end

    function updateFigure(i_snap)
        alpha_snap = alpha_train(i_snap);
        mach_snap = mach_train(i_snap);

        alpha_slider.Value = alpha_snap;
        mach_slider.Value = mach_snap;
        alpha_value.String = sprintf("%.3f", alpha_snap);
        mach_value.String = sprintf("%.4f", mach_snap);
        fit_current_marker.XData = mach_snap;
        fit_current_marker.YData = alpha_snap;

        p = double(train_data.p(:, :, i_snap));
        p_tilde = double(train_data.p_tilde(:, :, i_snap));
        s_raw_field = currentRawSField(i_snap);
        s_field = currentSField(i_snap);
        eta = double(train_data.eta(:, :, i_snap));
        s_raw_field(~isfinite(s_raw_field) | s_raw_field < 0) = 0;
        s_field(~isfinite(s_field) | s_field < 0) = 0;
        eta(~isfinite(eta) | eta < 0) = 0;
        [shock_region_masks, shock_side_masks, shock_sector_indices] = snapshotShockRegionMasks(i_snap, size(eta));
        shock_sector_defs = activeSectorDefinitions(shock_sector_indices);
        [eta_l_components, s_component_fields] = snapshotEtaLComponents( ...
            i_snap, s_field, eta, shock_region_masks, shock_side_masks, ...
            shock_sector_defs, shock_sector_indices);
        f_eta = etaLComponentsToDetectedShockPdf(eta_l_components, Xq(:, 1), model);

        ray = currentSnapshotXRay(eta_l_components, shock_sector_indices, profile_y_override);
        profile_y_value.String = sprintf("%.4f", ray.y0);
        [p_ray, p_tilde_ray, ~] = extractXGridLine( ...
            p, p_tilde, eta, ray);
        p_star_ray = p_ray - p_tilde_ray;
        p_star_ray(~isfinite(p_star_ray)) = 0;
        p_star_l_ray_components = pStarLComponentsOnRay( ...
            i_snap, shock_sector_indices, ray);
        eta_line_components = etaLComponentsOnRay(ray, eta_l_components);
        dp_dx_ray = gradient(p_ray, ray.t);
        support = integrationSupportOnSlice(ray, eta_l_components, model);
        flat_points = integrationEndpointPoints(ray, support);
        [q_ray, cdf_component_ray] = cdfBookkeepingProfilesOnRay( ...
            ray, p_ray, dp_dx_ray, eta_line_components, model);
        p_star = p - p_tilde;
        p_star(~isfinite(p_star)) = 0;

        shock_pca_transforms = snapshotShockPcaTransforms( ...
            i_snap, s_field, eta_l_components, shock_sector_indices);

        drawPTildePanel(p_tilde, ray, flat_points, alpha_snap, mach_snap);
        drawSPanel(s_raw_field, shock_pca_transforms, alpha_snap);
        drawEtaPanel(eta, s_component_fields, shock_sector_indices, alpha_snap);
        drawSectorEtaOverlayPanel(eta_l_components, shock_sector_indices, alpha_snap);
        drawFEtaPanel(f_eta, eta, alpha_snap);
        drawPPanel(p, eta, f_eta, alpha_snap);
        drawProfilePanel(ray, p_ray, p_tilde_ray, p_star_ray, q_ray, cdf_component_ray, flat_points);
        drawGradientPanel( ...
            ray, p_tilde_ray, p_star_l_ray_components, dp_dx_ray, ...
            q_ray, cdf_component_ray, flat_points);
        drawPStarPanel(p_star, eta, f_eta, alpha_snap);

        exposeFigureHandles(fig, model);
        drawnow limitrate;
    end

    function drawPTildePanel(p_tilde, ray, flat_points, alpha_snap, mach_snap)
        cla(p_tilde_ax);
        plotCompatibilityFieldSurface(p_tilde_ax, Xq, Yq, p_tilde, redWhiteBlueColormap());
        updateCompatibilityPColorLimit(p_tilde_ax, p_tilde);
        hold(p_tilde_ax, "on");
        plotAirfoilOverlay(p_tilde_ax, model, "w");
        plotAngleOfAttackArrow(p_tilde_ax, alpha_snap);
        plotAnalysisLine(p_tilde_ax, ray);
        plotFlatPointMarkers(p_tilde_ax, ray, flat_points);
        hold(p_tilde_ax, "off");
        title(p_tilde_ax, sprintf("$\\tilde{p}(x,y)$, $\\alpha=%.2f^{\\circ}$, $M=%.3f$", ...
            alpha_snap, mach_snap), "Interpreter", "latex");
        configureCompatibilityFieldAxes(p_tilde_ax);
        addFieldOverlayLegend(p_tilde_ax);
    end

    function drawPPanel(p, ~, ~, alpha_snap)
        cla(p_ax);
        plotCompatibilityFieldSurface(p_ax, Xq, Yq, p, redWhiteBlueColormap());
        updateCompatibilityPColorLimit(p_ax, p);
        hold(p_ax, "on");
        plotAirfoilOverlay(p_ax, model, "w");
        plotAngleOfAttackArrow(p_ax, alpha_snap);
        hold(p_ax, "off");
        title(p_ax, "$p(x,y)$", "Interpreter", "latex");
        configureCompatibilityFieldAxes(p_ax);
    end

    function drawSPanel(s_raw_field, shock_pca_transforms, alpha_snap)
        cla(s_field_ax);
        plotCompatibilityFieldSurface(s_field_ax, Xq, Yq, s_raw_field, whiteToMagentaColormap());
        updateNonnegativeColorLimit(s_field_ax, s_raw_field, 1);
        hold(s_field_ax, "on");
        plotAirfoilOverlay(s_field_ax, model, "none");
        plotAngleOfAttackArrow(s_field_ax, alpha_snap);
        plotPhysicalTransformBoxes(s_field_ax, model, shock_pca_transforms);
        plotPhysicalTransformAnnotations(s_field_ax, shock_pca_transforms, model.principal_axis_std_scale, model);
        plotTransformNameLabels(s_field_ax, shock_pca_transforms, model);
        hold(s_field_ax, "off");
        title(s_field_ax, "$s(x,y)$", "Interpreter", "latex");
        configureCompatibilityFieldAxes(s_field_ax);
        addFieldOverlayLegend(s_field_ax);
    end

    function drawEtaPanel(eta, s_trace_components, sector_indices, alpha_snap)
        cla(eta_ax);
        plotCompatibilityFieldSurface(eta_ax, Xq, Yq, eta, whiteToMagentaColormap());
        updateNonnegativeColorLimit(eta_ax, eta, 1);
        hold(eta_ax, "on");
        trace_handles = plotDeltaStarTraceOverlay( ...
            eta_ax, Xq, Yq, s_trace_components, model, sector_indices);
        plotAirfoilOverlay(eta_ax, model, "none");
        plotAngleOfAttackArrow(eta_ax, alpha_snap);
        hold(eta_ax, "off");
        title(eta_ax, etaTitleFromModel(model), "Interpreter", "latex");
        configureCompatibilityFieldAxes(eta_ax);
        if ~isempty(trace_handles)
            addFieldOverlayLegend(eta_ax);
        end
    end

    function drawSectorEtaOverlayPanel(eta_l_components, sector_indices, alpha_snap)
        delete(allchild(sector_eta_ax));
        hold(sector_eta_ax, "off");
        if isempty(eta_l_components)
            hold(sector_eta_ax, "on");
            plotAirfoilOverlay(sector_eta_ax, model, "none");
            plotAngleOfAttackArrow(sector_eta_ax, alpha_snap);
            hold(sector_eta_ax, "off");
            title(sector_eta_ax, "per-sector $\eta_\ell$ (none active)", ...
                "Interpreter", "latex");
            configureCompatibilityFieldAxes(sector_eta_ax);
            return;
        end
        if ismatrix(eta_l_components)
            eta_l_components = reshape(eta_l_components, [size(eta_l_components), 1]);
        end

        eta_l_components(~isfinite(eta_l_components) | eta_l_components < 0) = 0;
        shared_peak = max(eta_l_components(:), [], "omitnan");
        has_active_component = isfinite(shared_peak) && shared_peak > 0;
        if ~has_active_component
            shared_peak = 1;
        end

        hold(sector_eta_ax, "on");
        n_components = size(eta_l_components, 3);
        for component_idx = 1:n_components
            eta_field = double(eta_l_components(:, :, component_idx));
            eta_peak = max(eta_field(:), [], "omitnan");
            if ~(isfinite(eta_peak) && eta_peak > 0)
                continue;
            end
            if component_idx <= numel(sector_indices)
                sector_idx = sector_indices(component_idx);
            else
                sector_idx = component_idx;
            end
            color = sectorDisplayColor(model, sector_idx);
            alpha_field = min(max(eta_field ./ shared_peak, 0), 1);

            surface(sector_eta_ax, Xq, Yq, zeros(size(eta_field)), ...
                "EdgeColor", "none", ...
                "FaceColor", color, ...
                "AlphaData", alpha_field, ...
                "FaceAlpha", "interp", ...
                "AlphaDataMapping", "none", ...
                "HandleVisibility", "off", ...
                "Tag", "sector_eta_overlay");
        end
        view(sector_eta_ax, 2);
        plotAirfoilOverlay(sector_eta_ax, model, "none");
        plotAngleOfAttackArrow(sector_eta_ax, alpha_snap);
        hold(sector_eta_ax, "off");

        if has_active_component
            title(sector_eta_ax, "per-sector $\eta_\ell$ (color = sector)", ...
                "Interpreter", "latex");
        else
            title(sector_eta_ax, "per-sector $\eta_\ell$ (none active)", ...
                "Interpreter", "latex");
        end
        configureCompatibilityFieldAxes(sector_eta_ax);
    end

    function drawFEtaPanel(f_eta, ~, alpha_snap)
        cla(f_eta_ax);
        plotCompatibilityFieldSurface(f_eta_ax, Xq, Yq, f_eta, whiteToBlackColormap());
        updateNonnegativeColorLimit(f_eta_ax, f_eta, 1);
        hold(f_eta_ax, "on");
        plotAirfoilOverlay(f_eta_ax, model, "none");
        plotAngleOfAttackArrow(f_eta_ax, alpha_snap);
        hold(f_eta_ax, "off");
        title(f_eta_ax, "$\sum_\ell f_\ell,\quad f_\ell=\eta_\ell/\int \eta_\ell\,dx$", "Interpreter", "latex");
        configureCompatibilityFieldAxes(f_eta_ax);
    end

    function styles = compatibilityLineStyles()
        styles = struct();
        styles.raw = [0.10, 0.10, 0.10];
        styles.smooth = [0.10, 0.55, 0.18];
        styles.shock = [0.85, 0.33, 0.10];
        styles.mollified = [0.00, 0.28, 0.75];
        styles.sharp = [0.82, 0.10, 0.10];
        styles.line_width = 1.0;
    end

    function drawProfilePanel(ray, p_ray, p_tilde_ray, p_star_ray, q_ray, cdf_component_ray, flat_points)
        styles = compatibilityLineStyles();
        cla(profile_ax);
        plot(profile_ax, ray.t, p_ray, "-", ...
            "Color", styles.raw, "LineWidth", styles.line_width, "DisplayName", "$p$");
        hold(profile_ax, "on");
        plot(profile_ax, ray.t, q_ray, "-", ...
            "Color", styles.smooth, "LineWidth", styles.line_width, "DisplayName", "$q$");
        plot(profile_ax, ray.t, cdf_component_ray, "-", ...
            "Color", styles.shock, "LineWidth", styles.line_width, ...
            "DisplayName", "$\sum_\ell \Delta p_{\ell}F_{\ell}$");
        plot(profile_ax, ray.t, p_tilde_ray, "-", ...
            "Color", styles.mollified, "LineWidth", styles.line_width, "DisplayName", "$\tilde{p}$");
        plot(profile_ax, ray.t, p_star_ray, ":", ...
            "Color", styles.sharp, "LineWidth", styles.line_width, "DisplayName", "$p^\star$");
        plotSupportEndpointLines(profile_ax, ray, flat_points);
        xline(profile_ax, 0, "--", "Color", [0.35, 0.35, 0.35], ...
            "LineWidth", styles.line_width, "HandleVisibility", "off");
        hold(profile_ax, "off");
        grid(profile_ax, "on");
        set(profile_ax, "TickLabelInterpreter", "latex");
        xlabel(profile_ax, "$x-x^\star$", "Interpreter", "latex");
        ylabel(profile_ax, "$p$", "Interpreter", "latex");
        title(profile_ax, sprintf("$p$, $q$, $\\sum_\\ell \\Delta p_\\ell F_\\ell$, $\\tilde{p}$, and $p^\\star$ along $x$ at $y=%.4g$", ray.y0), ...
            "Interpreter", "latex");
        legend(profile_ax, "Location", "south", "Interpreter", "latex");
    end

    function drawGradientPanel( ...
            ray, p_tilde_ray, p_star_l_ray_components, dp_dx_ray, ...
            q_ray, cdf_component_ray, flat_points)
        styles = compatibilityLineStyles();
        dp_tilde_dx_ray = gradient(p_tilde_ray, ray.t);
        dq_dx_ray = gradient(q_ray, ray.t);
        shock_pdf_ray = gradient(cdf_component_ray, ray.t);
        cla(gradient_ax);
        plot(gradient_ax, ray.t, dp_dx_ray, "-", ...
            "Color", styles.raw, "LineWidth", styles.line_width, ...
            "DisplayName", "$\partial p/\partial x$");
        hold(gradient_ax, "on");
        plot(gradient_ax, ray.t, dq_dx_ray, "-", ...
            "Color", styles.smooth, "LineWidth", styles.line_width, ...
            "DisplayName", "$\partial q/\partial x$");
        plot(gradient_ax, ray.t, shock_pdf_ray, "-", ...
            "Color", styles.shock, "LineWidth", styles.line_width, ...
            "DisplayName", "$\sum_\ell \Delta p_\ell f_\ell$");
        plot(gradient_ax, ray.t, dp_tilde_dx_ray, "-", ...
            "Color", styles.mollified, "LineWidth", styles.line_width, ...
            "DisplayName", "$\partial\tilde{p}/\partial x$");
        for component_idx = 1:size(p_star_l_ray_components, 2)
            dp_star_l_dx_ray = gradient(p_star_l_ray_components(:, component_idx)', ray.t);
            handle_visibility = "off";
            display_name = "";
            if component_idx == 1
                handle_visibility = "on";
                display_name = "$\partial p^\star_\ell/\partial x$";
            end
            plot(gradient_ax, ray.t, dp_star_l_dx_ray, ":", ...
                "Color", styles.sharp, "LineWidth", styles.line_width, ...
                "DisplayName", display_name, ...
                "HandleVisibility", handle_visibility);
        end
        ylabel(gradient_ax, "$\partial(\cdot)/\partial x$", "Interpreter", "latex");

        plotSupportEndpointLines(gradient_ax, ray, flat_points);
        xline(gradient_ax, 0, "--", "Color", [0.35, 0.35, 0.35], ...
            "LineWidth", styles.line_width, "HandleVisibility", "off");
        hold(gradient_ax, "off");
        grid(gradient_ax, "on");
        set(gradient_ax, "TickLabelInterpreter", "latex");
        xlabel(gradient_ax, "$x-x^\star$", "Interpreter", "latex");
        title(gradient_ax, "$\tilde{p}$ compatibility condition along $x$", ...
            "Interpreter", "latex");
        legend(gradient_ax, "Location", "south", "Interpreter", "latex");
    end

    function plotSupportEndpointLines(ax, ray, flat_points)
        if ~isstruct(flat_points) || ~isfield(flat_points, "left_idx") || ...
                ~isfield(flat_points, "right_idx")
            return;
        end
        if flat_points.left_idx >= 1 && flat_points.left_idx <= numel(ray.t)
            xline(ax, ray.t(flat_points.left_idx), ":", ...
                "Color", [0.45, 0.45, 0.45], ...
                "LineWidth", 1.0, ...
                "DisplayName", "$x_-$");
        end
        if flat_points.right_idx >= 1 && flat_points.right_idx <= numel(ray.t)
            xline(ax, ray.t(flat_points.right_idx), ":", ...
                "Color", [0.45, 0.45, 0.45], ...
                "LineWidth", 1.0, ...
                "DisplayName", "$x_+$");
        end
    end

    function drawPStarPanel(p_star, ~, ~, alpha_snap)
        cla(residual_ax);
        plotCompatibilityFieldSurface(residual_ax, Xq, Yq, p_star, redWhiteBlueColormap());
        vmax = percentileAbsLimit(p_star, 99, 1);
        clim(residual_ax, [-vmax, vmax]);
        hold(residual_ax, "on");
        plotAirfoilOverlay(residual_ax, model, "w");
        plotAngleOfAttackArrow(residual_ax, alpha_snap);
        hold(residual_ax, "off");
        title(residual_ax, "$p^\star(x,y)=p-\tilde{p}$", "Interpreter", "latex");
        configureCompatibilityFieldAxes(residual_ax);
    end

    function ray = currentSnapshotXRay(eta_l_components, shock_sector_indices, y_override)
        centroid = upperAirfoilCentroidFromComponents(eta_l_components, shock_sector_indices);
        if ~all(isfinite(centroid))
            centroid = [0.5, 0.25];
        end
        line_center = centroid;
        if nargin >= 3 && isscalar(y_override) && isfinite(y_override)
            line_center(2) = y_override;
        end
        ray = struct();
        ray.centroid = centroid(:);
        ray.pca_centroid = centroid(:);
        ray = populateXLineCoordinates(ray, line_center);
    end

    function centroid = upperAirfoilCentroidFromComponents(eta_l_components, shock_sector_indices)
        centroid = [NaN, NaN];
        if isempty(eta_l_components) || isempty(shock_sector_indices)
            return;
        end
        if ismatrix(eta_l_components)
            eta_l_components = reshape(eta_l_components, [size(eta_l_components), 1]);
        end
        n_components = min(size(eta_l_components, 3), numel(shock_sector_indices));
        weights = zeros(size(eta_l_components, 1), size(eta_l_components, 2));
        for component_idx = 1:n_components
            sector_idx = shock_sector_indices(component_idx);
            if ~(sector_idx >= 1 && sector_idx <= numel(sectors)) || ...
                    ~isUpperAirfoilSector(sectors(sector_idx))
                continue;
            end
            eta_component = double(eta_l_components(:, :, component_idx));
            eta_component(~isfinite(eta_component) | eta_component < 0) = 0;
            weights = weights + eta_component;
        end
        if max(weights(:), [], "all", "omitnan") <= 0
            return;
        end
        [centroid, ~] = computeWeightedPca(Xq, Yq, weights);
    end

    function is_upper = isUpperAirfoilSector(sector_def)
        sector_name = "";
        if isstruct(sector_def)
            if isfield(sector_def, "base_name") && strlength(string(sector_def.base_name)) > 0
                sector_name = string(sector_def.base_name);
            elseif isfield(sector_def, "base_sector_name") && strlength(string(sector_def.base_sector_name)) > 0
                sector_name = string(sector_def.base_sector_name);
            elseif isfield(sector_def, "name") && strlength(string(sector_def.name)) > 0
                sector_name = string(sector_def.name);
            elseif isfield(sector_def, "sector_name")
                sector_name = string(sector_def.sector_name);
            end
        else
            sector_name = string(sector_def);
        end
        is_upper = sector_name == "upper_airfoil";
    end

    function s_field = currentSField(i_snap)
        if isfield(train_data, "s") && ...
                ndims(train_data.s) == 3 && ...
                size(train_data.s, 3) >= i_snap
            s_field = double(train_data.s(:, :, i_snap));
        else
            s_field = double(train_data.eta(:, :, i_snap));
        end
    end

    function s_field = currentRawSField(i_snap)
        if isfield(train_data, "s_raw") && ...
                ndims(train_data.s_raw) == 3 && ...
                size(train_data.s_raw, 3) >= i_snap
            s_field = double(train_data.s_raw(:, :, i_snap));
        else
            s_field = currentSField(i_snap);
        end
    end

    function [flow_ux, flow_uy] = currentFlowFields(i_snap)
        flow_ux = [];
        flow_uy = [];
        if isfield(train_data, "flow_ux_train") && isfield(train_data, "flow_uy_train") && ...
                ~isempty(train_data.flow_ux_train) && ~isempty(train_data.flow_uy_train) && ...
                i_snap <= size(train_data.flow_ux_train, 1) && i_snap <= size(train_data.flow_uy_train, 1)
            flow_ux = reshape(double(train_data.flow_ux_train(i_snap, :)), size(Xq));
            flow_uy = reshape(double(train_data.flow_uy_train(i_snap, :)), size(Xq));
        end
    end

    function p_field = currentPressureField(i_snap)
        p_field = [];
        if isfield(train_data, "p") && ndims(train_data.p) == 3 && ...
                size(train_data.p, 3) >= i_snap
            p_field = double(train_data.p(:, :, i_snap));
        elseif isfield(model, "p_cart_train") && ~isempty(model.p_cart_train) && ...
                i_snap <= size(model.p_cart_train, 1)
            p_field = reshape(double(model.p_cart_train(i_snap, :)), size(Xq));
        end
    end

    function p_star_l = currentPStarLField(i_snap, sector_idx, region_mask)
        p_star_l = [];
        if ~isfield(train_data, "p_star_l_train") || isempty(train_data.p_star_l_train) || ...
                i_snap > size(train_data.p_star_l_train, 1)
            return;
        end
        if ~ismatrix(train_data.p_star_l_train)
            if sector_idx < 1 || sector_idx > size(train_data.p_star_l_train, 3)
                return;
            end
            p_star_l = reshape(double(train_data.p_star_l_train(i_snap, :, sector_idx)), size(Xq));
        else
            p_star_l = reshape(double(train_data.p_star_l_train(i_snap, :)), size(Xq));
        end
        p_star_l(~region_mask | ~isfinite(p_star_l)) = 0;
    end

    function transforms = snapshotShockPcaTransforms(i_snap, s_field, eta_l_components, shock_sector_indices)
        n_model_sectors = numel(model.sector_models);
        if n_model_sectors < 1
            transforms = struct([]);
            return;
        end

        transforms = repmat(emptyPredictedTransform(model.sector_models{1}, NaN), 1, n_model_sectors);
        for sector_idx = 1:n_model_sectors
            transforms(sector_idx) = emptyPredictedTransform(model.sector_models{sector_idx}, NaN);
        end

        [flow_ux_i, flow_uy_i] = currentFlowFields(i_snap);
        p_field_i = currentPressureField(i_snap);
        for sector_idx = shock_sector_indices(:)'
            if sector_idx > numel(sectors) || sector_idx > n_model_sectors
                continue;
            end
            if ~isfield(sectors(sector_idx), "mask") || ...
                    ~isequal(size(sectors(sector_idx).mask), size(s_field))
                continue;
            end

            region_mask = sectorRegionMaskForSample( ...
                sectors(sector_idx), i_snap, sectors(sector_idx).mask);
            s_indicator = s_field;
            s_indicator(~region_mask | ~isfinite(s_indicator)) = 0;
            s_indicator(s_indicator < 0) = 0;
            p_sector = p_field_i;
            if ~isempty(p_sector)
                p_sector(~region_mask | ~isfinite(p_sector)) = NaN;
            end
            p_star_l_sector = [];
            if sanitizeAlignmentTransformPcaMode(model.alignment_transform_pca_mode) == "pstar_zero_line"
                p_star_l_sector = currentPStarLField(i_snap, sector_idx, region_mask);
            end
            eta_l = etaLComponentFromActiveList( ...
                eta_l_components, shock_sector_indices, sector_idx, size(s_field));
            [info, is_valid] = alignmentMetadataForMode( ...
                s_indicator, eta_l, Xq, Yq, sectors(sector_idx), ...
                model.alignment_transform_pca_mode, alignmentAxisAssignmentModeFromModel(model), ...
                alignmentAxisIsotropyRatioTolFromModel(model), ...
                alignmentEtaPowerPcaPowerFromModel(model), flow_ux_i, flow_uy_i, p_sector, ...
                p_star_l_sector, region_mask, pstarZeroLineThresholdFromModel(model));
            if ~is_valid
                continue;
            end

            transform = emptyPredictedTransform(model.sector_models{sector_idx}, 1);
            transform.anchor = info.anchor;
            transform.centroid = info.centroid;
            transform.lambda_major = info.lambda_major;
            transform.lambda_minor = info.lambda_minor;
            transform.sigma_major = info.sigma_major;
            transform.sigma_minor = info.sigma_minor;
            transform.major_axis = info.major_axis;
            transform.minor_axis = info.minor_axis;
            transform.tangent_axis = info.tangent_axis;
            transform.normal_axis = info.normal_axis;
            transform.lambda_tangent = info.lambda_tangent;
            transform.lambda_normal = info.lambda_normal;
            transform.sigma_tangent = info.sigma_tangent;
            transform.sigma_normal = info.sigma_normal;
            transform.axis_assignment_mode = info.axis_assignment_mode;
            transform.axis_reference = info.axis_reference;
            transform.axis_swap_detected = info.axis_swap_detected;
            transform.axis_degenerate = info.axis_degenerate;
            transform.pca_eigenvalue_ratio = info.pca_eigenvalue_ratio;
            transform.flow_reference_axis = info.flow_reference_axis;
            transform.flow_reference_source = info.flow_reference_source;
            transform.lobe_segment_angle = info.lobe_segment_angle;
            transform.lobe_mass_ratio = info.lobe_mass_ratio;
            transform.lobe_separation = info.lobe_separation;
            transform.pstar_plus_centroid = info.pstar_plus_centroid;
            transform.pstar_minus_centroid = info.pstar_minus_centroid;
            transform.pstar_lobe_source = info.pstar_lobe_source;
            transform.has_shock = true;
            transforms(sector_idx) = transform;
        end
    end

    function eta_l = etaLComponentFromActiveList(eta_l_components, active_sector_indices, sector_idx, grid_size)
        eta_l = zeros(grid_size);
        component_idx = find(active_sector_indices(:)' == sector_idx, 1, "first");
        if isempty(component_idx) || isempty(eta_l_components) || ...
                component_idx > size(eta_l_components, 3)
            return;
        end
        eta_l = double(eta_l_components(:, :, component_idx));
        eta_l(~isfinite(eta_l) | eta_l < 0) = 0;
    end

    function [shock_region_masks, shock_side_masks, active_sectors] = snapshotShockRegionMasks(i_snap, grid_size)
        if isfield(model, "has_shock_sector") && size(model.has_shock_sector, 1) >= i_snap
            has_shock = logical(model.has_shock_sector(i_snap, :));
        else
            has_shock = true(1, numel(sectors));
        end

        active_sectors = find(has_shock(1:min(numel(sectors), numel(has_shock))));
        shock_region_masks = false([grid_size, numel(active_sectors)]);
        shock_side_masks = true([grid_size, numel(active_sectors)]);
        for k = 1:numel(active_sectors)
            sector_idx = active_sectors(k);
            if isfield(sectors(sector_idx), "mask") && ...
                    isequal(size(sectors(sector_idx).mask), grid_size)
                region_mask = sectorRegionMaskForSample( ...
                    sectors(sector_idx), i_snap, sectors(sector_idx).mask);
                if isfield(model, "inside_airfoil") && ...
                        isequal(size(model.inside_airfoil), grid_size)
                    region_mask = region_mask | (sectors(sector_idx).mask & model.inside_airfoil);
                end
                shock_region_masks(:, :, k) = region_mask;
                shock_side_masks(:, :, k) = airfoilSideMaskForSector(sectors(sector_idx), Yq);
            end
        end
    end

    function [eta_l_components, s_component_fields] = snapshotEtaLComponents( ...
            i_snap, s_field, eta_sum, shock_region_masks, shock_side_masks, ...
            shock_sector_defs, shock_sector_indices)
        [stored_eta_l_components, stored_s_component_fields] = storedSnapshotEtaLComponents( ...
            i_snap, s_field, shock_region_masks, shock_side_masks, ...
            shock_sector_defs, shock_sector_indices);
        if ~isempty(stored_eta_l_components)
            eta_l_components = stored_eta_l_components;
            s_component_fields = stored_s_component_fields;
            return;
        end

        eta_l_components = reshape(eta_sum, [size(eta_sum), 1]);
        s_component_fields = reshape(s_field, [size(s_field), 1]);
        if ~isfield(model, "g_sigma_operator") || isempty(model.g_sigma_operator) || ...
                ~isfield(model.g_sigma_operator, "kernel")
            return;
        end
        if isempty(shock_region_masks)
            eta_l_components = zeros([size(eta_sum), 0]);
            s_component_fields = zeros([size(s_field), 0]);
            return;
        end

        invalid_mask = false(size(eta_sum));
        if isfield(model, "inside_airfoil") && isequal(size(model.inside_airfoil), size(eta_sum))
            invalid_mask = model.inside_airfoil;
        end
        if nargin < 6 || isempty(shock_sector_defs)
            shock_sector_defs = sectors([]);
        end
        bridge_context = makeEtaSurfaceBridgeContext(shock_sector_defs, Yq);
        [eta_prime_components, s_component_fields] = buildEtaPrimeComponents( ...
            s_field, invalid_mask, model.g_sigma_operator, shock_region_masks, shock_side_masks, ...
            etaNormalizationFromModel(model), bridge_context, [], model.dx, ...
            etaNormalizationOptionsFromModel(model));
        eta_l_components = partitionEtaPrimeComponents(eta_prime_components);
    end

    function [eta_l_components, s_component_fields] = storedSnapshotEtaLComponents( ...
            i_snap, s_field, shock_region_masks, shock_side_masks, ...
            shock_sector_defs, shock_sector_indices)
        eta_l_components = [];
        s_component_fields = [];
        if ~isfield(train_data, "eta_l_train") || isempty(train_data.eta_l_train)
            return;
        end
        if isempty(shock_sector_indices)
            eta_l_components = zeros([size(s_field), 0]);
            s_component_fields = zeros([size(s_field), 0]);
            return;
        end

        eta_l_components = zeros([size(s_field), numel(shock_sector_indices)]);
        s_component_fields = visualizationShockSComponents( ...
            s_field, shock_region_masks, shock_side_masks, shock_sector_defs);
        if isempty(s_component_fields)
            s_component_fields = zeros([size(s_field), numel(shock_sector_indices)]);
        end
        for k = 1:numel(shock_sector_indices)
            sector_idx = shock_sector_indices(k);
            if sector_idx < 1 || sector_idx > size(train_data.eta_l_train, 3)
                continue;
            end
            eta_l = reshape(double(train_data.eta_l_train(i_snap, :, sector_idx)), size(s_field));
            eta_l(~isfinite(eta_l) | eta_l < 0) = 0;
            eta_l_components(:, :, k) = eta_l;
        end

        if ~any(eta_l_components(:) > 0)
            eta_l_components = [];
            s_component_fields = [];
        end
    end

    function s_component_fields = visualizationShockSComponents( ...
            s_field, shock_region_masks, shock_side_masks, shock_sector_defs)
        s_component_fields = [];
        if isempty(shock_region_masks)
            return;
        end
        invalid_mask = false(size(s_field));
        if isfield(model, "inside_airfoil") && isequal(size(model.inside_airfoil), size(s_field))
            invalid_mask = model.inside_airfoil;
        end
        bridge_context = makeEtaSurfaceBridgeContext(shock_sector_defs, Yq);
        s_component_fields = buildBridgedShockSComponents( ...
            s_field, invalid_mask, shock_region_masks, shock_side_masks, bridge_context);
    end

    function shock_sector_defs = activeSectorDefinitions(shock_sector_indices)
        shock_sector_defs = sectors([]);
        if isempty(shock_sector_indices)
            return;
        end
        shock_sector_indices = shock_sector_indices( ...
            shock_sector_indices >= 1 & shock_sector_indices <= numel(sectors));
        shock_sector_defs = sectors(shock_sector_indices);
    end

    function ray = populateXLineCoordinates(ray, line_center)
        y_values = Yq(1, :);
        [~, idx] = min(abs(y_values - line_center(2)));
        x_line = Xq(:, idx)';
        y_line = Yq(:, idx)';

        [x_line, order] = sort(x_line(:));
        y_line = y_line(:);
        y_line = y_line(order);
        ray.line_index = idx;
        ray.x0 = line_center(1);
        ray.y0 = mean(y_line, "omitnan");
        ray.t = (x_line - ray.x0)';
        ray.x = x_line';
        ray.y = y_line';
        ray.order = order;
    end

    function [p_ray, p_tilde_ray, eta_ray] = extractXGridLine( ...
            p, p_tilde, eta, ray)
        p_ray = p(:, ray.line_index)';
        p_tilde_ray = p_tilde(:, ray.line_index)';
        eta_ray = eta(:, ray.line_index)';
        p_ray = p_ray(ray.order);
        p_tilde_ray = p_tilde_ray(ray.order);
        eta_ray = eta_ray(ray.order);
    end

    function support = etaLocalSupportOnSlice(ray, eta_l_components, eta_support_tol)
        eta_line_components = etaLComponentsOnRay(ray, eta_l_components);
        active = any(isfinite(eta_line_components) & eta_line_components > eta_support_tol, 2)';
        if ~any(active)
            [~, i_center] = min(abs(ray.t));
            active(i_center) = true;
        end

        edges = diff([false, active, false]);
        starts = find(edges == 1);
        stops = find(edges == -1) - 1;
        centers = 0.5 * (ray.x(starts) + ray.x(stops));
        [~, i_component] = min(abs(centers - ray.x0));
        i_left = starts(i_component);
        i_right = stops(i_component);
        n_support = i_right - i_left + 1;

        support = struct();
        support.mask = false(size(ray.t));
        support.mask(i_left:i_right) = true;
        support.center_idx = round(0.5 * (i_left + i_right));
        support.i_left = i_left;
        support.i_right = i_right;
        support.n_support = n_support;
    end

    function eta_line_components = etaLComponentsOnRay(ray, eta_l_components)
        eta_line_components = squeeze(eta_l_components(:, ray.line_index, :));
        if isvector(eta_line_components)
            eta_line_components = reshape(eta_line_components, [], size(eta_l_components, 3));
        end
        eta_line_components = eta_line_components(ray.order, :);
    end

    function p_star_l_ray_components = pStarLComponentsOnRay(i_snap, shock_sector_indices, ray)
        p_star_l_ray_components = zeros(numel(ray.t), 0);
        if ~isfield(train_data, "p_star_l_train") || isempty(train_data.p_star_l_train) || ...
                i_snap > size(train_data.p_star_l_train, 1) || isempty(shock_sector_indices)
            return;
        end

        if ismatrix(train_data.p_star_l_train)
            p_star_l = reshape(double(train_data.p_star_l_train(i_snap, :)), size(Xq));
            p_star_l(~isfinite(p_star_l)) = 0;
            line_values = p_star_l(:, ray.line_index);
            p_star_l_ray_components = line_values(ray.order);
            return;
        end

        component_values = zeros(numel(ray.t), numel(shock_sector_indices));
        n_components = 0;
        for k = 1:numel(shock_sector_indices)
            sector_idx = shock_sector_indices(k);
            if sector_idx < 1 || sector_idx > size(train_data.p_star_l_train, 3)
                continue;
            end
            p_star_l = reshape(double(train_data.p_star_l_train(i_snap, :, sector_idx)), size(Xq));
            p_star_l(~isfinite(p_star_l)) = 0;
            line_values = p_star_l(:, ray.line_index);
            n_components = n_components + 1;
            component_values(:, n_components) = line_values(ray.order);
        end

        p_star_l_ray_components = component_values(:, 1:n_components);
    end

    function [q_ray, cdf_component_ray] = cdfBookkeepingProfilesOnRay( ...
            ray, p_ray, dp_dx_ray, eta_line_components, model_for_mode)
        q_ray = NaN(size(p_ray));
        cdf_component_ray = NaN(size(p_ray));

        eta_support_tol = etaSupportToleranceFromModel(model_for_mode);
        cdf_integration_domain = "local_support";
        if isfield(model_for_mode, "cdf_integration_domain")
            cdf_integration_domain = sanitizeCDFIntegrationDomain( ...
                model_for_mode.cdf_integration_domain);
        end

        switch cdf_integration_domain
            case "full_domain_left_anchor"
                ranges = [1, numel(ray.t)];
            otherwise
                support_mask = any(eta_line_components > eta_support_tol, 2);
                [starts, stops] = contiguousTrueRuns(support_mask);
                ranges = [starts(:), stops(:)];
        end

        for range_idx = 1:size(ranges, 1)
            i_left = ranges(range_idx, 1);
            i_right = ranges(range_idx, 2);
            if i_right <= i_left
                continue;
            end

            idx = i_left:i_right;
            x_seg = ray.t(idx)';
            dp_seg = dp_dx_ray(idx)';
            eta_seg_components = eta_line_components(idx, :);
            smoothing_weight_seg = cdfRawGradientSuppressionWeight(eta_seg_components);

            q_seg = p_ray(i_left) + cumtrapz(x_seg, (1 - smoothing_weight_seg) .* dp_seg);
            cdf_component_seg = zeros(size(q_seg));
            for shock_idx = 1:size(eta_seg_components, 2)
                eta_pdf_weight = etaPdfWeight(eta_seg_components(:, shock_idx));
                eta_mass = trapezoidIntegral1D(x_seg, eta_pdf_weight);
                if ~(isfinite(eta_mass) && eta_mass > eps)
                    continue;
                end

                f_eta_seg = eta_pdf_weight / eta_mass;
                delta_p_eta = trapezoidIntegral1D(x_seg, dp_seg .* eta_pdf_weight);
                F_eta_seg = cumtrapz(x_seg, f_eta_seg);
                cdf_component_seg = cdf_component_seg + delta_p_eta * F_eta_seg;
            end

            q_ray(idx) = q_seg;
            cdf_component_ray(idx) = cdf_component_seg;
        end
    end

    function support = integrationSupportOnSlice(ray, eta_l_components, model_for_mode)
        cdf_integration_domain = "local_support";
        eta_support_tol = etaSupportToleranceFromModel(model_for_mode);
        if nargin >= 3 && isfield(model_for_mode, "cdf_integration_domain")
            cdf_integration_domain = sanitizeCDFIntegrationDomain( ...
                model_for_mode.cdf_integration_domain);
        end

        switch cdf_integration_domain
            case "full_domain_left_anchor"
                support = struct();
                support.mask = true(size(ray.t));
                support.center_idx = round(0.5 * numel(ray.t));
                support.i_left = 1;
                support.i_right = numel(ray.t);
                support.n_support = numel(ray.t);
                support.mode = cdf_integration_domain;
            otherwise
                support = etaLocalSupportOnSlice(ray, eta_l_components, eta_support_tol);
                support.mode = cdf_integration_domain;
        end
    end

    function flat_points = integrationEndpointPoints(ray, support)
        flat_points = struct();
        flat_points.left_idx = support.i_left;
        flat_points.right_idx = support.i_right;
        flat_points.left_t = ray.t(flat_points.left_idx);
        flat_points.right_t = ray.t(flat_points.right_idx);
        if isfield(support, "mode")
            flat_points.mode = support.mode;
        else
            flat_points.mode = "local_support";
        end
    end

end
