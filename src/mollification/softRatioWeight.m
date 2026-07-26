function y = softRatioWeight(x, power_value)
    x = max(double(x), 0);
    if nargin < 2 || ~(isscalar(power_value) && isfinite(power_value) && power_value > 0)
        power_value = 1.5;
    end
    x_power = x .^ power_value;
    y = x_power ./ (1 + x_power);
    y(~isfinite(y)) = 0;
end
