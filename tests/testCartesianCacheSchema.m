function testCartesianCacheSchema()
%TESTCARTESIANCACHESCHEMA Prevent reuse of pre-adapter velocity caches.

directory = string(tempname);
mkdir(directory);
cleanup = onCleanup(@() rmdir(directory, "s"));
[Xq, Yq] = ndgrid(linspace(0, 1, 7), linspace(-1, 1, 5));
X = Xq(:)';
Y = Yq(:)';
P = X + Y;
M = ones(size(X));
raw_Vx = 2 * ones(size(X));
raw_Vy = 3 * ones(size(X));
[~, ~, cached_raw_Vx, cached_raw_Vy] = loadOrBuildCartesianSample( ...
    directory, "test", 1, 2, 0.7, "7x5", X, Y, P, M, ...
    raw_Vx, raw_Vy, Xq, Yq, 6.5e6, 1.46e-5);
assert(max(abs(cached_raw_Vx(:) - 2)) < 1e-12);
assert(max(abs(cached_raw_Vy(:) - 3)) < 1e-12);

files = dir(fullfile(directory, "*.mat"));
assert(isscalar(files));
cache = load(fullfile(files(1).folder, files(1).name), ...
    "cache_schema_version", "velocity_mapping_id", "raw_Vxq", "raw_Vyq");
contract = rae2822DataContract();
assert(uint32(cache.cache_schema_version) == contract.cache_schema_version);
assert(string(cache.velocity_mapping_id) == contract.mapping_id);
assert(isfield(cache, "raw_Vxq") && isfield(cache, "raw_Vyq"));
clear cleanup
end
