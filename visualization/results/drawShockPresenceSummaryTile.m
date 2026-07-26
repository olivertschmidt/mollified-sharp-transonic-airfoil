function drawShockPresenceSummaryTile(ax, sector_model, model, mach_mesh, alpha_mesh, query_params)
    sector_label = sectorModelDisplayLabel(sector_model);
    if ~isfield(sector_model, "presence_model") || isempty(sector_model.presence_model)
        drawNoDataTile(ax, char("sector " + sector_label), "No shock-presence model.");
        return;
    end

    presence_model = sector_model.presence_model;
    if ~isfield(presence_model, "training_params") || ...
            ~isfield(presence_model, "training_response")
        drawNoDataTile(ax, char("sector " + sector_label), "No shock-presence training data.");
        return;
    end

    training_params = double(presence_model.training_params);
    response = double(presence_model.training_response);
    if size(training_params, 2) ~= 2 || size(training_params, 1) ~= numel(response)
        drawNoDataTile(ax, char("sector " + sector_label), "Invalid shock-presence training data.");
        return;
    end

    score_pred = predictShockPresenceScores(presence_model, query_params);
    score_pred = reshape(score_pred, size(alpha_mesh));
    contourf(ax, mach_mesh, alpha_mesh, score_pred, 20, "LineStyle", "none");
    clim(ax, [0, 1]);
    hold(ax, "on");
    scatter(ax, training_params(:, 2), training_params(:, 1), 18, response, ...
        "filled", "MarkerEdgeColor", "k", "LineWidth", 0.25);
    hold(ax, "off");
    formatGprSummarySurfaceAxes(ax, model, char("sector " + sector_label + " presence"), "$P_{\mathrm{shock}}$");
end
