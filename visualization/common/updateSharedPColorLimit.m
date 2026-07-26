function updateSharedPColorLimit(axes_handles, varargin)
    values = [];
    for i = 1:numel(varargin)
        p_field = varargin{i};
        values = [values; p_field(isfinite(p_field))]; %#ok<AGROW>
    end
    setFiniteAxesCLim(axes_handles, symmetricPressureColorLimits(values));
end
