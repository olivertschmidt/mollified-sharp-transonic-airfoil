function selection = limitLogicalSelection(selection, maximum_count)
%LIMITLOGICALSELECTION Retain an evenly spaced subset for development runs.

selection = logical(selection(:));
if isempty(maximum_count) || isinf(maximum_count)
    return;
end
maximum_count = max(0, floor(double(maximum_count)));
indices = find(selection);
if numel(indices) <= maximum_count
    return;
end
positions = unique(round(linspace(1, numel(indices), maximum_count)));
selection(:) = false;
selection(indices(positions)) = true;
end
