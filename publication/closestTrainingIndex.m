function index = closestTrainingIndex(artifacts, alpha, mach)
%CLOSESTTRAININGINDEX Locate a training sample in normalized parameter space.

da = (double(artifacts.training.alpha(:)) - alpha) / 9;
dm = (double(artifacts.training.mach(:)) - mach) / 0.9;
[~, index] = min(da.^2 + dm.^2);
end
