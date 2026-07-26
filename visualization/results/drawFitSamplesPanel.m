function [current_marker, reference_marker] = drawFitSamplesPanel( ...
        ax, model, train_mach, train_alpha, current_mach, current_alpha, ...
        reference_mach, reference_alpha, include_testing, current_label)
    current_marker = gobjects(1);
    reference_marker = gobjects(1);
    if nargin < 10 || strlength(string(current_label)) == 0
        current_label = "current";
    end
    if nargin < 9 || isempty(include_testing)
        include_testing = false;
    end

    train_mach = double(train_mach(:));
    train_alpha = double(train_alpha(:));
    n_train = min(numel(train_mach), numel(train_alpha));
    train_mach = train_mach(1:n_train);
    train_alpha = train_alpha(1:n_train);
    valid_train = isfinite(train_mach) & isfinite(train_alpha);
    if ~any(valid_train)
        drawNoDataTile(ax, "Fit samples", "No finite training samples available.");
        return;
    end

    cla(ax);
    hold(ax, "on");
    training_shock_count = shockCountPerTrainingSample(model);
    if numel(training_shock_count) < n_train
        training_shock_count(end + 1:n_train, 1) = 0;
    else
        training_shock_count = training_shock_count(1:n_train);
    end
    training_shock_count = training_shock_count(valid_train);
    train_mach_valid = train_mach(valid_train);
    train_alpha_valid = train_alpha(valid_train);
    shock_count_colors = shockCountColorMap(max(training_shock_count));
    unique_counts = unique(training_shock_count(:)');
    for count_idx = 1:numel(unique_counts)
        shock_count = unique_counts(count_idx);
        count_mask = training_shock_count == shock_count;
        scatter(ax, train_mach_valid(count_mask), train_alpha_valid(count_mask), 18, ...
            shock_count_colors(shock_count + 1, :), "filled", ...
            "MarkerEdgeColor", "none", ...
            "DisplayName", shockCountLegendLabel(shock_count));
    end

    param_mach_values = train_mach_valid;
    param_alpha_values = train_alpha_valid;
    if include_testing && isfield(model, "testing_mach") && ~isempty(model.testing_mach)
        testing_mach = double(model.testing_mach(:));
        testing_alpha = double(model.testing_alpha(:));
        n_test = min(numel(testing_mach), numel(testing_alpha));
        testing_mach = testing_mach(1:n_test);
        testing_alpha = testing_alpha(1:n_test);
        valid_testing = isfinite(testing_mach) & isfinite(testing_alpha);
        scatter(ax, testing_mach(valid_testing), testing_alpha(valid_testing), 14, ...
            "MarkerEdgeColor", "k", ...
            "MarkerFaceColor", "none", ...
            "LineWidth", 0.8, ...
            "DisplayName", "testing");
        param_mach_values = [param_mach_values; testing_mach(valid_testing)];
        param_alpha_values = [param_alpha_values; testing_alpha(valid_testing)];
    end

    if isfinite(current_mach) && isfinite(current_alpha)
        current_marker = plot(ax, current_mach, current_alpha, "ro", ...
            "MarkerFaceColor", "r", ...
            "MarkerSize", 7, ...
            "DisplayName", current_label);
    end
    has_reference = ~isempty(reference_mach) && ~isempty(reference_alpha) && ...
        isfinite(reference_mach) && isfinite(reference_alpha);
    if has_reference
        reference_marker = plot(ax, reference_mach, reference_alpha, "ro", ...
            "MarkerFaceColor", "none", ...
            "MarkerSize", 7, ...
            "LineWidth", 1.2, ...
            "DisplayName", "reference");
    end
    hold(ax, "off");

    xlabel(ax, "$M$", "Interpreter", "latex");
    ylabel(ax, "$\alpha$ [deg]", "Interpreter", "latex");
    title(ax, "Fit samples", "Interpreter", "latex");
    set(ax, "TickLabelInterpreter", "latex");
    grid(ax, "on");
    xlim(ax, finiteRange(param_mach_values, model.mach_range));
    ylim(ax, finiteRange(param_alpha_values, model.alpha_range));
    if include_testing || has_reference
        legend(ax, "Location", "south", "Interpreter", "latex", "FontSize", 7);
    end
end
