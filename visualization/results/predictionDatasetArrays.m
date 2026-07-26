function [alpha_values, mach_values, sample_ids, n_samples] = predictionDatasetArrays(model, dataset_name)
    dataset_name = string(dataset_name);
    switch dataset_name
        case "testing"
            alpha_values = model.testing_alpha(:);
            mach_values = model.testing_mach(:);
            sample_ids = model.testing_sample_id(:);
            n_field_samples = size(model.p_cart_test, 1);
        otherwise
            alpha_values = model.training_alpha(:);
            mach_values = model.training_mach(:);
            sample_ids = model.training_sample_id(:);
            n_field_samples = size(model.p_cart_train, 1);
    end

    n_samples = min([numel(alpha_values), numel(mach_values), n_field_samples]);
    alpha_values = alpha_values(1:n_samples);
    mach_values = mach_values(1:n_samples);
    if numel(sample_ids) < n_samples
        padded_ids = (1:n_samples)';
        padded_ids(1:numel(sample_ids)) = sample_ids(:);
        sample_ids = padded_ids;
    else
        sample_ids = sample_ids(1:n_samples);
    end
end
