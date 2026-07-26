function limits = dataSliderRange(primary_values, secondary_values)
    values = [primary_values(:); secondary_values(:)];
    values = values(isfinite(values));
    if isempty(values)
        limits = [0, 1];
        return;
    end
    limits = [min(values), max(values)];
    if limits(2) <= limits(1)
        limits = limits + [-0.5, 0.5];
    end
end
