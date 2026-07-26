function basis_t = extendedBasisFromCoefficients(C_train, Xc_target)
    if isempty(C_train) || isempty(Xc_target)
        basis_t = zeros(size(C_train, 2), size(Xc_target, 2));
        return;
    end
    coeff_gram = C_train' * C_train;
    if rcond(coeff_gram) > 1e-12
        basis_t = coeff_gram \ (C_train' * Xc_target);
    else
        basis_t = pinv(C_train) * Xc_target;
    end
    basis_t(~isfinite(basis_t)) = 0;
end
