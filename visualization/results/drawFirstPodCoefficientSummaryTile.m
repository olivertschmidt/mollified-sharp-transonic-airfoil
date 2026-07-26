function drawFirstPodCoefficientSummaryTile(ax, pod_model, model, mach_mesh, alpha_mesh, query_params, title_text)
    if isempty(pod_model) || ~isfield(pod_model, "n_modes") || pod_model.n_modes < 1 || ...
            ~isfield(pod_model, "training_params") || ...
            ~isfield(pod_model, "training_coefficients")
        drawNoDataTile(ax, title_text, "No POD coefficient model.");
        return;
    end

    training_params = double(pod_model.training_params);
    coefficients = double(pod_model.training_coefficients);
    if size(training_params, 2) ~= 2 || size(training_params, 1) ~= size(coefficients, 1) || ...
            size(coefficients, 2) < 1
        drawNoDataTile(ax, title_text, "Invalid POD coefficient training data.");
        return;
    end

    values_pred = predictPodCoefficientGrid(pod_model, 1, query_params);
    values_pred = reshape(values_pred, size(alpha_mesh));
    contourf(ax, mach_mesh, alpha_mesh, values_pred, 20, "LineStyle", "none");
    hold(ax, "on");
    scatter(ax, training_params(:, 2), training_params(:, 1), 18, coefficients(:, 1), ...
        "filled", "MarkerEdgeColor", "k", "LineWidth", 0.25);
    hold(ax, "off");
    formatGprSummarySurfaceAxes(ax, model, title_text, "$b_1$");
end
