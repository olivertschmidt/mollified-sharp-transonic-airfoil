function y_sign = shockSectorOutwardYSign(sector_def, centroid_y)
    if isstruct(sector_def) && isfield(sector_def, "base_name") && strlength(string(sector_def.base_name)) > 0
        sector_name = string(sector_def.base_name);
    elseif isstruct(sector_def) && isfield(sector_def, "base_sector_name") && strlength(string(sector_def.base_sector_name)) > 0
        sector_name = string(sector_def.base_sector_name);
    elseif isstruct(sector_def) && isfield(sector_def, "sector_name")
        sector_name = string(sector_def.sector_name);
    elseif isstruct(sector_def) && isfield(sector_def, "name")
        sector_name = string(sector_def.name);
    else
        sector_name = string(sector_def);
    end
    sector_name = lower(sector_name);

    if contains(sector_name, "lower")
        y_sign = -1;
    elseif contains(sector_name, "upper")
        y_sign = 1;
    elseif nargin >= 2 && isfinite(centroid_y)
        if centroid_y < 0
            y_sign = -1;
        else
            y_sign = 1;
        end
    else
        y_sign = NaN;
    end
end

% Returns PCA candidate axes sorted by variance. A downstream physical
% assignment rule may map these candidates to tangent/normal axes without
% preserving the covariance-eigenvalue ordering.
