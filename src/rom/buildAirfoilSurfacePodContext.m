function context = buildAirfoilSurfacePodContext(Xq, Yq, inside_airfoil, x_airfoil, y_airfoil)
    [x_wall, y_wall] = closedAirfoilCoordinatesFromArrays(x_airfoil, y_airfoil);
    if numel(x_wall) < 2
        error("Cannot build airfoil-surface POD context: airfoil wall coordinates are empty.");
    end
    n_profile = max(400, 2 * numel(x_wall));
    [x_sample, y_sample] = resampleClosedAirfoilByArcLength(x_wall, y_wall, n_profile);
    context = struct();
    context.x_grid = Xq(:, 1);
    context.y_grid = Yq(1, :)';
    context.inside_airfoil = logical(inside_airfoil);
    context.x_sample = x_sample(:)';
    context.y_sample = y_sample(:)';
end
