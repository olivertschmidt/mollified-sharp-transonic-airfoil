function handles = plotPhysicalTransformAnnotations(ax, transforms, axis_scale, model)
    handles = gobjects(0);
    if nargin < 4
        model = [];
    end
    for k = 1:numel(transforms)
        transform = transforms(k);
        if isfield(transform, "has_shock") && ~transform.has_shock
            continue;
        end
        if ~all(isfinite(transform.centroid)) || ~all(isfinite(transform.major_axis))
            continue;
        end

        major_len = axis_scale * sqrt(max(transform.lambda_major, 0));
        color = sectorDisplayColor(model, k);
        handles = [handles; plot(ax, transform.centroid(1), transform.centroid(2), "x", ...
            "Color", color, "MarkerSize", 7, "LineWidth", 1.2, ...
            "DisplayName", transformDescriptorDisplayName("centroid", model, k), ...
            "Tag", "principal_axis_annotation")]; %#ok<AGROW>
        handles = [handles; plotPhysicalPrincipalAxis(ax, transform.centroid, ...
            transform.major_axis, major_len, color, "-", ...
            transformDescriptorDisplayName("major", model, k))]; %#ok<AGROW>
    end
end
