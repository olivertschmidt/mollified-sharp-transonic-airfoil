function [ref_metrics, pred_metrics] = drawAirfoilPressureProfilePanel( ...
        ax, model, reference_p, predicted_p, predicted_p_tilde, reference, ...
        prediction_alpha, prediction_mach)
    cla(ax);
    if nargin < 7 || ~isfinite(prediction_alpha)
        prediction_alpha = reference.alpha;
    end
    if nargin < 8 || ~isfinite(prediction_mach)
        prediction_mach = reference.mach;
    end
    ref_metrics = emptyPressureIntegralMetrics();
    pred_metrics = emptyPressureIntegralMetrics();
    [x_wall_profile, y_wall_profile, cp_ref_wall, cp_pred_wall, cp_tilde_wall] = ...
        airfoilPressureCoefficientProfiles( ...
            model, reference_p, predicted_p, predicted_p_tilde, ...
            reference.mach, prediction_mach);
    if isempty(x_wall_profile)
        title(ax, "Airfoil surface pressure coefficient", "Interpreter", "latex");
        return;
    end
    ref_metrics = pressureIntegralMetrics(x_wall_profile, y_wall_profile, cp_ref_wall, reference.alpha);
    pred_metrics = pressureIntegralMetrics(x_wall_profile, y_wall_profile, cp_pred_wall, prediction_alpha);

    hold(ax, "on");
    plot(ax, x_wall_profile, cp_ref_wall, "-", ...
        "Color", [0.00, 0.30, 0.80], "LineWidth", 1.3, ...
        "DisplayName", "true");
    plot(ax, x_wall_profile, cp_tilde_wall, "-", ...
        "Color", [0.45, 0.45, 0.45], "LineWidth", 1.3, ...
        "DisplayName", "mollified");
    plot(ax, x_wall_profile, cp_pred_wall, "--", ...
        "Color", [0.75, 0.15, 0.10], "LineWidth", 1.3, ...
        "DisplayName", "model");
    hold(ax, "off");
    grid(ax, "on");
    xlabel(ax, "$x/c$", "Interpreter", "latex");
    ylabel(ax, "$C_p$", "Interpreter", "latex");
    title(ax, "Airfoil surface pressure coefficient", "Interpreter", "latex");
    set(ax, "TickLabelInterpreter", "latex");
    axis(ax, "tight");
    set(ax, "YDir", "reverse");
    yl = ylim(ax);
    yl = [min(yl(1), 0), max(yl(2), 0)];
    ylim(ax, yl);
    set(ax, "XAxisLocation", "origin");
    hold(ax, "on");
    plotCenterOfPressureMarker(ax, ref_metrics.x_cp, 0, ...
        [0.00, 0.30, 0.80], "^", [0.00, 0.30, 0.80], 6, "true $x_{cp}$");
    plotCenterOfPressureMarker(ax, pred_metrics.x_cp, 0, ...
        [0.75, 0.15, 0.10], "v", "none", 8, "model $x_{cp}$");
    hold(ax, "off");
    ylim(ax, yl);
    legend(ax, "Location", "south", "Interpreter", "latex", "FontSize", 7);
end
