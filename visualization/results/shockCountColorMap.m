function colors = shockCountColorMap(max_count)
    max_count = max(0, round(double(max_count)));
    palette = [
        0.70, 0.70, 0.70
        0.00, 0.45, 0.74
        0.85, 0.33, 0.10
        0.47, 0.67, 0.19
        0.49, 0.18, 0.56
        0.64, 0.08, 0.18
        0.30, 0.75, 0.93
        0.93, 0.69, 0.13
    ];
    n_colors = max_count + 1;
    if n_colors <= size(palette, 1)
        colors = palette(1:n_colors, :);
        return;
    end
    colors = zeros(n_colors, 3);
    colors(1:size(palette, 1), :) = palette;
    extra_count = n_colors - size(palette, 1);
    colors(size(palette, 1) + 1:end, :) = lines(extra_count);
end
