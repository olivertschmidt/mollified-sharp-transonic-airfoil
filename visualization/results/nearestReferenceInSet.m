function reference = nearestReferenceInSet( ...
        dataset_name, alpha_values, mach_values, sample_ids, alpha, mach, alpha_range, mach_range)

    d_alpha = (alpha_values(:) - alpha) / alpha_range;
    d_mach = (mach_values(:) - mach) / mach_range;
    distance_squared = d_alpha.^2 + d_mach.^2;
    [distance_squared_min, sample_idx] = min(distance_squared);

    reference = emptyReferenceSample();
    reference.dataset = string(dataset_name);
    reference.index = sample_idx;
    reference.sample_id = sample_ids(sample_idx);
    reference.alpha = alpha_values(sample_idx);
    reference.mach = mach_values(sample_idx);
    reference.distance = sqrt(distance_squared_min);
end
