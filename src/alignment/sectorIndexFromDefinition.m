function sector_idx = sectorIndexFromDefinition(sector_def)
    sector_idx = 1;
    if isstruct(sector_def) && isfield(sector_def, "sector_index") && ...
            ~isempty(sector_def.sector_index)
        sector_idx = sector_def.sector_index;
    end
    sector_idx = round(double(sector_idx));
end
