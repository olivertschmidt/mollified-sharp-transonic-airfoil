function [starts, stops] = contiguousTrueRuns(mask)
    mask = logical(mask(:)');
    edges = diff([false, mask, false]);
    starts = find(edges == 1);
    stops = find(edges == -1) - 1;
end
