function [shock_region_masks, shock_side_masks, active_sectors] = detectedShockRegionMasks( ...
    sector_defs, has_shock_sample, grid_size, Yq, sample_idx, invalid_mask)

    if nargin < 6 || isempty(invalid_mask)
        invalid_mask = false(grid_size);
    else
        invalid_mask = logical(invalid_mask);
    end

    has_shock_sample = logical(has_shock_sample(:));
    active_sectors = find(has_shock_sample(1:min(numel(sector_defs), numel(has_shock_sample))));
    shock_region_masks = false([grid_size, numel(active_sectors)]);
    shock_side_masks = true([grid_size, numel(active_sectors)]);
    if isempty(active_sectors)
        return;
    end

    for k = 1:numel(active_sectors)
        sector_idx = active_sectors(k);
        region_mask = sectorRegionMaskForSample( ...
            sector_defs(sector_idx), sample_idx, sector_defs(sector_idx).mask);
        region_mask = region_mask | (sector_defs(sector_idx).mask & invalid_mask);
        shock_region_masks(:, :, k) = region_mask;
        shock_side_masks(:, :, k) = airfoilSideMaskForSector(sector_defs(sector_idx), Yq);
    end
end
