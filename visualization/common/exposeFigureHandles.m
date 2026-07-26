function exposeFigureHandles(fig, option)
    if nargin < 2
        option = true;
    end
    if ~isFigureHandleExposureEnabled(option) || ~isgraphics(fig, "figure")
        return;
    end
    objects = findall(fig, "-property", "HandleVisibility");
    if ~isempty(objects)
        set(objects, "HandleVisibility", "on");
    end
end
