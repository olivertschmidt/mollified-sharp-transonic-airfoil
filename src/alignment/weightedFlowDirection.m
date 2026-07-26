function [direction, is_valid] = weightedFlowDirection(ux, uy, weights)
    direction = [NaN, NaN];
    is_valid = false;
    weights = double(weights);
    weights(~isfinite(weights) | weights < 0) = 0;
    mass = sum(weights(:), "omitnan");
    if ~(isfinite(mass) && mass > eps)
        return;
    end
    u_mean = [sum(weights(:) .* ux(:), "omitnan"), ...
              sum(weights(:) .* uy(:), "omitnan")] / mass;
    if all(isfinite(u_mean)) && norm(u_mean) > eps
        direction = u_mean / norm(u_mean);
        is_valid = true;
    end
end
