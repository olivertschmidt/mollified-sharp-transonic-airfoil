function [left_label, right_label] = integrationEndpointLegendLabels(flat_points)
    mode = "local_support";
    if isfield(flat_points, "mode")
        mode = string(flat_points.mode);
    end

    if mode == "full_domain_left_anchor"
        left_label = "$x_-$ integration anchor";
        right_label = "$x_+$ integration end";
    else
        left_label = "$x_-$ eta support anchor";
        right_label = "$x_+$ eta support anchor";
    end
end
