function is_match = scalarCacheValueMatches(cached_value, expected_value)
    cached_value = double(cached_value);
    expected_value = double(expected_value);
    is_match = isscalar(cached_value) && isfinite(cached_value) && ...
        isscalar(expected_value) && isfinite(expected_value) && ...
        abs(cached_value - expected_value) <= 10 * eps(max(abs(expected_value), 1));
end
