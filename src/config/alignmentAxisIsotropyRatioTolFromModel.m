function ratio_tol = alignmentAxisIsotropyRatioTolFromModel(model)
    ratio_tol = 1.15;
    if isstruct(model) && isfield(model, "alignment_axis_isotropy_ratio_tol")
        ratio_tol = model.alignment_axis_isotropy_ratio_tol;
    end
    ratio_tol = sanitizePositiveScalar(ratio_tol, "alignment_axis_isotropy_ratio_tol");
end
