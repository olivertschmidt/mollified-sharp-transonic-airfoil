function fraction = guardedRowPeakMinPeakFraction(options)
    fraction = 0.05;
    if isstruct(options) && isfield(options, "guarded_row_peak_min_peak_fraction")
        fraction = double(options.guarded_row_peak_min_peak_fraction);
    end
    if ~(isscalar(fraction) && isfinite(fraction) && fraction > 0)
        fraction = 0.05;
    end
end
