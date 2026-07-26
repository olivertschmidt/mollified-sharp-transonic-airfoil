function p_star_l_components = enforceComponentSumMatchesTotal(p_star_l_components, p_star, weight_components)
    if isempty(p_star_l_components)
        return;
    end
    component_sum = sum(p_star_l_components, 3, "omitnan");
    residual = p_star - component_sum;
    residual(~isfinite(residual)) = 0;
    weight_sum = sum(max(weight_components, 0), 3, "omitnan");
    for shock_idx = 1:size(p_star_l_components, 3)
        weight = zeros(size(p_star));
        component_weight = max(weight_components(:, :, shock_idx), 0);
        active = weight_sum > eps;
        weight(active) = component_weight(active) ./ weight_sum(active);
        p_star_l_components(:, :, shock_idx) = p_star_l_components(:, :, shock_idx) + residual .* weight;
    end
    p_star_l_components(~isfinite(p_star_l_components)) = 0;
end
