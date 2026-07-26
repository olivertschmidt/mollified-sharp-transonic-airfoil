function direction = orientVectorByYSign(direction, y_sign)
    if isfinite(direction(2)) && direction(2) * y_sign < 0
        direction = -direction;
    end
end
