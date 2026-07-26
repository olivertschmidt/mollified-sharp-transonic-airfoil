function tau_zero = pstarZeroLineThresholdFromModel(model)
    tau_zero = 0.05;
    if isstruct(model) && isfield(model, "pstar_zero_line_threshold")
        tau_zero = model.pstar_zero_line_threshold;
    end
    tau_zero = sanitizePositiveScalar(tau_zero, "pstar_zero_line_threshold");
end
