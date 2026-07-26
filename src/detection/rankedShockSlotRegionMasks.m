function slot_region_masks = rankedShockSlotRegionMasks(s_field, region_mask, threshold, max_components)
    slot_region_masks = {};
    if max_components < 1
        return;
    end

    core_masks = rankedShockComponentMasks(s_field, region_mask, threshold, max_components);
    if isempty(core_masks)
        return;
    end

    % With one slot, a detected sector owns the whole sector mask so
    % low-amplitude s tails still contribute to the aligned shock support.
    if max_components == 1
        slot_region_masks = {logical(region_mask)};
        return;
    end

    support_mask = isfinite(s_field) & s_field > 0 & logical(region_mask);
    if ~any(support_mask(:))
        slot_region_masks = core_masks;
        return;
    end

    n_slots = numel(core_masks);
    centroids = zeros(n_slots, 2);
    for k = 1:n_slots
        [rr, cc] = find(core_masks{k});
        centroids(k, :) = [mean(rr), mean(cc)];
    end

    [support_rows, support_cols] = find(support_mask);
    distance2 = zeros(numel(support_rows), n_slots);
    for k = 1:n_slots
        distance2(:, k) = (support_rows - centroids(k, 1)).^2 + ...
            (support_cols - centroids(k, 2)).^2;
    end
    [~, owner] = min(distance2, [], 2);

    slot_region_masks = cell(1, n_slots);
    for k = 1:n_slots
        slot_mask = false(size(region_mask));
        owned_idx = sub2ind(size(region_mask), support_rows(owner == k), support_cols(owner == k));
        slot_mask(owned_idx) = true;
        slot_mask = slot_mask | core_masks{k};
        slot_region_masks{k} = slot_mask;
    end
end
