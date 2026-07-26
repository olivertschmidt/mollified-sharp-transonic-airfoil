function cmap = publicationDivergingMap(n)
%PUBLICATIONDIVERGINGMAP Blue-white-red map used for signed fields.

if nargin < 1
    n = 256;
end
x = linspace(0, 1, n)';
anchors_x = [0; 0.5; 1];
anchors = [0.10, 0.30, 0.80; 1, 1, 1; 0.80, 0.15, 0.10];
cmap = [ ...
    interp1(anchors_x, anchors(:, 1), x), ...
    interp1(anchors_x, anchors(:, 2), x), ...
    interp1(anchors_x, anchors(:, 3), x)];
end
