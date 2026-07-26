function plotSelectedErrorMarkers(ax, best_pressure, worst_pressure, best_cp_mae, worst_cp_mae)
    handles = gobjects(0);
    hold(ax, "on");
    handles(end + 1) = plotPredictionErrorMarker(ax, best_pressure, ...
        "o", "best $L^2(p)$");
    handles(end + 1) = plotPredictionErrorMarker(ax, worst_pressure, ...
        "s", "worst $L^2(p)$");
    handles(end + 1) = plotPredictionErrorMarker(ax, best_cp_mae, ...
        "^", "best $C_p$ MAE");
    handles(end + 1) = plotPredictionErrorMarker(ax, worst_cp_mae, ...
        "v", "worst $C_p$ MAE");
    hold(ax, "off");
    handles = handles(isgraphics(handles));
    if ~isempty(handles)
        legend(ax, handles, "Location", "best", "Interpreter", "latex", "FontSize", 7);
    end
end
