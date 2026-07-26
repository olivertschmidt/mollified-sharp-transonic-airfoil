function value = sanitizePositiveScalar(value, name)
    name = char(string(name));
    value = double(value);
    if ~(isscalar(value) && isfinite(value) && value > 0)
        error("%s must be a finite positive scalar.", name);
    end
end
