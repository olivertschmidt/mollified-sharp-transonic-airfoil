function sector_name = sectorBaseNameFromDefinition(sector_def)
    if isfield(sector_def, "base_name") && strlength(string(sector_def.base_name)) > 0
        sector_name = string(sector_def.base_name);
    else
        sector_name = string(sector_def.name);
    end
end
