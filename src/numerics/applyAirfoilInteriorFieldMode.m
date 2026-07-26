function field_out = applyAirfoilInteriorFieldMode(field, invalid_mask, mode)
    mode = sanitizeAirfoilInteriorFieldMode(mode);
    field_out = field;
    switch mode
        case "nearest"
            field_out = fillInvalidRegionNearest(field_out, invalid_mask);
        case {"linear", "natural", "cubic", "v4"}
            field_out = fillInvalidRegionInterpolated(field_out, invalid_mask, mode);
        case "zero"
            field_out(~isfinite(field_out)) = 0;
            field_out(logical(invalid_mask)) = 0;
    end
end
