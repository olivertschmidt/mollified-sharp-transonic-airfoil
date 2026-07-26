function spacing = gridSpacingFromModel(model, direction)
    if direction == "x" && isfield(model, "dx") && isfinite(model.dx) && model.dx > 0
        spacing = model.dx;
    elseif direction == "y" && isfield(model, "dy") && isfinite(model.dy) && model.dy > 0
        spacing = model.dy;
    elseif direction == "x"
        spacing = median(abs(diff(model.Xq(:, 1))), "omitnan");
    else
        spacing = median(abs(diff(model.Yq(1, :))), "omitnan");
    end
    if ~(isfinite(spacing) && spacing > 0)
        spacing = 1;
    end
end
