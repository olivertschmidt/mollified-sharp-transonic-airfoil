function [x_sample, y_sample] = resampleClosedAirfoilByArcLength(x_wall, y_wall, n_profile)
    ds = hypot(diff(x_wall), diff(y_wall));
    arc = [0; cumsum(ds)];
    keep = [true; diff(arc) > eps];
    arc = arc(keep);
    x_wall = x_wall(keep);
    y_wall = y_wall(keep);
    if numel(arc) < 2
        x_sample = x_wall;
        y_sample = y_wall;
        return;
    end

    surface_coord = linspace(0, arc(end), n_profile)';
    x_sample = interp1(arc, x_wall, surface_coord, "pchip");
    y_sample = interp1(arc, y_wall, surface_coord, "pchip");
end
