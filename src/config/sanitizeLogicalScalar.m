function value = sanitizeLogicalScalar(value, name)
    name = char(string(name));
    if ~(isscalar(value) && (islogical(value) || isnumeric(value)))
        error("%s must be a scalar logical or numeric value.", name);
    end
    value = logical(value);
end
