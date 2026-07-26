function label = sectorModelDisplayLabel(sector_model)
    base_name = "";
    if isstruct(sector_model)
        if isfield(sector_model, "base_sector_name") && strlength(string(sector_model.base_sector_name)) > 0
            base_name = string(sector_model.base_sector_name);
        elseif isfield(sector_model, "sector_name") && strlength(string(sector_model.sector_name)) > 0
            base_name = string(sector_model.sector_name);
        end
    end

    switch base_name
        case "upstream"
            label = "$0$";
        case "upper_airfoil"
            label = "$\mathrm{I}$";
        case "lower_airfoil"
            label = "$\mathrm{II}$";
        case "downstream_upper"
            label = "$\mathrm{III}$";
        case "downstream_lower"
            label = "$\mathrm{IV}$";
        otherwise
            label = "$?$";
    end
end
