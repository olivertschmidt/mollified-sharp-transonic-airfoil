function eta_pdf_weight = etaPdfWeight(eta_values)
    eta_pdf_weight = eta_values;
    eta_pdf_weight(~isfinite(eta_pdf_weight) | eta_pdf_weight < 0) = 0;
    eta_pdf_weight = min(eta_pdf_weight, 1);
end
