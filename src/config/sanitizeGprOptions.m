function options = sanitizeGprOptions( ...
    initial_length_scale, initial_sigma_fraction, sigma_lower_fraction, fix_hyperparameters, name_prefix)
    name_prefix_text = string(name_prefix);
    name_prefix_char = char(name_prefix_text);
    options = struct();
    options.initial_length_scale = sanitizeOptionalPositiveVector( ...
        initial_length_scale, name_prefix_text + "_initial_length_scale", 2);
    options.initial_sigma_fraction = sanitizeOptionalNonnegativeScalar( ...
        initial_sigma_fraction, name_prefix_text + "_initial_sigma_fraction");
    options.sigma_lower_fraction = sanitizeOptionalNonnegativeScalar( ...
        sigma_lower_fraction, name_prefix_text + "_sigma_lower_fraction");
    options.fix_hyperparameters = logical(fix_hyperparameters);
    if options.fix_hyperparameters && isempty(options.initial_length_scale)
        error("%s_fix_hyperparameters requires %s_initial_length_scale.", ...
            name_prefix_char, name_prefix_char);
    end
    if options.fix_hyperparameters && ~isempty(options.sigma_lower_fraction)
        warning("%s_sigma_lower_fraction is ignored because %s_fix_hyperparameters is true.", ...
            name_prefix_char, name_prefix_char);
        options.sigma_lower_fraction = [];
    end
end
