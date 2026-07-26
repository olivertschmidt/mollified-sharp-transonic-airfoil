function max_shocks_per_sector = sanitizeMaxShocksPerSector(max_shocks_per_sector, n_sectors)
    max_shocks_per_sector = double(max_shocks_per_sector(:)');
    if isscalar(max_shocks_per_sector)
        max_shocks_per_sector = repmat(max_shocks_per_sector, 1, n_sectors);
    end
    if numel(max_shocks_per_sector) ~= n_sectors
        error("max_shocks_per_sector must be scalar or have one value per base sector.");
    end
    if any(~isfinite(max_shocks_per_sector) | max_shocks_per_sector < 0 | ...
            abs(max_shocks_per_sector - round(max_shocks_per_sector)) > 0)
        error("max_shocks_per_sector entries must be nonnegative integers.");
    end
    max_shocks_per_sector = round(max_shocks_per_sector);
end
