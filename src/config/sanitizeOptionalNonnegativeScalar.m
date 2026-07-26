function value = sanitizeOptionalNonnegativeScalar(value, name)
    name = char(string(name));
    if isempty(value)
        value = [];
        return;
    end
    value = double(value);
    if ~(isscalar(value) && isfinite(value) && value >= 0)
        error("%s must be empty or a finite nonnegative scalar.", name);
    end
end
