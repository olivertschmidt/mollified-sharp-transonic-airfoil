function direction = orientVectorByXSign(direction, x_sign)
    if isfinite(direction(1)) && direction(1) * x_sign < 0
        direction = -direction;
    end
end
