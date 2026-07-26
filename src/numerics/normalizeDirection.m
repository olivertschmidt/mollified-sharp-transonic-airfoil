function direction = normalizeDirection(direction, fallback)
    direction = double(direction);
    if numel(direction) ~= 2 || ~all(isfinite(direction)) || norm(direction) <= eps
        direction = fallback;
    else
        direction = direction(:)' / norm(direction);
    end
end
