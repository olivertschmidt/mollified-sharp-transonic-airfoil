function values = sanitizeOptionalPositiveVector(values, name, max_count)
    name = char(string(name));
    if isempty(values)
        values = [];
        return;
    end
    values = double(values(:));
    if ~(isscalar(values) || numel(values) == max_count) || ...
            any(~isfinite(values) | values <= 0)
        error("%s must be empty, scalar, or a %d-entry positive finite vector.", name, max_count);
    end
    if isscalar(values)
        values = repmat(values, max_count, 1);
    end
end
