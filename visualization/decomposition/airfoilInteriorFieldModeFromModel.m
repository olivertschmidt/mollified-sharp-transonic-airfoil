function mode = airfoilInteriorFieldModeFromModel(model)
    mode = "nearest";
    if nargin >= 1 && isfield(model, "airfoil_interior_field_mode")
        mode = model.airfoil_interior_field_mode;
    end
    mode = sanitizeAirfoilInteriorFieldMode(mode);
end
