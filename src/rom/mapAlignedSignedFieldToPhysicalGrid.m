function physical_field = mapAlignedSignedFieldToPhysicalGrid(aligned_field, sector_model, transform, Xq, Yq)
    physical_field = evaluateAlignedFieldOnPhysicalGrid( ...
        aligned_field, sector_model, transform, Xq, Yq);
    physical_field(~isfinite(physical_field)) = 0;
    physical_field = applyAirfoilSideClip(physical_field, sector_model, Yq);
end
