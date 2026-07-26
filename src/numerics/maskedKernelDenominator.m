function denominator = maskedKernelDenominator(g_sigma_operator, invalid_mask)
    valid = ~invalid_mask;
    denominator = conv2(double(valid), g_sigma_operator.kernel, 'same');
end
