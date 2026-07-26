function errors = rowRelativeErrors(X, X_recon)
    denom = sqrt(sum(X.^2, 2));
    denom = max(denom, eps);
    errors = sqrt(sum((X - X_recon).^2, 2)) ./ denom;
end
