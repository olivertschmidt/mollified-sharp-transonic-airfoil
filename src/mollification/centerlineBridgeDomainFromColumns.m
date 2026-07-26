function bridge_domain = centerlineBridgeDomainFromColumns(y_values, source_candidates, sector_name)
    bridge_domain = false(1, numel(y_values));
    if isempty(source_candidates)
        return;
    end
    [~, nearest_idx] = min(abs(y_values(source_candidates)));
    y_source = y_values(source_candidates(nearest_idx));
    if sector_name == "upper_airfoil"
        bridge_domain = y_values >= 0 & y_values <= y_source;
    else
        bridge_domain = y_values <= 0 & y_values >= y_source;
    end
end
