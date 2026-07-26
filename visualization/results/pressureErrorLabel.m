function label = pressureErrorLabel(result)
    label = sprintf("testing sample %d\n$L^2_{rel}=%.3g$", ...
        result.sample_id, result.pressure_l2_relative);
end
