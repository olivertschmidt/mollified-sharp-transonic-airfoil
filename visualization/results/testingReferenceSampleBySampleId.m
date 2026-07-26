function reference = testingReferenceSampleBySampleId(model, sample_id)
    reference = emptyReferenceSample();
    if ~(isscalar(sample_id) && isfinite(sample_id)) || ...
            ~isfield(model, "testing_sample_id") || isempty(model.testing_sample_id)
        return;
    end
    sample_ids = double(model.testing_sample_id(:));
    [found, sample_idx] = ismember(round(double(sample_id)), sample_ids);
    if ~found
        return;
    end
    if sample_idx < 1 || sample_idx > numel(model.testing_alpha) || ...
            sample_idx > numel(model.testing_mach)
        return;
    end
    reference.dataset = "testing";
    reference.index = sample_idx;
    reference.sample_id = sample_ids(sample_idx);
    reference.alpha = model.testing_alpha(sample_idx);
    reference.mach = model.testing_mach(sample_idx);
    reference.distance = 0;
end
