function digest = fileMd5(file_name)
%FILEMD5 Compute a lowercase MD5 digest without loading the file at once.

file_name = string(file_name);
fid = fopen(file_name, "rb");
if fid < 0
    error("RAE2822:ChecksumOpenFailed", ...
        "Could not open %s for checksum calculation.", file_name);
end
file_cleanup = onCleanup(@() fclose(fid));

message_digest = java.security.MessageDigest.getInstance("MD5");
while true
    bytes = fread(fid, 8 * 1024 * 1024, "*uint8");
    if isempty(bytes)
        break;
    end
    message_digest.update(bytes);
end
raw_digest = typecast(message_digest.digest(), "uint8");
digest = lower(string(reshape(dec2hex(raw_digest, 2).', 1, [])));
clear file_cleanup
end
