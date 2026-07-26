function plotRawVsMollifiedPodManifoldComparison(model, p_cart_train, p_tilde_train)
    if isempty(p_cart_train) || isempty(p_tilde_train) || ...
            ~isfield(model, "training_alpha") || ~isfield(model, "training_mach") || ...
            ~isfield(model, "inside_airfoil")
        fprintf("Skipping raw-vs-mollified POD manifold comparison: missing training data.\n");
        return;
    end

    alpha = double(model.training_alpha(:));
    mach = double(model.training_mach(:));
    n_samples = min([numel(alpha), numel(mach), size(p_cart_train, 1), size(p_tilde_train, 1)]);
    alpha = alpha(1:n_samples);
    mach = mach(1:n_samples);
    p_cart_train = double(p_cart_train(1:n_samples, :));
    p_tilde_train = double(p_tilde_train(1:n_samples, :));
    exterior_mask = ~logical(model.inside_airfoil(:))';
    if numel(exterior_mask) ~= size(p_cart_train, 2) || size(p_tilde_train, 2) ~= size(p_cart_train, 2)
        fprintf("Skipping raw-vs-mollified POD manifold comparison: incompatible field sizes.\n");
        return;
    end

    valid = isfinite(alpha) & isfinite(mach) & ...
        all(isfinite(p_cart_train(:, exterior_mask)), 2) & ...
        all(isfinite(p_tilde_train(:, exterior_mask)), 2);
    [param_unique, unique_idx] = unique([alpha(valid), mach(valid)], "rows", "stable");
    if size(param_unique, 1) < 3
        fprintf("Skipping raw-vs-mollified POD manifold comparison: fewer than three finite unique training points.\n");
        return;
    end
    valid_rows = find(valid);
    keep_rows = valid_rows(unique_idx);
    alpha = alpha(keep_rows);
    mach = mach(keep_rows);
    p_cart_train = p_cart_train(keep_rows, exterior_mask);
    p_tilde_train = p_tilde_train(keep_rows, exterior_mask);

    raw = threeModePodManifoldData(p_cart_train, []);
    mollified = threeModePodManifoldData( ...
        p_tilde_train, exteriorRestrictedStoredPodModel(model, exterior_mask));
    if size(raw.coords, 2) < 3 || size(mollified.coords, 2) < 3
        fprintf("Skipping raw-vs-mollified POD manifold comparison: fewer than three nonzero POD modes.\n");
        return;
    end

    tri = delaunay(alpha, mach);
    if isempty(tri)
        fprintf("Skipping raw-vs-mollified POD manifold comparison: Delaunay triangulation failed.\n");
        return;
    end

    fig = figure( ...
        "Name", "Raw vs mollified POD manifold comparison", ...
        "Color", "w", ...
        "Units", "pixels", ...
        "Position", [120, 100, 1500, 520]);
    layout = tiledlayout(fig, 1, 3, "Padding", "compact", "TileSpacing", "compact");
    title(layout, sprintf( ...
        "Raw vs mollified 3-mode POD manifolds; cumulative energy raw %.2f%%, mollified %.2f%%", ...
        100 * raw.energy3, 100 * mollified.energy3), "Interpreter", "none");

    raw_ax = nexttile(layout);
    drawThreeModePodManifoldTile(raw_ax, tri, raw.coords, mach, ...
        "RAW pressure manifold");
    mollified_ax = nexttile(layout);
    drawThreeModePodManifoldTile(mollified_ax, tri, mollified.coords, mach, ...
        "MOLLIFIED pressure manifold");
    synchronizeManifoldAxes(raw_ax, mollified_ax);
    color_limits = finiteCombinedLimits(mach);
    clim(raw_ax, color_limits);
    clim(mollified_ax, color_limits);
    cb = colorbar(mollified_ax);
    cb.Layout.Tile = "east";
    cb.Label.String = "M_inf";
    cb.TickLabelInterpreter = "none";

    spectrum_ax = nexttile(layout);
    semilogy(spectrum_ax, normalizedSingularValues(raw.singular_values), "o-", ...
        "Color", [0.85, 0.10, 0.10], "LineWidth", 1.4, "DisplayName", "raw");
    hold(spectrum_ax, "on");
    semilogy(spectrum_ax, normalizedSingularValues(mollified.singular_values), "s-", ...
        "Color", [0.00, 0.25, 0.85], "LineWidth", 1.4, "DisplayName", "mollified");
    hold(spectrum_ax, "off");
    grid(spectrum_ax, "on");
    box(spectrum_ax, "on");
    xlabel(spectrum_ax, "mode index", "Interpreter", "none");
    ylabel(spectrum_ax, "\sigma_k / \sigma_1", "Interpreter", "none");
    title(spectrum_ax, "Singular-value spectra", "Interpreter", "none");
    legend(spectrum_ax, "Location", "southwest", "Interpreter", "none");
    set(spectrum_ax, "TickLabelInterpreter", "none");
end
