function p_local = enforceLocalEndpointMatch(p_local, p_left, p_right, x_seg)
    p_local(1) = p_left;
    if numel(p_local) < 2
        return;
    end
    span = x_seg(end) - x_seg(1);
    if ~(isfinite(span) && abs(span) > eps)
        p_local(end) = p_right;
        return;
    end
    endpoint_error = p_right - p_local(end);
    p_local = p_local + endpoint_error * (x_seg - x_seg(1)) / span;
    p_local(1) = p_left;
    p_local(end) = p_right;
end
