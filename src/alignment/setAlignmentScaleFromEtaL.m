function [info, is_valid] = setAlignmentScaleFromEtaL( ...
        info, eta_l, Xq, Yq)
    is_valid = false;
    if isempty(eta_l) || ~all(isfinite(info.anchor)) || ...
            ~all(isfinite(info.major_axis)) || ~all(isfinite(info.minor_axis))
        return;
    end
    eta_l = double(eta_l);
    eta_l(~isfinite(eta_l) | eta_l < 0) = 0;
    [lambda_major_eta_l, lambda_minor_eta_l] = computeAxisMoments( ...
        eta_l, Xq, Yq, info.anchor, info.major_axis, info.minor_axis);
    if ~(isfinite(lambda_major_eta_l) && lambda_major_eta_l > 0)
        return;
    end

    info.lambda_major = lambda_major_eta_l;
    info.lambda_minor = max(lambda_minor_eta_l, 0);
    info.sigma_major = sqrt(lambda_major_eta_l);
    info.sigma_minor = sqrt(max(info.lambda_minor, eps));
    info.lambda_tangent = info.lambda_major;
    info.lambda_normal = info.lambda_minor;
    info.sigma_tangent = info.sigma_major;
    info.sigma_normal = info.sigma_minor;
    is_valid = true;
end
