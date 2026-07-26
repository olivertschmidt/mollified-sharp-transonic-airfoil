function power_value = guardedRowPeakTransitionPower(options)
    power_value = 1.5;
    if isstruct(options) && isfield(options, "guarded_row_peak_transition_power")
        power_value = double(options.guarded_row_peak_transition_power);
    end
    if ~(isscalar(power_value) && isfinite(power_value) && power_value > 0)
        power_value = 1.5;
    end
end
