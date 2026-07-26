function train_integral = shockIndicatorIntegralsForSummary(model)
    cell_area = gridSpacingFromModel(model, "x") * gridSpacingFromModel(model, "y");
    train_integral = NaN(numel(model.training_alpha), 1);
    if isfield(model, "s_train") && ~isempty(model.s_train)
        n_train = min(numel(train_integral), size(model.s_train, 1));
        for i = 1:n_train
            s_i = reshape(double(model.s_train(i, :)), size(model.Xq));
            s_i(~isfinite(s_i) | s_i < 0) = 0;
            train_integral(i) = cell_area * sum(s_i(:), "omitnan");
        end
    end
end
