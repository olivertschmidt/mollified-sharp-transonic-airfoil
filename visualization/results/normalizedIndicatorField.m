function s_field = normalizedIndicatorField(s_field, ~)
    s_field(~isfinite(s_field) | s_field < 0) = 0;
    s_field = normalizeFieldToUnitMaximum(s_field);
end
