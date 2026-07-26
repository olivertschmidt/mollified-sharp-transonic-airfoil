function component_values = integrateComponentDeficitGradients(x_seg, component_deficit_gradients)
    x_seg = x_seg(:);
    component_values = zeros(size(component_deficit_gradients));
    for shock_idx = 1:size(component_deficit_gradients, 2)
        component_values(:, shock_idx) = cumtrapz(x_seg, component_deficit_gradients(:, shock_idx));
    end
end
