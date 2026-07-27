function generate_all_publication_figures(options, reuse_saved_run)
%GENERATE_ALL_PUBLICATION_FIGURES Rebuild every publication figure from data.
%
%   generate_all_publication_figures
%   generate_all_publication_figures(options)
%   generate_all_publication_figures(options, true) % reuse output/publication_run.mat

figure_directory = fileparts(mfilename("fullpath"));
project_directory = fileparts(figure_directory);
addpath(genpath(fullfile(project_directory, "src")), "-begin");
addpath(genpath(fullfile(project_directory, "visualization")), "-begin");
addpath(figure_directory, "-begin");
rehash path

summary_file = string(which("summarizePublicationResults"));
if summary_file == "" || ~startsWith(summary_file, ...
        string(project_directory) + filesep)
    error("RAE2822:PublicationPathSetup", ...
        "Could not resolve summarizePublicationResults from the current " + ...
        "repository. Resolved file: %s", summary_file);
end
summarize_results = @summarizePublicationResults;

if nargin < 1 || isempty(options)
    options = publicationOptions();
end
if nargin < 2
    reuse_saved_run = false;
end

options.output.open_model_explorer = false;
options.output.open_decomposition_explorer = false;
options.output.open_error_figure = false;
options.output.show_gpr_surfaces = false;
options.output.show_manifold_comparison = false;
options.output.show_surface_error_figure = false;
options.output.show_indicator_integral_figure = false;
options.output.show_pod_diagnostics = false;
options.output.make_figure_handles_visible = false;
options.run.train_standard_baseline = true;
options.run.collect_testing_shock_features = true;
options.run.compute_errors = true;

output_directory = char(options.paths.output_directory);
if ~isAbsolutePath(output_directory)
    output_directory = char(resolveProjectPath(output_directory));
end
figure_output_directory = fullfile(output_directory, "publication_figures");
if ~exist(output_directory, "dir")
    mkdir(output_directory);
end
if ~exist(figure_output_directory, "dir")
    mkdir(figure_output_directory);
end

run_file = fullfile(output_directory, "publication_run.mat");
if reuse_saved_run && exist(run_file, "file") == 2
    fprintf("Loading %s\n", run_file);
    load(run_file, "model", "results", "artifacts");
    assertReusablePublicationRun(model, artifacts);
    summarize_results(model, results, true);
else
    [model, results, artifacts] = trainRAE2822Model(options);
    fprintf("Saving reusable publication data to %s\n", run_file);
    save(run_file, "model", "results", "artifacts", "-v7.3");
    summary = summarize_results(model, results, true);
    save(run_file, "summary", "-append");
end

generate_figure01_decomposition(model, artifacts, figure_output_directory);
generate_figure02_smoothing_width(model, artifacts, figure_output_directory);
generate_figure03_linewise_components(model, artifacts, figure_output_directory);
generate_figure04_sector_definition(model, artifacts, figure_output_directory);
generate_figure05_alignment_examples(model, artifacts, figure_output_directory);
generate_figure06_parameter_space(model, artifacts, figure_output_directory);
generate_figure07_pod_spectra_modes(model, artifacts, figure_output_directory);
generate_figure08_selected_predictions(model, artifacts, figure_output_directory);
generate_figure09_shock_features(model, results, artifacts, figure_output_directory);
generate_figure10_error_histograms(model, results, figure_output_directory);
generate_figure11_error_maps(model, results, figure_output_directory);
generate_figure12_standard_predictions(model, artifacts, figure_output_directory);

fprintf("Publication figures written to:\n  %s\n", figure_output_directory);
end

function assertReusablePublicationRun(model, artifacts)
contract = rae2822DataContract();
if ~isfield(model, "data_contract") || ...
        ~isfield(model.data_contract, "mapping_id") || ...
        string(model.data_contract.mapping_id) ~= contract.mapping_id
    error("RAE2822:StalePublicationRun", ...
        "Saved run is incompatible with the RAE2822 velocity data contract.");
end
if ~isfield(artifacts, "options") || ...
        ~isfield(artifacts.options, "publication") || ...
        artifacts.options.publication.version ~= uint32(1)
    error("RAE2822:UnpinnedPublicationRun", ...
        "Saved run was not created by publicationOptions.");
end
end
