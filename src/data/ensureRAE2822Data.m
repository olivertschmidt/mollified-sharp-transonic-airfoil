function [data_root, report] = ensureRAE2822Data(options)
%ENSURERAE2822DATA Locate, validate, or prepare the Catalani RAE2822 data.
%
% Prepared MAT files are reused without network access. If either file is
% absent and options.data.auto_download is true, the single authoritative
% Zenodo archive is downloaded, checksum-verified, safely extracted, and
% converted by tools/prepare_rae2822_data.py.

if nargin < 1 || isempty(options)
    options = shockMollifiedPODDefaults();
end
[data_root, root_source] = resolveRAE2822DataRoot(options.paths.data_root);
data_root = string(data_root);
contract = rae2822DataContract();

[is_ready, validation] = validatePreparedRAE2822Data( ...
    data_root, options.paths.training_file, options.paths.testing_file);
if is_ready
    report = struct( ...
        "status", "reused", ...
        "data_root", data_root, ...
        "root_source", root_source, ...
        "source_record", contract.source_record, ...
        "validation", validation);
    fprintf("RAE2822 data root (%s): %s\n", root_source, data_root);
    return;
end

if ~options.data.auto_download
    error("RAE2822:DataUnavailable", ...
        ["Prepared RAE2822 data were not found at %s. Set " ...
        "options.paths.data_root, set SMPOD_DATA_ROOT, or enable " ...
        "options.data.auto_download. Source: %s"], ...
        data_root, contract.source_record);
end

if exist(data_root, "dir") ~= 7
    mkdir(data_root);
end
assertPreparationDiskSpace(data_root, ...
    contract.minimum_preparation_free_space_bytes);

archive_file = fullfile(data_root, "data.zip");
fprintf("Preparing the Catalani RAE2822 database from:\n  %s\n", ...
    contract.source_record);
source_directory = findExtractedSourceDirectory(data_root);
extract_cleanup = [];
if strlength(source_directory) > 0
    fprintf("Reusing already extracted NumPy source files: %s\n", ...
        source_directory);
else
    download_function = [];
    if isfield(options.data, "download_function")
        download_function = options.data.download_function;
    end
    downloadVerifiedFile(contract.archive_url, archive_file, ...
        contract.archive_md5, download_function);

    extract_directory = string(tempname(data_root));
    mkdir(extract_directory);
    extract_cleanup = onCleanup( ...
        @() removeTemporaryDirectory(extract_directory));
    fprintf("Extracting verified archive...\n");
    safeUnzipArchive(archive_file, extract_directory);
    source_directory = findExtractedSourceDirectory(extract_directory);
    if strlength(source_directory) == 0
        error("RAE2822:ArchiveContentsMissing", ...
            "Verified archive does not contain the three expected NPY files.");
    end
end

fprintf("Converting NumPy dictionaries to MATLAB MAT files...\n");
prepareRAE2822MatFiles(source_directory, data_root, ...
    options.data.python_executable);

[is_ready, validation] = validatePreparedRAE2822Data( ...
    data_root, options.paths.training_file, options.paths.testing_file);
if ~is_ready
    error("RAE2822:PreparationFailed", ...
        "Prepared files failed validation: %s", validation.message);
end
if ~options.data.keep_download_archive && exist(archive_file, "file") == 2
    delete(archive_file);
end

report = struct( ...
    "status", "downloaded_and_prepared", ...
    "data_root", data_root, ...
    "root_source", root_source, ...
    "source_record", contract.source_record, ...
    "validation", validation);
fprintf("RAE2822 preparation complete: %s\n", data_root);
if ~isempty(extract_cleanup)
    clear extract_cleanup
end
end

function assertPreparationDiskSpace(directory, required_bytes)
try
    usable_bytes = uint64(java.io.File(char(directory)).getUsableSpace());
catch
    warning("RAE2822:DiskSpaceUnavailable", ...
        "Could not determine free disk space; continuing preparation.");
    return;
end
if usable_bytes < required_bytes
    error("RAE2822:InsufficientDiskSpace", ...
        ["RAE2822 preparation requires approximately %.1f GB free at %s; " ...
        "only %.1f GB are available."], ...
        double(required_bytes) / 1e9, directory, double(usable_bytes) / 1e9);
end
end

function removeTemporaryDirectory(directory)
if exist(directory, "dir") == 7
    rmdir(directory, "s");
end
end

function source_directory = findExtractedSourceDirectory(root_directory)
candidates = [string(root_directory), ...
    string(fullfile(root_directory, "data"))];
required = ["airfoil.npy", "db_cyc.npy", "db_random.npy"];
source_directory = "";
for candidate = candidates
    present = arrayfun(@(name) exist(fullfile(candidate, name), "file") == 2, ...
        required);
    if all(present)
        source_directory = candidate;
        return;
    end
end
end
