function field = normalizeFieldToUnitMaximum(field)
    values = field(isfinite(field));
    if isempty(values)
        return;
    end
    max_value = max(values, [], "all");
    if isfinite(max_value) && max_value > 0
        field = field / max_value;
    end
end
