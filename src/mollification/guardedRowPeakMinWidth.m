function width = guardedRowPeakMinWidth(options)
    width = 0;
    if isstruct(options) && isfield(options, "guarded_row_peak_min_width")
        width = double(options.guarded_row_peak_min_width);
    end
    if ~(isscalar(width) && isfinite(width) && width >= 0)
        width = 0;
    end
end
