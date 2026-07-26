function eta_shock = nearestNeighborEtaCenterlineBridge( ...
        eta_shock, shock_region_mask, shock_side_mask, shock_idx, context)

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
            numel(context.y_values) ~= size(eta_shock, 2)
        return;
    end

    eta_shock(~isfinite(eta_shock) | eta_shock < 0) = 0;
    active_mask = shock_region_mask & shock_side_mask & eta_shock > 0;
    if ~any(active_mask(:))
        return;
    end
    y_values = context.y_values(:)';
    active_columns = find(any(active_mask, 1));
    if sector_name == "upper_airfoil"
        side_columns = find(y_values >= 0);
    else
        side_columns = find(y_values <= 0);
    end
    source_candidates = intersect(active_columns, side_columns);
    if isempty(source_candidates)
        return;
    end

    bridge_domain = centerlineBridgeDomainFromColumns( ...
        y_values, source_candidates, sector_name);
    bridge_domain = repmat(bridge_domain, size(eta_shock, 1), 1);
    source_side_mask = repmat(bridgeSourceSideMask(y_values, sector_name), ...
        size(eta_shock, 1), 1);
    fill_mask = shock_region_mask & shock_side_mask & bridge_domain & ...
        ~(isfinite(eta_shock) & eta_shock > 0);
    source_mask = active_mask & source_side_mask;
    filled = fillMaskFromNearestSource(eta_shock, fill_mask, source_mask);
    eta_shock(fill_mask) = max(eta_shock(fill_mask), filled(fill_mask));
    eta_shock = min(max(eta_shock, 0), 1);
end
