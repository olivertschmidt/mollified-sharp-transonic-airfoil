function direction = orientVectorToReference(direction, reference)
    direction = normalizeDirection(direction, normalizeDirection(reference, [1, 0]));
    reference = normalizeDirection(reference, direction);
    if all(isfinite(direction)) && all(isfinite(reference)) && dot(direction, reference) < 0
        direction = -direction;
    end
end
