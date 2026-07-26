function extracted_files = safeUnzipArchive(archive_file, destination)
%SAFEUNZIPARCHIVE Reject unsafe ZIP paths before extraction.

archive_file = string(archive_file);
destination = string(destination);
zip_file = java.util.zip.ZipFile(char(archive_file));
zip_cleanup = onCleanup(@() zip_file.close());
entries = zip_file.entries();
while entries.hasMoreElements()
    entry = entries.nextElement();
    name = string(entry.getName());
    normalized = replace(name, "\", "/");
    parts = split(normalized, "/");
    if startsWith(normalized, "/") || startsWith(normalized, "\\") || ...
            ~isempty(regexp(normalized, "^[A-Za-z]:", "once")) || ...
            any(parts == "..")
        error("RAE2822:UnsafeArchiveEntry", ...
            "Archive contains an unsafe path: %s", name);
    end
end
clear zip_cleanup

extracted_files = unzip(archive_file, destination);
end
