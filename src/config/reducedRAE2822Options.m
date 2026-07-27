function options = reducedRAE2822Options()
%REDUCEDRAE2822OPTIONS Fast, non-production RAE2822 demonstration settings.

options = shockMollifiedPODDefaults();
options.grid.n = 45;
options.run.maximum_training_samples = 60;
options.run.maximum_testing_samples = 12;
options.run.collect_testing_shock_features = false;
options.output.open_model_explorer = false;
options.output.open_decomposition_explorer = false;
options.output.open_error_figure = false;
options.output.show_pod_diagnostics = false;
options.output.make_figure_handles_visible = true;
end
