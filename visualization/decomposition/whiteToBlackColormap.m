function cmap = whiteToBlackColormap(n)
    if nargin < 1
        n = 256;
    end
    t = linspace(0, 1, n)';
    cmap = [1 - t, 1 - t, 1 - t];
end
