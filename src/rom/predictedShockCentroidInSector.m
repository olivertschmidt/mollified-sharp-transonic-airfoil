function is_inside = predictedShockCentroidInSector(sector_model, transform, Xq, Yq)
    is_inside = false;
    if ~isstruct(sector_model) || ~isfield(sector_model, "sector_mask") || ...
            isempty(sector_model.sector_mask) || ~isequal(size(sector_model.sector_mask), size(Xq)) || ...
            ~isstruct(transform) || ~isfield(transform, "centroid") || ...
            numel(transform.centroid) < 2 || ~all(isfinite(transform.centroid(1:2)))
        return;
    end

    x_nodes = Xq(:, 1);
    y_nodes = Yq(1, :)';
    centroid = double(transform.centroid(1:2));
    if isempty(x_nodes) || isempty(y_nodes) || ...
            any(~isfinite(x_nodes)) || any(~isfinite(y_nodes)) || ...
            centroid(1) < min(x_nodes) || centroid(1) > max(x_nodes) || ...
            centroid(2) < min(y_nodes) || centroid(2) > max(y_nodes)
        return;
    end

    [~, ix] = min(abs(x_nodes - centroid(1)));
    [~, iy] = min(abs(y_nodes - centroid(2)));
    sector_mask = logical(sector_model.sector_mask);
    is_inside = sector_mask(ix, iy);
end
