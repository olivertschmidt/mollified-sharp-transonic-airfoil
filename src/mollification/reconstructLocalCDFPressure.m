function [p_tilde, p_star_l_components] = reconstructLocalCDFPressure( ...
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
        support_mask = any(eta_col_components > eta_support_tol, 2);
        [starts, stops] = contiguousTrueRuns(support_mask);
        invalid_col = invalid_mask(:, j);
        for run_idx = 1:numel(starts)
            i_left = starts(run_idx);
            i_right = stops(run_idx);
            if i_right <= i_left
                continue;
            end

            idx = i_left:i_right;
            x_seg = xq(idx);
            eta_seg_components = eta_col_components(idx, :);
            [target_gradient, component_deficit_gradients] = cdfTargetGradient( ...
                x_seg, dp_dx(idx, j), eta_col_components(idx, :), invalid_col(idx));
            p_local = p_work(i_left, j) + cumtrapz(x_seg, target_gradient);
            p_local = enforceLocalEndpointMatch( ...
                p_local, p_work(i_left, j), p_work(i_right, j), x_seg);
            p_tilde(idx, j) = p_local;
            component_values = integrateComponentDeficitGradients(x_seg, component_deficit_gradients);
            total_p_star = p_work(idx, j) - p_local;
            component_values = distributeComponentResidual( ...
                component_values, total_p_star, eta_seg_components);
            for shock_idx = 1:size(component_values, 2)
                p_star_l_components(idx, j, shock_idx) = component_values(:, shock_idx);
            end
        end
    end
end
