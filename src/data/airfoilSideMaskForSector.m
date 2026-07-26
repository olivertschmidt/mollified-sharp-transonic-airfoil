function side_mask = airfoilSideMaskForSector(sector_def, Yq)
    side_mask = true(size(Yq));
    if isfield(sector_def, "base_name") && strlength(string(sector_def.base_name)) > 0
        sector_name = string(sector_def.base_name);
    else
        sector_name = string(sector_def.name);
    end
    if sector_name == "upper_airfoil"
        side_mask = Yq >= 0;
    elseif sector_name == "lower_airfoil"
        side_mask = Yq <= 0;
    end
end
