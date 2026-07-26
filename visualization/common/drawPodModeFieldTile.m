function drawPodModeFieldTile(ax, pod_model, field_size, X_plot, Y_plot, mode_idx, ...
    mode_energy, mean_title, mode_label_template, x_axis_label, y_axis_label, ...
    show_airfoil, show_origin, x_airfoil, y_airfoil)

    field = [];
    if mode_idx == 0
        if isfield(pod_model, "mean") && ~isempty(pod_model.mean)
            field = reshape(pod_model.mean, field_size);
        end
        title_text = mean_title;
    else
        if isfield(pod_model, "basis") && size(pod_model.basis, 2) >= mode_idx
            field = reshape(pod_model.basis(:, mode_idx), field_size);
        end
        title_text = podModeTileTitle(mode_label_template, mode_idx, mode_energy);
    end

    if isempty(field)
        xlim(ax, [min(X_plot(:)), max(X_plot(:))]);
        ylim(ax, [min(Y_plot(:)), max(Y_plot(:))]);
        set(ax, "XTick", [], "YTick", []);
        box(ax, "on");
        title(ax, string(title_text) + " unavailable", ...
            "FontSize", 7, "Interpreter", "latex");
        return;
    end

    surf(ax, X_plot, Y_plot, zeros(size(field)), field, ...
        "EdgeColor", "none", "FaceColor", "flat");
    view(ax, 2);
    axis(ax, "equal", "tight");
    xlim(ax, [min(X_plot(:)), max(X_plot(:))]);
    ylim(ax, [min(Y_plot(:)), max(Y_plot(:))]);
    set(ax, "XTick", [], "YTick", [], "TickLabelInterpreter", "latex", "FontSize", 7);
    xlabel(ax, x_axis_label, "Interpreter", "latex", "FontSize", 7);
    ylabel(ax, y_axis_label, "Interpreter", "latex", "FontSize", 7);
    if show_airfoil
        hold(ax, "on");
        patch(ax, x_airfoil, y_airfoil, [0.88, 0.88, 0.88], ...
            "FaceColor", [0.88, 0.88, 0.88], "EdgeColor", "k", "LineWidth", 0.5);
        hold(ax, "off");
    end
    if show_origin
        hold(ax, "on");
        plot(ax, 0, 0, "ko", ...
            "MarkerFaceColor", "w", "MarkerSize", 4, "LineWidth", 0.8);
        hold(ax, "off");
    end

    finite_values = field(isfinite(field));
    if isempty(finite_values)
        clim(ax, [0, 1]);
    elseif mode_idx == 0 && show_airfoil
        clim(ax, [min(finite_values), max(finite_values)]);
        colormap(ax, redWhiteBlueColormap());
    else
        vmax = max(abs(finite_values), [], "all");
        if ~(isfinite(vmax) && vmax > 0)
            vmax = 1;
        end
        clim(ax, [-vmax, vmax]);
        colormap(ax, redWhiteBlueColormap());
    end
    box(ax, "on");
    title(ax, title_text, "FontSize", 7, "Interpreter", "latex");
end
