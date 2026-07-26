function [mach_mesh, alpha_mesh, query_params] = gprSummaryParameterGrid(model)
    mach_nodes = linspace(model.mach_range(1), model.mach_range(2), 90);
    alpha_nodes = linspace(model.alpha_range(1), model.alpha_range(2), 90);
    [mach_mesh, alpha_mesh] = meshgrid(mach_nodes, alpha_nodes);
    query_params = [alpha_mesh(:), mach_mesh(:)];
end
