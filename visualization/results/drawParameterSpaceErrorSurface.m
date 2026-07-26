function drawParameterSpaceErrorSurface(ax, model, results, field_name, title_text, colorbar_label, no_data_message, color_limits)
    cla(ax);
    if isempty(results)
        drawNoDataTile(ax, title_text, "No samples available.");
        return;
    end

    mach_values = [results.mach]';
    alpha_values = [results.alpha]';
    error_values = predictionErrorVector(results, field_name)';
    valid = isfinite(mach_values) & isfinite(alpha_values) & isfinite(error_values);
    if nnz(valid) < 3
        drawNoDataTile(ax, title_text, no_data_message);
        return;
    end

    param_values = [mach_values(valid), alpha_values(valid)];
    error_values = error_values(valid);
    [param_values, unique_idx] = unique(param_values, "rows", "stable");
    error_values = error_values(unique_idx);
    if size(param_values, 1) < 3 || parameterPointCloudDimension(param_values) < 2
        drawNoDataTile(ax, title_text, "Need at least three non-collinear finite samples.");
        return;
    end

    try
        tri = delaunay(param_values(:, 1), param_values(:, 2));
    catch
        tri = [];
    end
    if isempty(tri)
        drawNoDataTile(ax, title_text, "Delaunay triangulation failed.");
        return;
    end

    trisurf(tri, param_values(:, 1), param_values(:, 2), error_values, error_values, ...
        "Parent", ax, ...
        "EdgeColor", [0.20, 0.20, 0.20], ...
        "EdgeAlpha", 0.35, ...
        "FaceAlpha", 0.92);
    hold(ax, "on");
    plot3(ax, param_values(:, 1), param_values(:, 2), error_values, ".", ...
        "Color", [0.05, 0.05, 0.05], ...
        "MarkerSize", 8, ...
        "HandleVisibility", "off");
    hold(ax, "off");

    colormap(ax, turbo(256));
    clim(ax, color_limits);
    cb = colorbar(ax);
    cb.TickLabelInterpreter = "latex";
    cb.Label.Interpreter = "latex";
    cb.Label.String = colorbar_label;
    xlabel(ax, "$M$", "Interpreter", "latex");
    ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
    zlabel(ax, colorbar_label, "Interpreter", "latex");
    title(ax, title_text, "Interpreter", "latex");
    xlim(ax, finiteRange([model.training_mach(:); model.testing_mach(:)], model.mach_range));
    ylim(ax, finiteRange([model.training_alpha(:); model.testing_alpha(:)], model.alpha_range));
    zlim(ax, errorSurfaceZLimits(error_values, color_limits));
    view(ax, [-40, 28]);
    axis(ax, "vis3d");
    set(ax, "TickLabelInterpreter", "latex", "Layer", "top");
    grid(ax, "on");
    box(ax, "on");
end
