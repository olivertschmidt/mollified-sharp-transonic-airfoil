function s = normalizeRawSField(s_score, shock_ref, s_floor, ~)
    s = min(max(s_score / shock_ref, 0), 1);
    s(s < s_floor) = 0;
    s(~isfinite(s)) = 0;
end
