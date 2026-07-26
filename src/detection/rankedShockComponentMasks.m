function component_masks = rankedShockComponentMasks(s_field, region_mask, threshold, max_components)
    component_masks = {};
    if max_components < 1
        return;
    end

    active_mask = isfinite(s_field) & s_field > threshold & logical(region_mask);
    if ~any(active_mask(:))
        return;
    end

    pixel_idx_list = connectedComponentPixelIdxList(active_mask);
    if isempty(pixel_idx_list)
        return;
    end

    n_components = numel(pixel_idx_list);
    mass = zeros(n_components, 1);
    peak = zeros(n_components, 1);
    for k = 1:n_components
        values = s_field(pixel_idx_list{k});
        mass(k) = sum(values, "omitnan");
        peak(k) = max(values, [], "all", "omitnan");
    end

    [~, order] = sortrows([-mass, -peak]);
    n_keep = min(max_components, numel(order));
    component_masks = cell(1, n_keep);
    for k = 1:n_keep
        component_mask = false(size(active_mask));
        component_mask(pixel_idx_list{order(k)}) = true;
        component_masks{k} = component_mask;
    end
end
