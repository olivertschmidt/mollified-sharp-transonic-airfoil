function results = evaluatePredictionErrorSet(model, dataset_name, compute_surface_metrics)
    if nargin < 3
        compute_surface_metrics = false;
    end

    dataset_name = string(dataset_name);
    [~, ~, ~, n_samples] = predictionDatasetArrays(model, dataset_name);
    results = repmat(emptyPredictionErrorResult(dataset_name), n_samples, 1);
    if n_samples == 0
        fprintf("  %s: no samples available.\n", dataset_name);
        return;
    end

    fprintf("  %s: evaluating %d samples.\n", dataset_name, n_samples);
    progress_stride = max(1, min(50, ceil(n_samples / 10)));
    for sample_idx = 1:n_samples
        reference = indexedReferenceSample(model, dataset_name, sample_idx);
        reference_p = referencePressureField(model, reference);
        [p_tilde, ~, predicted_p] = predictSharpenedPressureFields( ...
            model, reference.alpha, reference.mach);
        [l2_relative, l2_absolute, rms_error] = pressureFieldL2Error( ...
            model, reference_p, predicted_p);

        result = emptyPredictionErrorResult(dataset_name);
        result.index = sample_idx;
        result.sample_id = reference.sample_id;
        result.alpha = reference.alpha;
        result.mach = reference.mach;
        result.pressure_l2_relative = l2_relative;
        result.pressure_l2_absolute = l2_absolute;
        result.pressure_rms = rms_error;

        if compute_surface_metrics
            [ref_metrics, pred_metrics, cp_mae] = pressureLiftMetricsForFields( ...
                model, reference, reference_p, predicted_p, p_tilde);
            result.cl_true = ref_metrics.cl;
            result.cl_pred = pred_metrics.cl;
            result.cl_error = pred_metrics.cl - ref_metrics.cl;
            result.cl_abs_error = abs(result.cl_error);
            result.cp_mae = cp_mae;
        end

        results(sample_idx) = result;
        if mod(sample_idx, progress_stride) == 0 || sample_idx == n_samples
            fprintf("    %s error %4d / %4d\n", dataset_name, sample_idx, n_samples);
        end
    end
end
