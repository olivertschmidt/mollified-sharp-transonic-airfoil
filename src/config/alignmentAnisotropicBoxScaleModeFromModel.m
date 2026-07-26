function mode = alignmentAnisotropicBoxScaleModeFromModel(model)
    mode = "independent";
    if isstruct(model) && isfield(model, "alignment_anisotropic_box_scale_mode")
        mode = model.alignment_anisotropic_box_scale_mode;
    end
    mode = sanitizeAlignmentAnisotropicBoxScaleMode(mode);
end
