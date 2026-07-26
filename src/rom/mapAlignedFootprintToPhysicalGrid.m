function physical_weight = mapAlignedFootprintToPhysicalGrid(aligned_weight, sector_model, transform, Xq, Yq)
    % Map the sector's aligned local-domain footprint to the physical grid.
    physical_weight = evaluateAlignedFieldOnPhysicalGrid( ...
        aligned_weight, sector_model, transform, Xq, Yq);
    physical_weight(~isfinite(physical_weight) | physical_weight < 0) = 0;
    physical_weight = applyAirfoilSideClip(physical_weight, sector_model, Yq);
end
