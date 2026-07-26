function [p_tilde, p_star_l_components] = reconstructFullDomainCDFPressure( ...
        p_work, dp_dx, eta_l_components, xq, eta_support_tol, invalid_mask)
    if nargin < 6 || isempty(invalid_mask)
        invalid_mask = false(size(p_work));
    end
    p_tilde = p_work;
    p_star_l_components = zeros([size(p_work), size(eta_l_components, 3)]);
    if isempty(eta_l_components)
        return;
    end

    n_y = size(p_work, 2);
    for j = 1:n_y
        eta_col_components = squeeze(eta_l_components(:, j, :));
        if isvector(eta_col_components)
            eta_col_components = reshape(eta_col_components, [], size(eta_l_components, 3));
        end
        if ~any(eta_col_components(:) > eta_support_tol)
            continue;
        end

        [target_gradient, component_deficit_gradients] = cdfTargetGradient( ...
            xq, dp_dx(:, j), eta_col_components, invalid_mask(:, j));
        p_col = p_work(1, j) + cumtrapz(xq, target_gradient);
        p_col(1) = p_work(1, j);
        p_tilde(:, j) = p_col;
        component_values = integrateComponentDeficitGradients(xq, component_deficit_gradients);
        total_p_star = p_work(:, j) - p_col;
        component_values = distributeComponentResidual( ...
            component_values, total_p_star, eta_col_components);
        for shock_idx = 1:size(component_values, 2)
            p_star_l_components(:, j, shock_idx) = component_values(:, shock_idx);
        end
    end
end
