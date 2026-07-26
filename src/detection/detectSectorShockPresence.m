function [s_train, sector_defs, has_shock_sector, integral_rejection_count] = detectSectorShockPresence( ...
    s_train, Xq, inside_airfoil, sector_defs, has_shock_s_threshold, ...
    has_shock_s_integral_threshold, dx, dy)

    n_train = size(s_train, 1);
    n_sectors = numel(sector_defs);
    has_shock_sector = false(n_train, n_sectors);
    integral_rejection_count = 0;
    if nargin < 6 || isempty(has_shock_s_integral_threshold)
        has_shock_s_integral_threshold = 0;
    end
    has_shock_s_integral_threshold = sanitizeOptionalNonnegativeScalar( ...
        has_shock_s_integral_threshold, "has_shock_s_integral_threshold");
    if isempty(has_shock_s_integral_threshold)
        has_shock_s_integral_threshold = 0;
    end
    if nargin < 8 || isempty(dx) || isempty(dy) || ...
            ~(isscalar(dx) && isscalar(dy) && isfinite(dx) && isfinite(dy))
        cell_area = 1;
    else
        cell_area = abs(double(dx) * double(dy));
    end
    for sector_idx = 1:n_sectors
        sector_defs(sector_idx).sample_region_masks = false([size(Xq), n_train]);
    end

    base_names = string({sector_defs.base_name});
    unique_base_names = unique(base_names, "stable");
    for i = 1:n_train
        s_i = reshape(double(s_train(i, :)), size(Xq));
        for base_idx = 1:numel(unique_base_names)
            slot_indices = find(base_names == unique_base_names(base_idx));
            if isempty(slot_indices)
                continue;
            end

            base_mask = sector_defs(slot_indices(1)).mask & ~inside_airfoil;
            if has_shock_s_integral_threshold > 0
                finite_base_mask = base_mask & isfinite(s_i);
                sector_s_integral = cell_area * sum(s_i(finite_base_mask), "all", "omitnan");
                if ~(isfinite(sector_s_integral) && ...
                        sector_s_integral >= has_shock_s_integral_threshold)
                    if any(s_i(finite_base_mask) > has_shock_s_threshold, "all")
                        integral_rejection_count = integral_rejection_count + 1;
                    end
                    s_i(base_mask) = 0;
                    continue;
                end
            end

            component_masks = rankedShockSlotRegionMasks( ...
                s_i, base_mask, has_shock_s_threshold, numel(slot_indices));
            for slot_idx = 1:min(numel(slot_indices), numel(component_masks))
                sector_idx = slot_indices(slot_idx);
                sector_defs(sector_idx).sample_region_masks(:, :, i) = component_masks{slot_idx};
                has_shock_sector(i, sector_idx) = true;
            end
        end
        s_train(i, :) = single(s_i(:)');
    end
end
