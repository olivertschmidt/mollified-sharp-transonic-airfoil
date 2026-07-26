function [x_wall, y_wall] = closedAirfoilCoordinatesFromArrays(x_airfoil, y_airfoil)
    x_wall = x_airfoil(:);
    y_wall = y_airfoil(:);
    valid_wall = isfinite(x_wall) & isfinite(y_wall);
    x_wall = x_wall(valid_wall);
    y_wall = y_wall(valid_wall);
    [x_wall, y_wall] = removeConsecutiveDuplicatePoints(x_wall, y_wall);
    if isempty(x_wall)
        return;
    end
    if hypot(x_wall(end) - x_wall(1), y_wall(end) - y_wall(1)) > eps
        x_wall(end + 1) = x_wall(1);
        y_wall(end + 1) = y_wall(1);
    end
end
