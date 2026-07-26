function mode_energy = podModeEnergyFractions(pod_model, n_modes_show)
    mode_energy = NaN(1, n_modes_show);
    if ~isfield(pod_model, "energy") || isempty(pod_model.energy)
        return;
    end

    cumulative_energy = pod_model.energy(:);
    cumulative_energy = [0; cumulative_energy];
    n_available = min(n_modes_show, numel(cumulative_energy) - 1);
    if n_available > 0
        mode_energy(1:n_available) = diff(cumulative_energy(1:n_available + 1));
    end
end
