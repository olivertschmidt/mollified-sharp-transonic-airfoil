function mode = sanitizeAirfoilInteriorFieldMode(mode)
    mode = lower(strtrim(string(mode)));
    if strlength(mode) == 0
        mode = "nearest";
    end
    if mode == "nearest_neighbor" || mode == "nearest_neighbour" || mode == "fill"
        mode = "nearest";
    elseif mode == "none" || mode == "off"
        mode = "zero";
    end
    mode = string(validatestring(char(mode), ...
        {'nearest', 'linear', 'natural', 'cubic', 'v4', 'zero'}));
end
