function weights = componentPartitionWeights(weight_components)
    weight_components = double(weight_components);
    weight_components(~isfinite(weight_components) | weight_components < 0) = 0;
    if isvector(weight_components)
        weight_components = weight_components(:);
    end
    weight_sum = sum(weight_components, 2, "omitnan");
    weights = zeros(size(weight_components));
    active = weight_sum > eps;
    for shock_idx = 1:size(weight_components, 2)
        weight = zeros(size(weight_sum));
        component_weight = weight_components(:, shock_idx);
        weight(active) = component_weight(active) ./ weight_sum(active);
        weights(:, shock_idx) = weight;
    end
end
