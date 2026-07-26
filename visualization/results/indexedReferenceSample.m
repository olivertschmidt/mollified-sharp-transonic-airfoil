function reference = indexedReferenceSample(model, dataset_name, sample_idx)
    dataset_name = string(dataset_name);
    [alpha_values, mach_values, sample_ids, n_samples] = predictionDatasetArrays(model, dataset_name);
    sample_idx = min(max(round(double(sample_idx)), 1), n_samples);

    reference = emptyReferenceSample();
    reference.dataset = dataset_name;
    reference.index = sample_idx;
    reference.sample_id = sample_ids(sample_idx);
    reference.alpha = alpha_values(sample_idx);
    reference.mach = mach_values(sample_idx);
    reference.distance = 0;
end
