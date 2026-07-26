function drawRegressedShockGeometryPanel(ax, model, transforms, alpha_deg, ~)
    cla(ax);
    configureShockGeometryAxes(ax, model);
    hold(ax, "on");
    plotAirfoilOverlay(ax, model, "none");
    plotAngleOfAttackArrow(ax, alpha_deg);
    box_handles = plotPhysicalTransformBoxes(ax, model, transforms);
    annotation_handles = plotPhysicalTransformAnnotations(ax, transforms, model.principal_axis_std_scale, model);
    plotTransformNameLabels(ax, transforms, model);
    hold(ax, "off");
    title(ax, "Regressed shock geometry", "Interpreter", "latex");
    addShockGeometryLegend(ax, [box_handles; annotation_handles]);
end
