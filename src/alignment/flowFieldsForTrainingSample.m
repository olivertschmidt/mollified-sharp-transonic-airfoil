function [flow_ux, flow_uy] = flowFieldsForTrainingSample( ...
        flow_ux_train, flow_uy_train, sample_idx, Xq)
    flow_ux = [];
    flow_uy = [];
    if isempty(flow_ux_train) || isempty(flow_uy_train)
        return;
    end
    if sample_idx < 1 || sample_idx > size(flow_ux_train, 1) || ...
            sample_idx > size(flow_uy_train, 1)
        return;
    end
    flow_ux = reshape(double(flow_ux_train(sample_idx, :)), size(Xq));
    flow_uy = reshape(double(flow_uy_train(sample_idx, :)), size(Xq));
end
