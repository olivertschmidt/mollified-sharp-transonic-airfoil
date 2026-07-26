function s_score = computeShockIndicatorScore( ...
    p, M, velocity_x, velocity_y, dx, dy, ~, mach_gate_center, mach_gate_width, ...
    p_scale_floor_rel)

    [dpdx, dpdy] = cartesianGradientNdgrid(p, dx, dy);
    V_mag = hypot(velocity_x, velocity_y);
    V_mag(V_mag < eps) = eps;
    ux = velocity_x ./ V_mag;
    uy = velocity_y ./ V_mag;

    % Appendix B1: retain pressure rises measured in the local flow
    % direction. This is u dot grad(p), with no component exchange.
    dp_flow_signed = ux .* dpdx + uy .* dpdy;
    dp_flow = max(dp_flow_signed, 0);
    h = sqrt(dx * dy);
    p_scale = robustPScale(p(:), p_scale_floor_rel);

    gate_width = max(mach_gate_width, eps);
    mach_gate = 0.5 * (1 + tanh((M - mach_gate_center) / gate_width));
    mach_gate(~isfinite(mach_gate)) = 0;
    mach_gate = min(max(mach_gate, 0), 1);

    s_score = h * dp_flow / p_scale .* mach_gate;
    s_score(~isfinite(s_score)) = 0;
end
