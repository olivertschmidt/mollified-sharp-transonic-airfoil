function [x_wall_profile, y_wall_profile, p_ref_wall, p_pred_wall, p_tilde_wall] = airfoilPressureProfiles(model, reference_p, predicted_p, predicted_p_tilde)
    [x_wall, y_wall] = closedAirfoilWallCoordinates(model);
    if numel(x_wall) < 2
        x_wall_profile = zeros(0, 1);
        y_wall_profile = zeros(0, 1);
        p_ref_wall = zeros(0, 1);
        p_pred_wall = zeros(0, 1);
        p_tilde_wall = zeros(0, 1);
        return;
    end

    n_profile = max(400, 2 * numel(x_wall));
    [x_sample, y_sample] = resampleClosedAirfoilByArcLength(x_wall, y_wall, n_profile);
    x_wall_profile = x_sample;
    y_wall_profile = y_sample;

    x_grid = model.Xq(:, 1);
    y_grid = model.Yq(1, :)';
    reference_filled = fillInvalidRegionNearest(reference_p, model.inside_airfoil);
    predicted_filled = fillInvalidRegionNearest(predicted_p, model.inside_airfoil);
    p_tilde_filled = fillInvalidRegionNearest(predicted_p_tilde, model.inside_airfoil);
    F_ref = griddedInterpolant({x_grid, y_grid}, reference_filled, "linear", "nearest");
    F_pred = griddedInterpolant({x_grid, y_grid}, predicted_filled, "linear", "nearest");
    F_tilde = griddedInterpolant({x_grid, y_grid}, p_tilde_filled, "linear", "nearest");
    p_ref_wall = F_ref(x_sample, y_sample);
    p_pred_wall = F_pred(x_sample, y_sample);
    p_tilde_wall = F_tilde(x_sample, y_sample);
    valid = isfinite(x_wall_profile) & isfinite(y_wall_profile) & ...
        isfinite(p_ref_wall) & isfinite(p_pred_wall) & isfinite(p_tilde_wall);
    x_wall_profile = x_wall_profile(valid);
    y_wall_profile = y_wall_profile(valid);
    p_ref_wall = p_ref_wall(valid);
    p_pred_wall = p_pred_wall(valid);
    p_tilde_wall = p_tilde_wall(valid);
end
