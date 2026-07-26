function presence_model = trainShockPresenceGprModel( ...
    Alpha_train, Mach_train, has_shock_samples, display_name, gpr_options)
    if nargin < 5 || isempty(gpr_options)
        gpr_options = defaultGprOptions();
    end

    fprintf("Training %s shock-presence GPR on %d retained samples.\n", ...
        display_name, numel(has_shock_samples));
    presence_model = struct();
    presence_model.display_name = display_name;
    presence_model.threshold = 0.5;
    response = double(has_shock_samples(:));
    presence_model.training_params = [Alpha_train(:), Mach_train(:)];
    presence_model.training_response = response;
    presence_model.gpr_options = gpr_options;
    if numel(unique(response)) < 2
        fprintf("  %s shock presence is constant (%g); shock-presence GPR settings are unused for this sector.\n", ...
            display_name, response(1));
        presence_model.gpr_model = [];
        presence_model.constant_score = response(1);
    else
        fprintf("  %s\n", gprOptionsLabel(gpr_options, "Shock-presence GPR"));
        presence_model.gpr_model = fitConfiguredGpr( ...
            presence_model.training_params, response, gpr_options);
        presence_model.constant_score = NaN;
    end
end
