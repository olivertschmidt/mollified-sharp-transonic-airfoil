function label = referenceShockIndicatorSourceLabel(model, reference)
    if reference.dataset == "training" && isfield(model, "s_train") && ...
            size(model.s_train, 1) >= reference.index
        label = "reference: stored $s$";
    else
        label = "reference: normalized $|\nabla p|$ proxy";
    end
end
