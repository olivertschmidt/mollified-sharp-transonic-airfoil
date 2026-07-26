function s_field = referenceShockIndicatorField(model, reference, reference_p)
    if reference.dataset == "training" && isfield(model, "s_train") && ...
            size(model.s_train, 1) >= reference.index
        s_field = reshape(double(model.s_train(reference.index, :)), size(model.Xq));
    else
        s_field = pressureGradientShockIndicator(reference_p, model);
    end
    s_field = normalizedIndicatorField(s_field, model.inside_airfoil);
end
