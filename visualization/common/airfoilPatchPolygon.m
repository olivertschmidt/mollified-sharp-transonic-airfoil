function [Xpoly, Ypoly] = airfoilPatchPolygon(Xaf, Yaf)
    Xaf = Xaf(:);
    Yaf = Yaf(:);
    valid = isfinite(Xaf) & isfinite(Yaf);
    Xaf = Xaf(valid);
    Yaf = Yaf(valid);

    if numel(Xaf) < 3
        Xpoly = Xaf;
        Ypoly = Yaf;
        return;
    end

    [~, i_le] = min(Xaf);
    x_max = max(Xaf);
    i_te_candidates = find(abs(Xaf - x_max) <= 10 * eps(max(abs(x_max), 1)));
    i_te_after_le = i_te_candidates(i_te_candidates > i_le);

    if isempty(i_te_after_le)
        Xpoly = Xaf;
        Ypoly = Yaf;
        return;
    end

    i_te = i_te_after_le(1);
    upper_x = Xaf(i_le:i_te);
    upper_y = Yaf(i_le:i_te);
    lower_x = [Xaf(i_le:-1:1); Xaf(i_te+1:end)];
    lower_y = [Yaf(i_le:-1:1); Yaf(i_te+1:end)];

    [lower_x, lower_y] = removeConsecutiveDuplicatePoints(lower_x, lower_y);
    Xpoly = [upper_x; flipud(lower_x)];
    Ypoly = [upper_y; flipud(lower_y)];
    [Xpoly, Ypoly] = removeConsecutiveDuplicatePoints(Xpoly, Ypoly);
end
