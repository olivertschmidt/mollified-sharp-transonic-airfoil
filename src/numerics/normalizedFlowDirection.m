function [ux, uy] = normalizedFlowDirection(velocity_x, velocity_y, invalid_mask)
    if nargin < 3 || isempty(invalid_mask)
        invalid_mask = false(size(velocity_x));
    else
        invalid_mask = logical(invalid_mask);
    end
    V_mag = hypot(velocity_x, velocity_y);
    valid = isfinite(velocity_x) & isfinite(velocity_y) & ...
        isfinite(V_mag) & V_mag > eps & ~invalid_mask;
    ux = zeros(size(velocity_x));
    uy = zeros(size(velocity_y));
    ux(valid) = velocity_x(valid) ./ V_mag(valid);
    uy(valid) = velocity_y(valid) ./ V_mag(valid);
    ux(~isfinite(ux)) = 0;
    uy(~isfinite(uy)) = 0;
end
