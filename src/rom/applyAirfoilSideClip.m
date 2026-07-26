function field = applyAirfoilSideClip(field, sector_model, Yq)
    if isfield(sector_model, "base_sector_name") && strlength(string(sector_model.base_sector_name)) > 0
        sector_name = string(sector_model.base_sector_name);
    else
        sector_name = string(sector_model.sector_name);
    end
    if sector_name == "upper_airfoil"
        field(Yq < 0) = 0;
    elseif sector_name == "lower_airfoil"
        field(Yq > 0) = 0;
    end
end
