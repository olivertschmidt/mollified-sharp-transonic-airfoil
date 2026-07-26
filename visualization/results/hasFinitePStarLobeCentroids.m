function has_centroids = hasFinitePStarLobeCentroids(transform)
    has_centroids = false;
    if ~(isstruct(transform) && isfield(transform, "pstar_plus_centroid") && ...
            isfield(transform, "pstar_minus_centroid") && ...
            numel(transform.pstar_plus_centroid) >= 2 && ...
            numel(transform.pstar_minus_centroid) >= 2)
        return;
    end
    centroid_values = [transform.pstar_plus_centroid(1:2); transform.pstar_minus_centroid(1:2)];
    has_centroids = all(isfinite(centroid_values(:)));
end
