function handles = plotDeltaStarTraceOverlay(ax, Xq, Yq, trace_components, model, sector_indices)
    handles = gobjects(0);
    if isempty(trace_components)
        return;
    end
    trace_components = double(trace_components);
    if ismatrix(trace_components)
        trace_components = reshape(trace_components, [size(trace_components), 1]);
    end
    n_components = size(trace_components, 3);
    for component_idx = 1:n_components
        trace_field = trace_components(:, :, component_idx);
        trace_field(~isfinite(trace_field) | trace_field < 0) = 0;
        active = trace_field > 0;
        if ~any(active(:))
            continue;
        end
        if nargin >= 6 && component_idx <= numel(sector_indices)
            sector_idx = sector_indices(component_idx);
        else
            sector_idx = component_idx;
        end
        marker_color = sectorDisplayColor(model, sector_idx);
        display_name = deltaStarTraceDisplayName(model, sector_idx);
        handle = scatter(ax, Xq(active), Yq(active), 3, marker_color, "filled", ...
            "Marker", "o", ...
            "MarkerEdgeColor", marker_color, ...
            "LineWidth", 0.15, ...
            "DisplayName", display_name, ...
            "Tag", "delta_star_trace_overlay");
        handles(end + 1) = handle; %#ok<AGROW>
    end
end
