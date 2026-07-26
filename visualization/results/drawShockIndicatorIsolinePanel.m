function drawShockIndicatorIsolinePanel(ax, model, reference_s, predicted_s, reference, alpha_deg)
    first_draw = ~isappdata(ax, "physical_field_axes_configured");
    deleteCurrentPredictionGraphics(ax);
    deleteGraphicsHandles(findobj(ax, "Tag", "shock_indicator_source_label"));
    signed_s = normalizedIndicatorField(reference_s, model.inside_airfoil) - ...
        normalizedIndicatorField(predicted_s, model.inside_airfoil);
    hold(ax, "on");
    surface_handle = plotPredictionSurface(ax, model, signed_s);
    if first_draw
        configurePhysicalFieldAxes(ax, model, redWhiteBlueColormap());
        plotAirfoilOverlay(ax, model, "none");
    else
        view(ax, 2);
        axis(ax, "equal");
        xlim(ax, [min(model.Xq(:)), max(model.Xq(:))]);
        ylim(ax, [min(model.Yq(:)), max(model.Yq(:))]);
    end
    plotAngleOfAttackArrow(ax, alpha_deg);
    sendGraphicsToBack(surface_handle);
    clim(ax, [-1, 1]);
    hold(ax, "off");
    title(ax, "$s(x,y)-s_r(x,y)$", "Interpreter", "latex");
    grid(ax, "on");
    text(ax, 0.02, 0.04, referenceShockIndicatorSourceLabel(model, reference), ...
        "Units", "normalized", ...
        "HorizontalAlignment", "left", ...
        "VerticalAlignment", "bottom", ...
        "FontSize", 7, ...
        "BackgroundColor", "w", ...
        "Margin", 2, ...
        "Tag", "shock_indicator_source_label", ...
        "Interpreter", "latex");
end
