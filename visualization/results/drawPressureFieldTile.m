function drawPressureFieldTile(ax, model, field, title_text, info_text, alpha_deg)
    cla(ax);
    if isempty(field)
        drawNoDataTile(ax, title_text, "No field available.");
        return;
    end

    plotPredictionSurface(ax, model, field);
    configurePhysicalFieldAxes(ax, model, redWhiteBlueColormap());
    hold(ax, "on");
    plotAirfoilOverlay(ax, model, "none");
    if nargin >= 6
        plotAngleOfAttackArrow(ax, alpha_deg);
    end
    hold(ax, "off");
    title(ax, title_text, "Interpreter", "latex");
    grid(ax, "on");
    if nargin >= 5 && strlength(string(info_text)) > 0
        addAxisInfoText(ax, info_text);
    end
end
