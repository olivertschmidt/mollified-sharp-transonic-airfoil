function [Xout, Yout] = removeConsecutiveDuplicatePoints(Xin, Yin)
    keep = true(size(Xin));
    if numel(Xin) > 1
        dx = diff(Xin);
        dy = diff(Yin);
        scale = max([max(abs(Xin)), max(abs(Yin)), 1]);
        keep(2:end) = hypot(dx, dy) > 100 * eps(scale);
    end
    Xout = Xin(keep);
    Yout = Yin(keep);
end
