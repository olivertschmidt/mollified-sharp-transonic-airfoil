function [delta_p, delta_cp] = streamwisePressureJumpFeature(model, p_field, weights, sector_mask, mach)
    delta_p = NaN;
    delta_cp = NaN;

    x_values = model.Xq(:, 1);
    y_values = model.Yq(1, :)';
    jump_half_width = shockFeatureJumpHalfWidthFromModel(model);
    F = griddedInterpolant({x_values, y_values}, p_field, "linear", "none");

    row_mass = squeeze(sum(weights, 1, "omitnan"));
    valid_rows = find(row_mass(:) > 0);
    if isempty(valid_rows)
        return;
    end

    jump_values = NaN(numel(valid_rows), 1);
    jump_weights = NaN(numel(valid_rows), 1);
    for row_idx = 1:numel(valid_rows)
        j = valid_rows(row_idx);
        w = weights(:, j);
        valid_w = w > 0 & sector_mask(:, j);
        if ~any(valid_w)
            continue;
        end
        x_center = sum(x_values(:) .* w(:), "omitnan") / sum(w(:), "omitnan");
        x_minus = x_center - jump_half_width;
        x_plus = x_center + jump_half_width;
        y0 = y_values(j);
        if x_minus < min(x_values) || x_plus > max(x_values)
            continue;
        end
        p_minus = F(x_minus, y0);
        p_plus = F(x_plus, y0);
        if ~(isfinite(p_minus) && isfinite(p_plus))
            continue;
        end
        jump_values(row_idx) = p_plus - p_minus;
        jump_weights(row_idx) = row_mass(j);
    end

    valid = isfinite(jump_values) & isfinite(jump_weights) & jump_weights > 0;
    if ~any(valid)
        return;
    end
    delta_p = sum(jump_values(valid) .* jump_weights(valid), "omitnan") / ...
        sum(jump_weights(valid), "omitnan");
    q_inf = freestreamDynamicPressureScale(model, mach);
    if isfinite(q_inf) && q_inf > 0
        delta_cp = delta_p / q_inf;
    end
end
