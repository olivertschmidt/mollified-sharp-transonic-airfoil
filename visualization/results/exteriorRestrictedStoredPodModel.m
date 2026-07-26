function stored_pod = exteriorRestrictedStoredPodModel(model, exterior_mask)
    stored_pod = [];
    if ~isfield(model, "p_tilde_pod_model") || isempty(model.p_tilde_pod_model) || ...
            ~isfield(model.p_tilde_pod_model, "basis") || ...
            size(model.p_tilde_pod_model.basis, 2) < 3 || ...
            size(model.p_tilde_pod_model.basis, 1) ~= numel(exterior_mask)
        return;
    end
    stored_pod = struct();
    stored_pod.mean = double(model.p_tilde_pod_model.mean(exterior_mask));
    stored_pod.basis = double(model.p_tilde_pod_model.basis(exterior_mask, 1:3));
end
