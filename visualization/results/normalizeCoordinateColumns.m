function coords = normalizeCoordinateColumns(coords)
    for j = 1:size(coords, 2)
        scale = std(coords(:, j), 0, "omitnan");
        if ~(isfinite(scale) && scale > eps(max(abs(coords(:, j))) + 1))
            scale = 1;
        end
        coords(:, j) = coords(:, j) / scale;
    end
end
