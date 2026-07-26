function drawThreeModePodManifoldTile(ax, tri, coords, color_values, title_text)
    % Caveat: three modes give a faithful low-dimensional view of the mollified
    % manifold but only a lossy shadow of the raw manifold, which needs many
    % more modes; raw-sheet crumpling is therefore expected and part of the
    % diagnostic, not a plotting bug.
    trisurf(tri, coords(:, 1), coords(:, 2), coords(:, 3), color_values, ...
        "Parent", ax, ...
        "EdgeColor", [0.25, 0.25, 0.25], ...
        "EdgeAlpha", 0.35, ...
        "FaceAlpha", 0.92);
    grid(ax, "on");
    box(ax, "on");
    xlabel(ax, "a_1 / std(a_1)", "Interpreter", "none");
    ylabel(ax, "a_2 / std(a_2)", "Interpreter", "none");
    zlabel(ax, "a_3 / std(a_3)", "Interpreter", "none");
    title(ax, title_text, "Interpreter", "none");
    view(ax, [-38, 24]);
    axis(ax, "vis3d");
    daspect(ax, [1, 1, 1]);
    set(ax, "TickLabelInterpreter", "none");
    colormap(ax, turbo());
end
