function s_field = pressureGradientShockIndicator(p_field, model)
    p_work = applyAirfoilInteriorFieldMode( ...
        p_field, model.inside_airfoil, airfoilInteriorFieldModeFromModel(model));
    dx = gridSpacingFromModel(model, "x");
    dy = gridSpacingFromModel(model, "y");
    [dp_dy, dp_dx] = gradient(p_work, dy, dx);
    s_field = hypot(dp_dx, dp_dy);
    s_field(~isfinite(s_field)) = 0;
end
