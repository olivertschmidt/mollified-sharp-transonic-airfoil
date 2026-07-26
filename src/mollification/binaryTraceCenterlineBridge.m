function s_shock = binaryTraceCenterlineBridge( ...
        s_shock, s_source, invalid_mask, shock_region_mask, shock_side_mask, ...
        y_values, source_candidates, sector_name)

    source_mask = shock_region_mask & shock_side_mask & ~invalid_mask & s_source > 0 & ...
        repmat(bridgeSourceSideMask(y_values, sector_name), size(s_source, 1), 1);
    if ~any(source_mask(:))
        source_mask = shock_region_mask & shock_side_mask & s_source > 0 & ...
            repmat(bridgeSourceSideMask(y_values, sector_name), size(s_source, 1), 1);
    end
    source_columns = intersect(find(any(source_mask, 1)), source_candidates);
    if isempty(source_columns)
        return;
    end

    [~, nearest_idx] = min(abs(y_values(source_columns)));
    source_col = source_columns(nearest_idx);
    source_rows = find(source_mask(:, source_col));
    if isempty(source_rows)
        return;
    end
    [~, peak_idx] = max(s_source(source_rows, source_col));
    source_row = source_rows(peak_idx);
    source_value = max(s_source(source_row, source_col), 1);

    bridge_columns = find(centerlineBridgeDomainFromColumns( ...
        y_values, source_col, sector_name));
    for col = bridge_columns(:)'
        target_mask = shock_region_mask(:, col) & shock_side_mask(:, col);
        if ~any(target_mask) || any(isfinite(s_source(target_mask, col)) & s_source(target_mask, col) > 0)
            continue;
        end
        target_rows = find(target_mask);
        [~, target_idx] = min(abs(target_rows - source_row));
        target_row = target_rows(target_idx);
        s_shock(target_row, col) = max(s_shock(target_row, col), source_value);
    end
end
