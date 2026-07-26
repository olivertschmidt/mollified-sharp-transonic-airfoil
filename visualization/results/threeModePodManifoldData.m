function pod_data = threeModePodManifoldData(snapshot_matrix, stored_pod)
    X = double(snapshot_matrix);
    X(~isfinite(X)) = 0;
    mean_snapshot = mean(X, 1);
    Xc = X - mean_snapshot;
    [~, S, V] = svd(Xc, "econ");
    singular_values = diag(S);
    n_energy = min(3, numel(singular_values));
    if n_energy > 0
        energy3 = sum(singular_values(1:n_energy).^2) / max(sum(singular_values.^2), eps);
    else
        energy3 = NaN;
    end

    if ~isempty(stored_pod) && isfield(stored_pod, "basis") && size(stored_pod.basis, 2) >= 3
        basis = normalizeColumns(stored_pod.basis(:, 1:3));
        Xc_project = X - stored_pod.mean(:)';
        coords = Xc_project * basis;
    else
        basis = V(:, 1:min(3, size(V, 2)));
        coords = Xc * basis;
    end
    coords = normalizeCoordinateColumns(coords(:, 1:min(3, size(coords, 2))));

    pod_data = struct();
    pod_data.coords = coords;
    pod_data.singular_values = singular_values;
    pod_data.energy3 = energy3;
end
