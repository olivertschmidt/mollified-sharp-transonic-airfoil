function handles = plotPStarGeometricObjects(ax, model, transforms)
    handles = gobjects(0);
    if ~shouldPlotPStarGeometricObjects(model) || isempty(transforms)
        return;
    end

    for k = 1:min(numel(transforms), numel(model.sector_models))
        transform = transforms(k);
        if isfield(transform, "has_shock") && ~transform.has_shock
            continue;
        end
        if ~hasFinitePStarLobeCentroids(transform)
            continue;
        end

        color = sectorDisplayColor(model, k);
        x_plus = double(transform.pstar_plus_centroid(1:2));
        x_minus = double(transform.pstar_minus_centroid(1:2));
        handles = [handles; plot(ax, [x_minus(1), x_plus(1)], [x_minus(2), x_plus(2)], "-", ...
            "Color", color, "LineWidth", 1.1, "Tag", "pstar_geometry_annotation")]; %#ok<AGROW>
        handles = [handles; plot(ax, x_plus(1), x_plus(2), "^", ...
            "Color", color, "MarkerFaceColor", "w", "MarkerSize", 5, ...
            "LineWidth", 1.0, "Tag", "pstar_geometry_annotation")]; %#ok<AGROW>
        handles = [handles; plot(ax, x_minus(1), x_minus(2), "v", ...
            "Color", color, "MarkerFaceColor", color, "MarkerSize", 5, ...
            "LineWidth", 1.0, "Tag", "pstar_geometry_annotation")]; %#ok<AGROW>
        if isfield(transform, "centroid") && all(isfinite(transform.centroid))
            handles = [handles; plot(ax, transform.centroid(1), transform.centroid(2), "x", ...
                "Color", color, "MarkerSize", 6, "LineWidth", 1.0, ...
                "Tag", "pstar_geometry_annotation")]; %#ok<AGROW>
        end
    end
    if ~isempty(handles)
        handles = [handles; addPStarGeometryLegend(ax)];
    end
end
