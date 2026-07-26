function field_filled = fillInvalidRegionInterpolated(field, invalid_mask, method)
    field_filled = field;
    fill_mask = logical(invalid_mask);
    source_mask = ~fill_mask & isfinite(field_filled);
    if ~any(fill_mask(:))
        field_filled(~isfinite(field_filled)) = 0;
        return;
    end
    if ~any(source_mask(:))
        field_filled(fill_mask) = 0;
        field_filled(~isfinite(field_filled)) = 0;
        return;
    end

    [I, J] = ndgrid(1:size(field_filled, 1), 1:size(field_filled, 2));
    method = char(string(method));
    try
        field_filled(fill_mask) = griddata( ...
            double(I(source_mask)), double(J(source_mask)), double(field_filled(source_mask)), ...
            double(I(fill_mask)), double(J(fill_mask)), method);
    catch
        scattered_method = method;
        if ~ismember(scattered_method, {'linear', 'nearest', 'natural'})
            scattered_method = 'linear';
        end
        F = scatteredInterpolant( ...
            double(I(source_mask)), double(J(source_mask)), double(field_filled(source_mask)), ...
            scattered_method, "none");
        field_filled(fill_mask) = F(double(I(fill_mask)), double(J(fill_mask)));
    end

    remaining_mask = fill_mask & ~isfinite(field_filled);
    if any(remaining_mask(:))
        nearest_filled = fillMaskFromNearestSource(field, remaining_mask, source_mask);
        field_filled(remaining_mask) = nearest_filled(remaining_mask);
    end
    field_filled(~isfinite(field_filled)) = 0;
end
