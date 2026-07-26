function s_components = buildBridgedShockSComponents( ...
        s, invalid_mask, shock_region_masks, shock_side_masks, eta_surface_bridge_context)

    if nargin < 4 || isempty(shock_side_masks)
        shock_side_masks = true(size(shock_region_masks));
    end
    if nargin < 5
        eta_surface_bridge_context = [];
    end

    shock_region_masks = logical(shock_region_masks);
    if ismatrix(shock_region_masks)
        shock_region_masks = reshape(shock_region_masks, [size(invalid_mask), 1]);
    end
    shock_side_masks = logical(shock_side_masks);
    if ismatrix(shock_side_masks)
        shock_side_masks = reshape(shock_side_masks, [size(invalid_mask), 1]);
    end

    s_work = s;
    s_work(~isfinite(s_work) | s_work < 0) = 0;

    n_shocks = size(shock_region_masks, 3);
    s_components = zeros([size(s), n_shocks]);
    for shock_idx = 1:n_shocks
        shock_region_mask = shock_region_masks(:, :, shock_idx);
        shock_side_mask = shock_side_masks(:, :, min(shock_idx, size(shock_side_masks, 3)));
        if ~any(shock_region_mask(:))
            continue;
        end

        s_shock = s_work;
        s_shock(~shock_region_mask) = 0;
        s_source = s;
        s_source(~isfinite(s_source) | s_source < 0) = 0;
        s_source(~shock_region_mask) = 0;
        s_shock = nearestNeighborCenterlineBridge( ...
            s_shock, s_source, invalid_mask, shock_region_mask, shock_side_mask, shock_idx, ...
            eta_surface_bridge_context);
        s_components(:, :, shock_idx) = s_shock;
    end
end
