function enabled = isFigureHandleExposureEnabled(option)
    enabled = true;
    if nargin < 1 || isempty(option)
        return;
    end
    if isstruct(option)
        if isfield(option, "make_figure_handles_visible")
            enabled = logical(option.make_figure_handles_visible);
        end
        return;
    end
    if (islogical(option) || isnumeric(option)) && isscalar(option)
        enabled = logical(option);
        return;
    end
    option = lower(strtrim(string(option)));
    enabled = any(option == ["true", "on", "yes", "1"]);
end
