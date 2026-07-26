function [info, is_valid] = computePStarZeroLineAlignmentMetadata( ...
        p_star_l, Xq, Yq, sector_def, region_mask, tau_zero)
    info = emptyAlignmentMetadata();
    is_valid = false;
    if isempty(p_star_l) || ~isequal(size(p_star_l), size(Xq))
        return;
    end
    if nargin < 5 || isempty(region_mask)
        region_mask = true(size(Xq));
    end
    if nargin < 6 || isempty(tau_zero)
        tau_zero = 0.05;
    end
    tau_zero = sanitizePositiveScalar(tau_zero, "pstar_zero_line_threshold");

    p = double(p_star_l);
    omega = logical(region_mask) & isfinite(p);
    if ~any(omega(:))
        return;
    end
    p(~omega) = 0;
    max_abs_p = max(abs(p(omega)), [], "omitnan");
    if ~(isfinite(max_abs_p) && max_abs_p > 0)
        return;
    end
    p_floor = tau_zero * max_abs_p;

    x_nodes = Xq(:, 1);
    y_nodes = Yq(1, :)';
    dx = mean(diff(x_nodes), "omitnan");
    dy = mean(diff(y_nodes), "omitnan");
    if ~(isfinite(dx) && dx > 0 && isfinite(dy) && dy > 0)
        return;
    end
    [dpdx, dpdy] = cartesianGradientNdgrid(p, dx, dy);
    grad_mag = hypot(dpdx, dpdy);
    grad_mag(~isfinite(grad_mag)) = 0;

    p_a = p(1:end-1, :);
    p_b = p(2:end, :);
    edge_mask = omega(1:end-1, :) & omega(2:end, :) & ...
        isfinite(p_a) & isfinite(p_b) & (p_a .* p_b < 0) & ...
        ~(abs(p_a) < p_floor & abs(p_b) < p_floor);
    denom = p_a - p_b;
    t = p_a ./ denom;
    x_cross = Xq(1:end-1, :) + t .* (Xq(2:end, :) - Xq(1:end-1, :));
    y_cross = Yq(1:end-1, :) + t .* (Yq(2:end, :) - Yq(1:end-1, :));
    w_cross = 0.5 * (grad_mag(1:end-1, :) + grad_mag(2:end, :));
    valid = edge_mask & isfinite(x_cross) & isfinite(y_cross) & ...
        isfinite(w_cross) & w_cross > 0;
    x_values = x_cross(valid);
    y_values = y_cross(valid);
    w_values = w_cross(valid);

    p_a = p(:, 1:end-1);
    p_b = p(:, 2:end);
    edge_mask = omega(:, 1:end-1) & omega(:, 2:end) & ...
        isfinite(p_a) & isfinite(p_b) & (p_a .* p_b < 0) & ...
        ~(abs(p_a) < p_floor & abs(p_b) < p_floor);
    denom = p_a - p_b;
    t = p_a ./ denom;
    x_cross = Xq(:, 1:end-1) + t .* (Xq(:, 2:end) - Xq(:, 1:end-1));
    y_cross = Yq(:, 1:end-1) + t .* (Yq(:, 2:end) - Yq(:, 1:end-1));
    w_cross = 0.5 * (grad_mag(:, 1:end-1) + grad_mag(:, 2:end));
    valid = edge_mask & isfinite(x_cross) & isfinite(y_cross) & ...
        isfinite(w_cross) & w_cross > 0;
    x_values = [x_values; x_cross(valid)];
    y_values = [y_values; y_cross(valid)];
    w_values = [w_values; w_cross(valid)];

    front_mass = sum(w_values(:), "omitnan");
    if ~(isfinite(front_mass) && front_mass > eps && numel(w_values) >= 2)
        return;
    end
    centroid = [sum(w_values(:) .* x_values(:), "omitnan"), ...
                sum(w_values(:) .* y_values(:), "omitnan")] / front_mass;
    dX = x_values(:) - centroid(1);
    dY = y_values(:) - centroid(2);
    C_front = [sum(w_values(:) .* dX.^2, "omitnan"), ...
               sum(w_values(:) .* dX .* dY, "omitnan"); ...
               sum(w_values(:) .* dX .* dY, "omitnan"), ...
               sum(w_values(:) .* dY.^2, "omitnan")] / front_mass;
    [V, D] = eig((C_front + C_front') / 2);
    [front_lambdas, order] = sort(max(diag(D), 0), "descend");
    if isempty(front_lambdas) || ~(isfinite(front_lambdas(1)) && front_lambdas(1) > eps)
        return;
    end
    V = V(:, order);
    tangent_axis = orientAssignedTangentAxis(V(:, 1)', sector_def, centroid);

    p_plus = max(p, 0);
    p_minus = max(-p, 0);
    p_plus(~omega) = 0;
    p_minus(~omega) = 0;
    plus_mass = sum(p_plus(:), "omitnan");
    minus_mass = sum(p_minus(:), "omitnan");
    if ~(isfinite(plus_mass) && plus_mass > eps && ...
            isfinite(minus_mass) && minus_mass > eps)
        return;
    end
    x_plus = [sum(p_plus(:) .* Xq(:), "omitnan"), ...
              sum(p_plus(:) .* Yq(:), "omitnan")] / plus_mass;
    x_minus = [sum(p_minus(:) .* Xq(:), "omitnan"), ...
               sum(p_minus(:) .* Yq(:), "omitnan")] / minus_mass;
    lobe_vector = x_plus - x_minus;
    lobe_separation = norm(lobe_vector);
    if ~(all(isfinite(lobe_vector)) && lobe_separation > eps)
        return;
    end
    lobe_direction = lobe_vector / lobe_separation;

    normal_axis_before_flip = normalAxisFromTangent(tangent_axis);
    lobe_segment_angle = acosd(min(1, max(-1, abs(dot(normal_axis_before_flip, lobe_direction)))));
    normal_axis = normal_axis_before_flip;
    if dot(normal_axis, lobe_direction) < 0
        normal_axis = -normal_axis;
    end

    scale_weights = abs(p);
    scale_weights(~omega) = 0;
    [lambda_tangent, lambda_normal] = computeAxisMoments( ...
        scale_weights, Xq, Yq, centroid, tangent_axis, normal_axis);
    if ~(isfinite(lambda_tangent) && lambda_tangent > 0 && ...
            isfinite(lambda_normal) && lambda_normal > 0)
        return;
    end
    sigma_tangent = sqrt(lambda_tangent);
    sigma_normal = sqrt(lambda_normal);
    axis_degenerate = false;
    half_lobe_separation = 0.5 * lobe_separation;
    if isfinite(half_lobe_separation) && half_lobe_separation > eps && ...
            isfinite(sigma_normal) && sigma_normal > eps
        scale_ratio = max(sigma_normal / half_lobe_separation, ...
            half_lobe_separation / sigma_normal);
        if scale_ratio > 3
            axis_degenerate = true;
            warning("pstar_zero_line:scaleMismatch", ...
                "pstar_zero_line sigma_perp differs from 0.5*lobe_separation by factor %.3g for %s.", ...
                scale_ratio, string(sector_def.display_name));
        end
    end

    info.centroid = centroid;
    info.anchor = centroid;
    info.major_axis = tangent_axis;
    info.minor_axis = normal_axis;
    info.lambda_major = lambda_tangent;
    info.lambda_minor = lambda_normal;
    info.sigma_major = sigma_tangent;
    info.sigma_minor = sigma_normal;
    info.tangent_axis = tangent_axis;
    info.normal_axis = normal_axis;
    info.lambda_tangent = lambda_tangent;
    info.lambda_normal = lambda_normal;
    info.sigma_tangent = sigma_tangent;
    info.sigma_normal = sigma_normal;
    info.axis_assignment_mode = "pstar_zero_line";
    info.axis_reference = "pstar_zero_line";
    info.axis_swap_detected = false;
    info.axis_degenerate = axis_degenerate;
    if numel(front_lambdas) >= 2 && front_lambdas(2) > 0
        info.pca_eigenvalue_ratio = front_lambdas(1) / front_lambdas(2);
    else
        info.pca_eigenvalue_ratio = Inf;
    end
    info.flow_reference_axis = lobe_direction;
    info.flow_reference_source = "pstar_lobe_difference";
    info.lobe_segment_angle = lobe_segment_angle;
    info.lobe_mass_ratio = plus_mass / minus_mass;
    info.lobe_separation = lobe_separation;
    info.pstar_plus_centroid = x_plus;
    info.pstar_minus_centroid = x_minus;
    info.pstar_lobe_source = "pstar_zero_line";
    info.display_name = sector_def.display_name;
    is_valid = all(isfinite([centroid, tangent_axis, normal_axis])) && ...
        isfinite(sigma_tangent) && sigma_tangent > 0 && ...
        isfinite(sigma_normal) && sigma_normal > 0;
end
