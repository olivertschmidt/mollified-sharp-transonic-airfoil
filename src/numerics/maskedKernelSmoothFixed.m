function Fs = maskedKernelSmoothFixed(F, g_sigma_operator, denominator, invalid_mask)
    valid = isfinite(F) & ~invalid_mask;
    F0 = F;
    F0(~valid) = 0;

    numerator = conv2(F0, g_sigma_operator.kernel, 'same');

    Fs = F;
    good = denominator > eps;
    Fs(good) = numerator(good) ./ denominator(good);
    Fs(~good) = 0;
    Fs(invalid_mask) = 0;
end
