function features = shockFeaturesFromPressureField(model, p_field, mach)
    s_field = pressureGradientShockIndicator(p_field, model);
    s_field = normalizedIndicatorField(s_field, model.inside_airfoil);

    n_sectors = numel(model.sector_models);
    features = struct();
    features.sector_index = (1:n_sectors)';
    features.sector_name = strings(n_sectors, 1);
    features.active = false(n_sectors, 1);
    features.x_star = NaN(n_sectors, 1);
    features.y_star = NaN(n_sectors, 1);
    features.s_integral = NaN(n_sectors, 1);
    features.delta_p = NaN(n_sectors, 1);
    features.delta_cp = NaN(n_sectors, 1);

    threshold = shockFeatureThresholdFromModel(model);
    integral_threshold = shockFeatureIntegralThresholdFromModel(model);
    for sector_idx = 1:n_sectors
        sector_model = model.sector_models{sector_idx};
        features.sector_name(sector_idx) = string(sector_model.display_name);
        sector_mask = sector_model.sector_mask & ~model.inside_airfoil;
        if ~any(sector_mask(:))
            continue;
        end

        sector_s = s_field;
        sector_s(~sector_mask) = 0;
        s_integral = sum(sector_s(:), "omitnan") * model.dx * model.dy;
        features.s_integral(sector_idx) = s_integral;
        active = max(sector_s(:), [], "omitnan") >= threshold && ...
            s_integral >= integral_threshold;
        if ~active
            continue;
        end

        weights = max(sector_s - threshold, 0);
        weights(~sector_mask) = 0;
        if ~any(weights(:) > 0)
            weights = sector_s;
        end
        mass = sum(weights(:), "omitnan");
        if ~(isfinite(mass) && mass > 0)
            continue;
        end

        features.active(sector_idx) = true;
        features.x_star(sector_idx) = sum(model.Xq(:) .* weights(:), "omitnan") / mass;
        features.y_star(sector_idx) = sum(model.Yq(:) .* weights(:), "omitnan") / mass;
        [features.delta_p(sector_idx), features.delta_cp(sector_idx)] = ...
            streamwisePressureJumpFeature(model, p_field, weights, sector_mask, mach);
    end
end
