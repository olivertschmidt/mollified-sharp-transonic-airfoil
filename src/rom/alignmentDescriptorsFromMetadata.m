function descriptor_values = alignmentDescriptorsFromMetadata(metadata)
    % The major_axis descriptor is the shock-tangent axis.
    % The axis angle is stored as cos(2 theta), sin(2 theta) so the GPR sees a
    % continuous PCA-axis orientation instead of two independently averaged
    % Cartesian vector components.
    n_items = numel(metadata);
    descriptor_values = NaN(n_items, 6);
    for i = 1:n_items
        major_axis = normalizeDirection(metadata(i).major_axis, [0, 1]);
        theta = atan2(major_axis(2), major_axis(1));

        descriptor_values(i, :) = [ ...
            metadata(i).centroid(1), metadata(i).centroid(2), ...
            log(max(metadata(i).lambda_major, eps)), ...
            log(max(metadata(i).lambda_minor, eps)), ...
            cos(2 * theta), sin(2 * theta)];
    end
end
