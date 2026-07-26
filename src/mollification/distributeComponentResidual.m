function component_values = distributeComponentResidual(component_values, total_p_star, weight_components)
    total_p_star = total_p_star(:);
    if isempty(component_values)
        return;
    end
    if isvector(weight_components)
        weight_components = weight_components(:);
    end
    weights = componentPartitionWeights(weight_components);
    residual = total_p_star - sum(component_values, 2, "omitnan");
    component_values = component_values + residual .* weights;
    component_values(~isfinite(component_values)) = 0;
end
