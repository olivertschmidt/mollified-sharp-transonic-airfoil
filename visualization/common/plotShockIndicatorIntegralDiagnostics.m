function plotShockIndicatorIntegralDiagnostics(model)
    fig = figure("Name", "shock indicator integral", ...
        "Color", "w", "Position", [110, 110, 560, 460]);
    layout = tiledlayout(fig, 1, 1, "Padding", "tight", "TileSpacing", "tight");
    drawShockIndicatorIntegralScatterTile(nexttile(layout), model);
    exposeFigureHandles(fig, model);
end
