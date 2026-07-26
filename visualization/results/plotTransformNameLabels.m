function plotTransformNameLabels(ax, transforms, model)
    if nargin < 3
        model = [];
    end
    for k = 1:numel(transforms)
        transform = transforms(k);
        if isfield(transform, "has_shock") && ~transform.has_shock
            continue;
        end
        if ~all(isfinite(transform.centroid))
            continue;
        end
        color = sectorDisplayColor(model, k);
        label = sectorDisplayLabelWithLeadingSpace(model, k);
        x_offset = 0.012 * diff(xlim(ax));
        text(ax, transform.centroid(1) + x_offset, transform.centroid(2), ...
            char(label), ...
            "FontSize", 8, "Color", color, ...
            "Interpreter", "latex", ...
            "HandleVisibility", "off", ...
            "Tag", "shock_geometry_annotation");
    end
end
