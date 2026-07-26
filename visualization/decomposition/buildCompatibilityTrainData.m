function train_data = buildCompatibilityTrainData( ...
    p_cart_train, p_tilde_train, s_raw_train, s_train, eta_train, eta_l_train, p_star_l_train, ...
    flow_ux_train, flow_uy_train, Alpha_train, Mach_train, ...
    Xq, Yq, dx, dy, grid_size)

    n_train = numel(Alpha_train);
    p = zeros([grid_size, n_train], "single");
    p_tilde = zeros([grid_size, n_train], "single");
    s_raw_field = zeros([grid_size, n_train], "single");
    s_field = zeros([grid_size, n_train], "single");
    eta = zeros([grid_size, n_train], "single");
    delta_p_eta = NaN(n_train, 1);

    for i = 1:n_train
        p_i = reshape(double(p_cart_train(i, :)), grid_size);
        p_tilde_i = reshape(double(p_tilde_train(i, :)), grid_size);
        s_raw_i = reshape(double(s_raw_train(i, :)), grid_size);
        s_i = reshape(double(s_train(i, :)), grid_size);
        eta_i = reshape(double(eta_train(i, :)), grid_size);
        p(:, :, i) = single(p_i);
        p_tilde(:, :, i) = single(p_tilde_i);
        s_raw_field(:, :, i) = single(s_raw_i);
        s_field(:, :, i) = single(s_i);
        eta(:, :, i) = single(eta_i);
        delta_p_eta(i) = estimateDeltaPEta(p_i, eta_i, dx, dy);
    end

    train_data = struct();
    train_data.alpha = Alpha_train(:);
    train_data.mach = Mach_train(:);
    train_data.p = p;
    train_data.p_tilde = p_tilde;
    train_data.s_raw = s_raw_field;
    train_data.s = s_field;
    train_data.eta = eta;
    train_data.eta_l_train = eta_l_train;
    train_data.p_star_l_train = p_star_l_train;
    train_data.flow_ux_train = flow_ux_train;
    train_data.flow_uy_train = flow_uy_train;
    train_data.delta_p_eta = delta_p_eta;
    train_data.x_grid = Xq;
    train_data.y_grid = Yq;
    train_data.dx = dx;
    train_data.dy = dy;
end
