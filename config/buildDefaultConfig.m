function config = buildDefaultConfig()
%BUILDDEFAULTCONFIG Build default run configuration for stage 1.
%   The configuration stores basic geometry, time, boundary, and output
%   parameters. Cross-sectional areas are intentionally not stored here;
%   buildModelGeometryAndGrid computes them from diameters.

config = struct();

config.N1 = 50;
config.N2 = 200;
config.N3 = 50;

config.L1 = 25.0e-3;
config.L2 = 79.0e-3;
config.L3 = 29.70e-3;

config.d1 = 2.324e-2;
config.d2 = 1.00e-4;
config.d3 = config.d1;

config.dt = 0.1;
config.tEnd = 700;
config.Nt = localComputeNt(config.dt, config.tEnd);

config.Q = 75.1e-6;
config.Tb = 1.3;
config.TInit = 1.3;
config.XInit = 0.046;
config.pCold0 = 613;

config.totalMass0 = [];
config.totalHe3Mass0 = [];

config.logEvery = 10;
config.saveOutput = true;
config.outputFile = "thermalFlush_result.mat";

end

function Nt = localComputeNt(dt, tEnd)
if ~isscalar(dt) || ~isnumeric(dt) || ~isfinite(dt) || dt <= 0
    error("buildDefaultConfig:invalidDt", "config.dt must be a positive finite scalar.");
end
if ~isscalar(tEnd) || ~isnumeric(tEnd) || ~isfinite(tEnd) || tEnd < 0
    error("buildDefaultConfig:invalidTEnd", "config.tEnd must be a nonnegative finite scalar.");
end

ntExact = tEnd / dt;
ntRound = round(ntExact);
tol = 100 * eps(max(1, abs(ntExact)));
if abs(ntExact - ntRound) > tol
    error("buildDefaultConfig:nonIntegerNt", "config.tEnd/config.dt must be an integer.");
end

Nt = ntRound;
end
