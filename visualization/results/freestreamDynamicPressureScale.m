function q_inf = freestreamDynamicPressureScale(model, mach)
    a_inf = 340.0;
    if isfield(model, "a_sound") && isfinite(model.a_sound) && model.a_sound > 0
        a_inf = double(model.a_sound);
    end
    q_inf = 0.5 * (double(mach) * a_inf)^2;
end
