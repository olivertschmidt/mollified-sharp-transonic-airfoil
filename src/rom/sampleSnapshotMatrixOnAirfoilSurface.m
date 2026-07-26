function surface_matrix = sampleSnapshotMatrixOnAirfoilSurface(snapshot_matrix, field_size, context)
    X = double(snapshot_matrix);
    X(~isfinite(X)) = 0;
    n_snapshots = size(X, 1);
    n_surface = numel(context.x_sample);
    surface_matrix = zeros(n_snapshots, n_surface);
    for i = 1:n_snapshots
        field = reshape(X(i, :), field_size);
        surface_matrix(i, :) = samplePressureFieldOnAirfoilSurface(field, context);
    end
end
