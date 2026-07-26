function synchronizeManifoldAxes(ax1, ax2)
    x_limits = finiteCombinedLimits([xlim(ax1), xlim(ax2)]);
    y_limits = finiteCombinedLimits([ylim(ax1), ylim(ax2)]);
    z_limits = finiteCombinedLimits([zlim(ax1), zlim(ax2)]);
    set([ax1, ax2], "XLim", x_limits, "YLim", y_limits, "ZLim", z_limits);
    view(ax2, ax1.View);
    axis(ax1, "vis3d");
    axis(ax2, "vis3d");
    daspect(ax1, [1, 1, 1]);
    daspect(ax2, [1, 1, 1]);
end
