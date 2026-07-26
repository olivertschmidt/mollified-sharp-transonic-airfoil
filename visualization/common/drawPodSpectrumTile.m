function drawPodSpectrumTile(ax, pod_model, title_text)
    [lambda_values, cumulative_energy] = podSpectrumValues(pod_model);
    if isempty(lambda_values)
        drawNoDataTile(ax, title_text, "No POD spectrum available.");
        return;
    end

    mode_idx = 1:numel(lambda_values);
    retained_modes = 0;
    if isfield(pod_model, "n_modes") && isfinite(pod_model.n_modes)
        retained_modes = max(0, min(round(double(pod_model.n_modes)), numel(lambda_values)));
    end

    yyaxis(ax, "left");
    positive_lambda = lambda_values(lambda_values > 0);
    lambda_scale_values = lambda_values;
    if numel(lambda_scale_values) > 1
        lambda_scale_values = lambda_scale_values(1:end - 1);
    end
    positive_scale_lambda = lambda_scale_values(lambda_scale_values > 0);
    if isempty(positive_scale_lambda)
        positive_scale_lambda = positive_lambda;
    end
    lambda_floor = max(min(positive_scale_lambda, [], "all", "omitnan") * 0.5, realmin);
    lambda_bar_values = max(lambda_values, lambda_floor);
    bar_handle = bar(ax, mode_idx, lambda_bar_values, 0.8, ...
        "FaceColor", [0.10, 0.32, 0.78], ...
        "EdgeColor", "none");
    bar_handle.BaseValue = lambda_floor;
    ylabel(ax, "$\lambda_k$", "Interpreter", "latex");
    ax.YAxis(1).Color = [0.10, 0.32, 0.78];
    y_limits = [lambda_floor, max(lambda_scale_values, [], "all", "omitnan") * 1.15];
    if ~(isfinite(y_limits(2)) && y_limits(2) > 0)
        y_limits(2) = 1;
    end
    if y_limits(2) <= y_limits(1)
        y_limits(2) = 10 * y_limits(1);
    end
    ylim(ax, y_limits);
    ax.YAxis(1).Scale = "log";
    hold(ax, "on");
    if retained_modes > 0
        x_cut = retained_modes + 0.5;
        plot(ax, [x_cut, x_cut], y_limits, "-", ...
            "Color", [0.55, 0.55, 0.55], "LineWidth", 1.2);
    end
    hold(ax, "off");

    yyaxis(ax, "right");
    plot(ax, mode_idx, cumulative_energy, "-", ...
        "Color", [0.82, 0.10, 0.10], "LineWidth", 1.6);
    ylabel(ax, "$E_k$", "Interpreter", "latex");
    ax.YAxis(2).Color = [0.82, 0.10, 0.10];
    ax.YAxis(2).Scale = "linear";
    ylim(ax, [0, 1]);

    xlabel(ax, "mode index", "Interpreter", "none");
    title(ax, title_text, "Interpreter", "latex", "FontSize", 8);
    xlim(ax, [0.5, max(numel(lambda_values) + 0.5, retained_modes + 1)]);
    set(ax, "Layer", "top", "TickLabelInterpreter", "latex", "FontSize", 7);
    grid(ax, "on");
    box(ax, "on");

    if retained_modes > 0
        text(ax, min(retained_modes + 0.65, numel(lambda_values)), 0.08, ...
            sprintf("$r=%d$", retained_modes), ...
            "Interpreter", "latex", ...
            "Color", [0.35, 0.35, 0.35], ...
            "FontSize", 7);
    end
end
