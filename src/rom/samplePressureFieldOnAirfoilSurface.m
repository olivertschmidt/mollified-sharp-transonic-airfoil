function p_wall = samplePressureFieldOnAirfoilSurface(field, context)
    field = double(field);
    field(~isfinite(field)) = 0;
    field_filled = fillInvalidRegionNearest(field, context.inside_airfoil);
    F = griddedInterpolant({context.x_grid, context.y_grid}, ...
        field_filled, "linear", "nearest");
    p_wall = F(context.x_sample, context.y_sample);
    p_wall = p_wall(:)';
    p_wall(~isfinite(p_wall)) = 0;
end
