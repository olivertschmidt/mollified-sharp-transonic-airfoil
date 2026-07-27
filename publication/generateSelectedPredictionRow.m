function generateSelectedPredictionRow( ...
    model, artifacts, sample_id, method, output_file, panel_letter)
%GENERATESELECTEDPREDICTIONROW One publication row for a selected test case.

index = testingIndexBySampleId(artifacts, sample_id);
alpha = artifacts.testing.alpha(index);
mach = artifacts.testing.mach(index);
reference_pressure = reshape(double( ...
    artifacts.testing.pressure(index, :)), size(model.Xq));

switch string(method)
    case "mollified_sharp"
        [mollified_pressure, ~, predicted_pressure] = ...
            predictSharpenedPressureFields(model, alpha, mach);
    case "standard"
        predicted_pressure = predictStandardPODPressure(model, alpha, mach);
        mollified_pressure = predicted_pressure;
    otherwise
        error("Unknown prediction method '%s'.", method);
end

[x_wall, ~, cp_reference, cp_prediction, cp_mollified] = ...
    airfoilPressureCoefficientProfiles( ...
        model, reference_pressure, predicted_pressure, mollified_pressure, ...
        mach, mach);

fig = figure("Visible", "off");
layout = tiledlayout(fig, 1, 4, "TileSpacing", "compact", "Padding", "compact");
ax = nexttile(layout, 1, [1, 2]);
hold(ax, "on");
plot(ax, x_wall, cp_reference, "-", "Color", [0, 0.3, 0.9], ...
    "LineWidth", 1.1, "DisplayName", "reference");
if string(method) == "mollified_sharp"
    plot(ax, x_wall, cp_mollified, "-", "Color", [0.5, 0.5, 0.5], ...
        "LineWidth", 1.0, "DisplayName", "mollified only");
end
plot(ax, x_wall, cp_prediction, "-", "Color", [0.85, 0.1, 0.1], ...
    "LineWidth", 1.1, "DisplayName", "prediction");
hold(ax, "off");
set(ax, "YDir", "reverse", "TickLabelInterpreter", "latex");
xlim(ax, [0, 1]);
xlabel(ax, "$x/c$", "Interpreter", "latex");
ylabel(ax, "$C_p$", "Interpreter", "latex");
title(ax, sprintf("(%s) $\\alpha=%.2f^\\circ$, $M_\\infty=%.3f$", ...
    panel_letter, alpha, mach), "Interpreter", "latex");
grid(ax, "on");
box(ax, "on");

values = [ ...
    reference_pressure(~model.inside_airfoil); ...
    predicted_pressure(~model.inside_airfoil)];
limits = [min(values), max(values)];
plotPublicationField(nexttile(layout, 3), model, reference_pressure, ...
    "reference $p$", limits, publicationJetWhiteMap(256));
plotPublicationField(nexttile(layout, 4), model, predicted_pressure, ...
    "predicted $p$", limits, publicationJetWhiteMap(256));

exportPublicationFigure(fig, output_file, 7.5, 1.865);
close(fig);
end
