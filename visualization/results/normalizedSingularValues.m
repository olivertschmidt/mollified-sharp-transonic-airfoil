function values = normalizedSingularValues(singular_values)
    values = double(singular_values(:));
    values = values(isfinite(values) & values > 0);
    if isempty(values)
        values = NaN;
        return;
    end
    values = values / values(1);
end
