function [x_wall, y_wall] = closedAirfoilWallCoordinates(model)
    [x_wall, y_wall] = closedAirfoilCoordinatesFromArrays(model.x_airfoil, model.y_airfoil);
end
