function varargout = interpolateFieldsToGrid(X, Y, Xq, Yq, varargin)
    Xv = X(:);
    Yv = Y(:);
    valid = isfinite(Xv) & isfinite(Yv);
    field_values = cell(1, numel(varargin));
    for k = 1:numel(varargin)
        field_values{k} = varargin{k}(:);
        valid = valid & isfinite(field_values{k});
    end

    F = scatteredInterpolant( ...
        Xv(valid), Yv(valid), field_values{1}(valid), "natural", "nearest");
    varargout = cell(1, numel(varargin));
    varargout{1} = F(Xq, Yq);
    for k = 2:numel(varargin)
        F.Values = field_values{k}(valid);
        varargout{k} = F(Xq, Yq);
    end
end
