function p_field = pressureFieldForTrainingSample( ...
        p_cart_train, sample_idx, Xq, sample_region_mask)
    p_field = [];
    if isempty(p_cart_train) || sample_idx < 1 || sample_idx > size(p_cart_train, 1)
        return;
    end
    p_field = reshape(double(p_cart_train(sample_idx, :)), size(Xq));
    p_field(~sample_region_mask | ~isfinite(p_field)) = NaN;
end
