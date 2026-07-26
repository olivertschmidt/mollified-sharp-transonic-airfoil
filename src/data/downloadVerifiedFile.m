function result = downloadVerifiedFile(url, destination, expected_md5, download_function)
%DOWNLOADVERIFIEDFILE Idempotently download a checksum-pinned file.
%
% download_function is an optional test seam with signature
% download_function(url, destination).

if nargin < 4
    download_function = [];
end
destination = string(destination);
expected_md5 = lower(string(expected_md5));
result = struct("status", "", "destination", destination, "md5", "");

if exist(destination, "file") == 2
    existing_md5 = fileMd5(destination);
    if existing_md5 == expected_md5
        result.status = "reused";
        result.md5 = existing_md5;
        fprintf("Reusing checksum-verified archive: %s\n", destination);
        return;
    end
    error("RAE2822:ExistingArchiveChecksumMismatch", ...
        ["Existing archive %s has MD5 %s, expected %s. Remove or rename " ...
        "the corrupt/incomplete file before retrying."], ...
        destination, existing_md5, expected_md5);
end

partial_file = destination + ".partial";
if exist(partial_file, "file") == 2
    delete(partial_file);
end
partial_cleanup = onCleanup(@() deleteIfPresent(partial_file));

fprintf("Downloading 2.6 GB archive to:\n  %s\n", destination);
fprintf("This is the only network-dependent step; the download is staged as .partial.\n");
if isempty(download_function)
    web_options = weboptions("Timeout", Inf);
    websave(partial_file, url, web_options);
else
    download_function(url, partial_file);
end

fprintf("Computing MD5 checksum...\n");
actual_md5 = fileMd5(partial_file);
if actual_md5 ~= expected_md5
    error("RAE2822:DownloadedArchiveChecksumMismatch", ...
        "Downloaded archive has MD5 %s, expected %s.", ...
        actual_md5, expected_md5);
end
movefile(partial_file, destination, "f");
clear partial_cleanup

result.status = "downloaded";
result.md5 = actual_md5;
end

function deleteIfPresent(path_value)
if exist(path_value, "file") == 2
    delete(path_value);
end
end
