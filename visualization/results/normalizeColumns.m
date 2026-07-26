function A = normalizeColumns(A)
    for j = 1:size(A, 2)
        col_norm = norm(A(:, j));
        if isfinite(col_norm) && col_norm > eps
            A(:, j) = A(:, j) / col_norm;
        end
    end
end
