function f_eta = etaLComponentsToDetectedShockPdf(eta_l_components, x_values, ~)
    eta_l_components(~isfinite(eta_l_components) | eta_l_components < 0) = 0;
    if ismatrix(eta_l_components)
        eta_l_components = reshape(eta_l_components, [size(eta_l_components), 1]);
    end

    f_eta = zeros(size(eta_l_components, 1), size(eta_l_components, 2));
    for shock_idx = 1:size(eta_l_components, 3)
        f_eta = f_eta + etaToStreamwisePdf( ...
            eta_l_components(:, :, shock_idx), x_values);
    end
end
