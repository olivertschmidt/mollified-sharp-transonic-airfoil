function field_filled = fillMaskFromNearestSource(field, fill_mask, source_mask)
    field_filled = field;
    fill_mask = logical(fill_mask);
    source_mask = logical(source_mask) & isfinite(field_filled) & ~fill_mask;
    if ~any(fill_mask(:))
        field_filled(~isfinite(field_filled)) = 0;
        return;
    end

    if ~any(source_mask(:))
        field_filled(fill_mask) = 0;
        field_filled(~isfinite(field_filled)) = 0;
        return;
    end

    if exist("bwdist", "file") == 2
        [~, nearest_idx] = bwdist(source_mask);
        field_filled(fill_mask) = field_filled(nearest_idx(fill_mask));
    else
        [I, J] = ndgrid(1:size(field_filled, 1), 1:size(field_filled, 2));
        F = scatteredInterpolant( ...
            double(I(source_mask)), double(J(source_mask)), double(field_filled(source_mask)), ...
            "nearest", "nearest");
        field_filled(fill_mask) = F(double(I(fill_mask)), double(J(fill_mask)));
    end

    field_filled(~isfinite(field_filled)) = 0;
end
