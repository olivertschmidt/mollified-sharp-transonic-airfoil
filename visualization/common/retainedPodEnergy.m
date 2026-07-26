function energy_value = retainedPodEnergy(pod_model)
    if isfield(pod_model, "energy") && pod_model.n_modes > 0 && numel(pod_model.energy) >= pod_model.n_modes
        energy_value = pod_model.energy(pod_model.n_modes);
    else
        energy_value = NaN;
    end
end
