function updatePStarColorLimit(ax, p_star)
    vmax = finiteAbsMax(p_star, 1);
    clim(ax, [-vmax, vmax]);
end
