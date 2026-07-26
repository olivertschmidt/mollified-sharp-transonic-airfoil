function p_field = trainingPressureField(model, sample_idx)
    p_field = reshape(double(model.p_cart_train(sample_idx, :)), size(model.Xq));
end
