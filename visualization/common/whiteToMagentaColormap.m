function cmap = whiteToMagentaColormap(n)
    if nargin < 1
        n = 256;
    end
    t = linspace(0, 1, n)';
    cmap = [ones(n, 1), 1 - t, ones(n, 1)];
end
