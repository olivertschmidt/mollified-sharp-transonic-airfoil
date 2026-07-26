function label = pressureCaseLabel(result)
    label = sprintf("testing sample %d\n$\\alpha=%.3f^{\\circ}$, $M=%.4f$", ...
        result.sample_id, result.alpha, result.mach);
end
