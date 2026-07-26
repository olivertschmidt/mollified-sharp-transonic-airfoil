function results = evaluateStandardPODModel(model, dataset_name)
%EVALUATESTANDARDPODMODEL Evaluate the standard POD--GPR baseline.

dataset_name = string(dataset_name);
[~, ~, ~, n_samples] = predictionDatasetArrays(model, dataset_name);
results = repmat(emptyPredictionErrorResult(dataset_name), n_samples, 1);

fprintf("  standard %s: evaluating %d samples.\n", dataset_name, n_samples);
progress_stride = max(1, min(50, ceil(max(n_samples, 1) / 10)));
for sample_idx = 1:n_samples
    reference = indexedReferenceSample(model, dataset_name, sample_idx);
    reference_pressure = referencePressureField(model, reference);
    predicted_pressure = predictStandardPODPressure( ...
        model, reference.alpha, reference.mach);

    [relative_error, absolute_error, rms_error] = pressureFieldL2Error( ...
        model, reference_pressure, predicted_pressure);
    [reference_metrics, predicted_metrics, cp_mae] = ...
        pressureLiftMetricsForFields( ...
            model, reference, reference_pressure, predicted_pressure, ...
            predicted_pressure);

    result = emptyPredictionErrorResult(dataset_name);
    result.index = sample_idx;
    result.sample_id = reference.sample_id;
    result.alpha = reference.alpha;
    result.mach = reference.mach;
    result.pressure_l2_relative = relative_error;
    result.pressure_l2_absolute = absolute_error;
    result.pressure_rms = rms_error;
    result.cl_true = reference_metrics.cl;
    result.cl_pred = predicted_metrics.cl;
    result.cl_error = predicted_metrics.cl - reference_metrics.cl;
    result.cl_abs_error = abs(result.cl_error);
    result.cp_mae = cp_mae;
    results(sample_idx) = result;

    if mod(sample_idx, progress_stride) == 0 || sample_idx == n_samples
        fprintf("    standard %s error %4d / %4d\n", ...
            dataset_name, sample_idx, n_samples);
    end
end
end
