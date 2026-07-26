function index = testingIndexBySampleId(artifacts, sample_id)
%TESTINGINDEXBYSAMPLEID Return the retained-set index of a database sample.

index = find(double(artifacts.testing.sample_id(:)) == sample_id, 1);
if isempty(index)
    error("Testing sample ID %d is not present in the retained database.", ...
        sample_id);
end
end
