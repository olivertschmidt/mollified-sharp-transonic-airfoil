function testVerifiedDownload()
%TESTVERIFIEDDOWNLOAD Exercise mock download, checksum, and reuse offline.

directory = string(tempname);
mkdir(directory);
cleanup = onCleanup(@() rmdir(directory, "s"));
source = fullfile(directory, "source.bin");
fid = fopen(source, "wb");
assert(fid >= 0);
fwrite(fid, uint8('abc'), "uint8");
fclose(fid);

assert(fileMd5(source) == "900150983cd24fb0d6963f7d28e17f72");
destination = fullfile(directory, "download.bin");
mock = @(~, target) copyfile(source, target);
first = downloadVerifiedFile( ...
    "mock://rae2822", destination, ...
    "900150983cd24fb0d6963f7d28e17f72", mock);
second = downloadVerifiedFile( ...
    "mock://rae2822", destination, ...
    "900150983cd24fb0d6963f7d28e17f72", mock);
assert(first.status == "downloaded");
assert(second.status == "reused");

archive = fullfile(directory, "fixture.zip");
zip(archive, "source.bin", directory);
extract_directory = fullfile(directory, "extracted");
mkdir(extract_directory);
safeUnzipArchive(archive, extract_directory);
assert(isfile(fullfile(extract_directory, "source.bin")));
clear cleanup
end
