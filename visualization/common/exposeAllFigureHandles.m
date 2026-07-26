function exposeAllFigureHandles(enabled)
    if nargin < 1
        enabled = true;
    end
    if ~isFigureHandleExposureEnabled(enabled)
        return;
    end
    fig_handles = findall(groot, "Type", "figure");
    for k = 1:numel(fig_handles)
        exposeFigureHandles(fig_handles(k), true);
    end
end
