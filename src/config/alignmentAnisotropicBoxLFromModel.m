function L = alignmentAnisotropicBoxLFromModel(model)
    L = [1, 1];
    if isstruct(model) && isfield(model, "alignment_anisotropic_box_L")
        L = model.alignment_anisotropic_box_L;
    elseif isstruct(model) && isfield(model, "alignment_anisotropic_box_ell")
        L = model.alignment_anisotropic_box_ell;
    elseif isstruct(model) && isfield(model, "alignment_anisotropic_box_axis_scale")
        L = model.alignment_anisotropic_box_axis_scale;
    end
    L = sanitizeAlignmentAnisotropicBoxL(L);
end
