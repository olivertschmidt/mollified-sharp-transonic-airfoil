function eta_shock = normalizeSmoothedIndicatorByWallProfile( ...
        s_sigma_shock, shock_region_mask, shock_side_mask, shock_idx, context)

    eta_shock = normalizeSmoothedIndicator(s_sigma_shock, "global_peak");
    if isempty(context) || ~isstruct(context) || ...
            ~isfield(context, "sector_defs") || isempty(context.sector_defs) || ...
            shock_idx > numel(context.sector_defs)
        return;
    end
    sector_def = context.sector_defs(shock_idx);
    if ~sectorEtaSurfaceBridgeEnabled(sector_def)
        return;
    end
    sector_name = sectorBaseNameFromDefinition(sector_def);
    if sector_name ~= "upper_airfoil" && sector_name ~= "lower_airfoil"
        return;
    end
    if ~isfield(context, "y_values") || isempty(context.y_values) || ...
            numel(context.y_values) ~= size(s_sigma_shock, 2)
        return;
    end

    y_values = context.y_values(:)';
    active_mask = shock_region_mask & shock_side_mask & s_sigma_shock > 0;
    if sector_name == "upper_airfoil"
        side_columns = find(y_values >= 0);
    else
        side_columns = find(y_values <= 0);
    end
    active_columns = intersect(find(any(active_mask, 1)), side_columns);
    if isempty(active_columns)
        return;
    end
    [~, nearest_idx] = min(abs(y_values(active_columns)));
    wall_col = active_columns(nearest_idx);
    wall_profile = s_sigma_shock(:, wall_col);
    wall_profile(~isfinite(wall_profile) | wall_profile < 0) = 0;
    wall_peak = max(wall_profile, [], "all", "omitnan");
    if ~(isfinite(wall_peak) && wall_peak > 0)
        return;
    end

    eta_shock = min(s_sigma_shock / wall_peak, 1);
    eta_shock(~isfinite(eta_shock) | eta_shock < 0) = 0;
end
