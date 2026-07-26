function should_plot = shouldPlotPStarGeometricObjects(model)
    should_plot = false;
    if ~isstruct(model)
        return;
    end
    transform_mode = "eta";
    if isfield(model, "alignment_transform_pca_mode")
        transform_mode = sanitizeAlignmentTransformPcaMode(model.alignment_transform_pca_mode);
    end
    axis_mode = alignmentAxisAssignmentModeFromModel(model);
    should_plot = transform_mode == "pstar_zero_line" || axis_mode == "pstar_sign";
end
