function f_eta = etaToStreamwisePdf(eta, x_values)
    x_values = x_values(:);
    eta_pdf_weight = etaPdfWeight(eta);
    f_eta = zeros(size(eta));
    for j = 1:size(eta_pdf_weight, 2)
        eta_mass = trapezoidIntegral1D(x_values, eta_pdf_weight(:, j));
        if isfinite(eta_mass) && eta_mass > eps
            f_eta(:, j) = eta_pdf_weight(:, j) / eta_mass;
        end
    end
end
