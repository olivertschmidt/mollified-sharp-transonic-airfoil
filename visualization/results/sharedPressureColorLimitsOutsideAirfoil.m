function limits = sharedPressureColorLimitsOutsideAirfoil(model, fields)
    if ~iscell(fields)
        fields = {fields};
    end

    values = [];
    for k = 1:numel(fields)
        field = fields{k};
        if isempty(field)
            continue;
        end
        valid = isfinite(field) & ~model.inside_airfoil;
        values = [values; field(valid)]; %#ok<AGROW>
    end

    limits = symmetricPressureColorLimits(values);
end
