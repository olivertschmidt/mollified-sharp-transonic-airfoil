function [true_values, model_values, error_values, percent_errors] = pressureMetricVectors(ref_metrics, pred_metrics)
    true_values = [ref_metrics.cl; ref_metrics.cdp; ref_metrics.cm_c4; ref_metrics.x_cp];
    model_values = [pred_metrics.cl; pred_metrics.cdp; pred_metrics.cm_c4; pred_metrics.x_cp];
    error_values = model_values - true_values;
    relative_floor = [0.05; 0.01; 0.01; 0.01];
    percent_errors = 100 * error_values ./ true_values;
    percent_errors(abs(true_values) < relative_floor | ~isfinite(true_values)) = NaN;
end
