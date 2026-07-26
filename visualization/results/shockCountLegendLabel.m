function label = shockCountLegendLabel(shock_count)
    if shock_count == 1
        label = "training: 1 shock";
    else
        label = sprintf("training: %d shocks", shock_count);
    end
end
