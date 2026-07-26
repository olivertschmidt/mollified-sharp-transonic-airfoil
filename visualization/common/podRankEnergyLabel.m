function label = podRankEnergyLabel(pod_model)
    energy_value = retainedPodEnergy(pod_model);
    if isfinite(energy_value)
        label = sprintf("$r=%d$, $E=%.2f\\%%$", pod_model.n_modes, 100 * energy_value);
    else
        label = sprintf("$r=%d$, $E=\\mathrm{n/a}$", pod_model.n_modes);
    end
end
