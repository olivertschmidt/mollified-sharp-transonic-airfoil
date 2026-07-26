function reference = nearestReferenceSample(model, alpha, mach, allowed_sets)
    if nargin < 4 || isempty(allowed_sets)
        allowed_sets = ["training", "testing"];
    end
    allowed_sets = string(allowed_sets(:));

    alpha_range = diff(model.alpha_range);
    mach_range = diff(model.mach_range);
    if ~(isfinite(alpha_range) && alpha_range > 0)
        alpha_range = 1;
    end
    if ~(isfinite(mach_range) && mach_range > 0)
        mach_range = 1;
    end

    references = emptyReferenceSample();
    n_references = 0;
    if any(allowed_sets == "training") && isfield(model, "training_alpha") && ~isempty(model.training_alpha)
        n_references = n_references + 1;
        references(n_references) = nearestReferenceInSet( ...
            "training", model.training_alpha, model.training_mach, model.training_sample_id, ...
            alpha, mach, alpha_range, mach_range);
    end
    if any(allowed_sets == "testing") && isfield(model, "testing_alpha") && ~isempty(model.testing_alpha)
        n_references = n_references + 1;
        references(n_references) = nearestReferenceInSet( ...
            "testing", model.testing_alpha, model.testing_mach, model.testing_sample_id, ...
            alpha, mach, alpha_range, mach_range);
    end
    if n_references == 0
        reference = nearestReferenceSample(model, alpha, mach, "training");
        return;
    end

    [~, best_idx] = min([references.distance]);
    reference = references(best_idx);
end
