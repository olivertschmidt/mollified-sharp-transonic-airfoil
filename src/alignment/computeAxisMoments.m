function [lambda_major, lambda_minor] = computeAxisMoments(weights, Xq, Yq, centroid, e_major, e_minor)
    weights = double(weights);
    weights(~isfinite(weights) | weights < 0) = 0;
    mass = sum(weights(:), "omitnan");
    if ~(isfinite(mass) && mass > eps)
        lambda_major = NaN;
        lambda_minor = NaN;
        return;
    end
    dX = Xq - centroid(1);
    dY = Yq - centroid(2);
    q_major = dX * e_major(1) + dY * e_major(2);
    q_minor = dX * e_minor(1) + dY * e_minor(2);
    lambda_major = sum(weights(:) .* q_major(:).^2, "omitnan") / mass;
    lambda_minor = sum(weights(:) .* q_minor(:).^2, "omitnan") / mass;
    lambda_major = max(lambda_major, eps);
    lambda_minor = max(lambda_minor, eps);
end
