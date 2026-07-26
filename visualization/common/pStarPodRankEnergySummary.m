function label = pStarPodRankEnergySummary(sector_models)
    parts = strings(0);
    for k = 1:numel(sector_models)
        sector_model = sector_models{k};
        if isfield(sector_model, "p_star_pod_model") && ...
                ~isempty(sector_model.p_star_pod_model) && sector_model.p_star_pod_model.n_modes > 0
            parts(end + 1) = sprintf("%s: %s", ...
                "sector " + sectorModelDisplayLabel(sector_model), ...
                podRankEnergyLabel(sector_model.p_star_pod_model)); %#ok<AGROW>
        end
    end

    if isempty(parts)
        label = "no active sector PODs";
    else
        label = strjoin(parts, newline);
    end
end
