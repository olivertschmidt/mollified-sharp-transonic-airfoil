function p_field = testingPressureField(model, sample_idx)
    p_field = reshape(double(model.p_cart_test(sample_idx, :)), size(model.Xq));
end
