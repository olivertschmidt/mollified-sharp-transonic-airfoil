function flags = sanitizeLogicalSectorFlags(flags, n_sectors, name)
    numeric_flags = double(flags(:)');
    if isscalar(numeric_flags)
        numeric_flags = repmat(numeric_flags, 1, n_sectors);
    end
    if numel(numeric_flags) ~= n_sectors
        error("%s must be scalar or have one value per base sector.", name);
    end
    if any(~isfinite(numeric_flags) | (numeric_flags ~= 0 & numeric_flags ~= 1))
        error("%s entries must be logical, 0, or 1.", name);
    end
    flags = logical(numeric_flags);
end
