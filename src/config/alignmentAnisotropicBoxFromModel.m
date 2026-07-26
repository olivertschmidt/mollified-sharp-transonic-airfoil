function use_box = alignmentAnisotropicBoxFromModel(model)
    if isstruct(model) && isfield(model, "alignment_anisotropic_box")
        transform_mode = "eta";
        if isfield(model, "alignment_transform_pca_mode")
            transform_mode = model.alignment_transform_pca_mode;
        end
        use_box = resolveAlignmentAnisotropicBox(model.alignment_anisotropic_box, transform_mode);
        return;
    end

    persistent warned_missing_alignment_anisotropic_box;
    if isempty(warned_missing_alignment_anisotropic_box)
        warned_missing_alignment_anisotropic_box = false;
    end
    if ~warned_missing_alignment_anisotropic_box
        warning("alignment:anisotropicBoxMissing", ...
            "Stored model has no alignment_anisotropic_box field; using a square alignment box.");
        warned_missing_alignment_anisotropic_box = true;
    end
    use_box = false;
end
