function cp = pressureToPressureCoefficient(model, pressure_values, mach)
    cp = NaN(size(pressure_values));
    q_inf = freestreamDynamicPressureScale(model, mach);
    if ~(isfinite(q_inf) && q_inf > 0)
        return;
    end

    % The database stores OpenFOAM-style kinematic gauge pressure p/rho.
    % Therefore q_inf/rho = 0.5 U_inf^2 and C_p = p/(0.5 U_inf^2).
    cp = pressure_values / q_inf;
end
