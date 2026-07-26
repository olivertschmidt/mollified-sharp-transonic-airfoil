function setFiniteAxesCLim(axes_handles, limits)
    if numel(limits) ~= 2 || any(~isfinite(limits)) || limits(2) <= limits(1)
        return;
    end
    for k = 1:numel(axes_handles)
        if isgraphics(axes_handles(k))
            clim(axes_handles(k), limits);
        end
    end
end
