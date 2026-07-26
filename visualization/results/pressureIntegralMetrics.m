function metrics = pressureIntegralMetrics(x_wall, y_wall, p_wall, alpha_deg)
    metrics = emptyPressureIntegralMetrics();
    if nargin < 4 || ~isfinite(alpha_deg)
        alpha_deg = 0;
    end
    if numel(x_wall) < 3
        return;
    end

    x_wall = x_wall(:);
    y_wall = y_wall(:);
    p_wall = p_wall(:);
    valid = isfinite(x_wall) & isfinite(y_wall) & isfinite(p_wall);
    x_wall = x_wall(valid);
    y_wall = y_wall(valid);
    p_wall = p_wall(valid);
    if numel(x_wall) < 3
        return;
    end
    if hypot(x_wall(end) - x_wall(1), y_wall(end) - y_wall(1)) > eps
        x_wall(end + 1) = x_wall(1);
        y_wall(end + 1) = y_wall(1);
        p_wall(end + 1) = p_wall(1);
    end
    x_chord_min = min(x_wall, [], "all", "omitnan");
    x_chord_max = max(x_wall, [], "all", "omitnan");
    chord_length = x_chord_max - x_chord_min;

    dx = diff(x_wall);
    dy = diff(y_wall);
    p_edge = 0.5 * (p_wall(1:end - 1) + p_wall(2:end));
    x_mid = 0.5 * (x_wall(1:end - 1) + x_wall(2:end));
    y_mid = 0.5 * (y_wall(1:end - 1) + y_wall(2:end));
    signed_area = 0.5 * sum(x_wall(1:end - 1) .* y_wall(2:end) - ...
        x_wall(2:end) .* y_wall(1:end - 1));

    orientation = sign(signed_area);
    if orientation == 0
        return;
    end
    % For a counter-clockwise contour, outward normal times ds is [dy,-dx].
    % Pressure force on the body is -p*n*ds, giving [-p*dy, p*dx].  The
    % orientation factor keeps the same outward-force convention for a
    % clockwise input contour.
    dfx = -orientation * p_edge .* dy;
    dfy =  orientation * p_edge .* dx;

    x_ref = 0.25;
    y_ref = 0.0;
    alpha_rad = pi * double(alpha_deg) / 180;
    d_drag = dfx * cos(alpha_rad) + dfy * sin(alpha_rad);
    d_lift = -dfx * sin(alpha_rad) + dfy * cos(alpha_rad);
    metrics.caxial = sum(dfx);
    metrics.cnormal = sum(dfy);
    metrics.cdp = sum(d_drag);
    metrics.cl = sum(d_lift);
    metrics.cm_c4 = sum((x_mid - x_ref) .* dfy - (y_mid - y_ref) .* dfx);
    normal_force_floor = max(10 * eps, 1e-6 * sum(abs(dfy), "all", "omitnan"));
    if abs(metrics.cnormal) > normal_force_floor && isfinite(chord_length) && chord_length > 0
        x_cp = x_ref + metrics.cm_c4 / metrics.cnormal;
        if x_cp >= x_chord_min && x_cp <= x_chord_max
            metrics.x_cp = x_cp;
        end
    end
end
