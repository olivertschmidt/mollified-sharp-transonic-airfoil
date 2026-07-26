function label = sectorDisplayLabel(model, sector_idx)
    base_name = "";
    sector_idx_value = NaN;
    if isscalar(sector_idx) && isfinite(sector_idx)
        sector_idx_value = round(double(sector_idx));
    end
    if isstruct(model) && isfield(model, "sector_models") && isfinite(sector_idx_value) && ...
            sector_idx_value >= 1 && sector_idx_value <= numel(model.sector_models)
        sector_model = model.sector_models{sector_idx_value};
        if isstruct(sector_model)
            if isfield(sector_model, "base_sector_name") && strlength(string(sector_model.base_sector_name)) > 0
                base_name = string(sector_model.base_sector_name);
            elseif isfield(sector_model, "sector_name") && strlength(string(sector_model.sector_name)) > 0
                base_name = string(sector_model.sector_name);
            end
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
            if isfinite(sector_idx_value)
                label = sprintf("$%d$", max(0, sector_idx_value - 1));
            else
                label = "$?$";
            end
    end
end
