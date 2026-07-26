function region_mask = sectorRegionMaskForSample(sector_def, sample_idx, fallback_mask)
    region_mask = fallback_mask;
    if isfield(sector_def, "sample_region_masks") && ...
            ~isempty(sector_def.sample_region_masks) && ...
            ndims(sector_def.sample_region_masks) == 3 && ...
            size(sector_def.sample_region_masks, 3) >= sample_idx
        sample_mask = sector_def.sample_region_masks(:, :, sample_idx);
        if isequal(size(sample_mask), size(fallback_mask))
            region_mask = sample_mask;
        end
    end
    region_mask = logical(region_mask);
end

% Five sectors cover upstream, upper airfoil, lower airfoil, downstream
% upper, downstream lower. Sectors are used only at detection/alignment time;
% reconstructed shocks are free to overlap.
