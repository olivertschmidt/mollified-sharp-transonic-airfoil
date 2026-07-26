function s_shock = nearestNeighborCenterlineBridge( ...
        s_shock, s_source, invalid_mask, shock_region_mask, shock_side_mask, shock_idx, context)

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
            numel(context.y_values) ~= size(s_shock, 2)
        return;
    end

    s_source(~isfinite(s_source) | s_source < 0) = 0;
    active_mask = shock_region_mask & shock_side_mask & s_source > 0;
    if ~any(active_mask(:))
        return;
    end
    if nargin < 3 || isempty(invalid_mask)
        invalid_mask = false(size(s_source));
    else
        invalid_mask = logical(invalid_mask);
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

    if isBinaryShockSource(s_source, active_mask)
        s_shock = binaryTraceCenterlineBridge( ...
            s_shock, s_source, invalid_mask, shock_region_mask, shock_side_mask, ...
            y_values, source_candidates, sector_name);
        return;
    end

    bridge_domain = centerlineBridgeDomainFromColumns( ...
        y_values, source_candidates, sector_name);
    bridge_domain = repmat(bridge_domain, size(s_shock, 1), 1);
    source_side_mask = repmat(bridgeSourceSideMask(y_values, sector_name), ...
        size(s_shock, 1), 1);
    fill_mask = shock_region_mask & shock_side_mask & bridge_domain & ...
        ~(isfinite(s_source) & s_source > 0);
    source_mask = active_mask & source_side_mask;
    filled = fillMaskFromNearestSource(s_shock, fill_mask, source_mask);
    s_shock(fill_mask) = max(s_shock(fill_mask), filled(fill_mask));
end
