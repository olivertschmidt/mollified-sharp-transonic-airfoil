function field_filled = fillInvalidRegionNearest(field, invalid_mask)
    fill_mask = logical(invalid_mask);
    source_mask = ~fill_mask & isfinite(field);
    field_filled = fillMaskFromNearestSource(field, fill_mask, source_mask);
end
