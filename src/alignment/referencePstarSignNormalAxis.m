function [pstar_normal_ref, has_reference, reference_source, x_plus, x_minus] = referencePstarSignNormalAxis( ...
        p_field, eta_l, Xq, Yq, centroid) %#ok<INUSD>
    pstar_normal_ref = [NaN, NaN];
    has_reference = false;
    reference_source = "none";
    x_plus = [NaN, NaN];
    x_minus = [NaN, NaN];
    if isempty(p_field) || ~isequal(size(p_field), size(Xq))
        return;
    end

    p = double(p_field);
    weights = double(eta_l);
    valid = isfinite(p) & isfinite(weights) & weights > 0;
    weights(~valid) = 0;
    mass = sum(weights(:), "omitnan");
    if ~(isfinite(mass) && mass > eps)
        return;
    end

    p_mean = sum(weights(:) .* p(:), "omitnan") / mass;
    dp = p - p_mean;
    dp(~valid) = 0;
    w_minus = weights .* max(-dp, 0);
    w_plus = weights .* max(dp, 0);
    mass_minus = sum(w_minus(:), "omitnan");
    mass_plus = sum(w_plus(:), "omitnan");
    reference_source = "pstar_sign_lobe_difference";
    if ~(isfinite(mass_minus) && mass_minus > eps && ...
            isfinite(mass_plus) && mass_plus > eps)
        return;
    end

    x_minus = [sum(w_minus(:) .* Xq(:), "omitnan"), ...
               sum(w_minus(:) .* Yq(:), "omitnan")] / mass_minus;
    x_plus = [sum(w_plus(:) .* Xq(:), "omitnan"), ...
              sum(w_plus(:) .* Yq(:), "omitnan")] / mass_plus;
    normal_ref = x_plus - x_minus;
    if all(isfinite(normal_ref)) && norm(normal_ref) > eps
        pstar_normal_ref = normal_ref / norm(normal_ref);
        has_reference = true;
    end
end
