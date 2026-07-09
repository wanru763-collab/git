function monitorOpt = buildDefaultMonitorOptions(solverOpt)
%BUILDDEFAULTMONITOROPTIONS Build default monitor options.
%   Stage 1 only constructs the option structure. Monitor diagnostics are
%   implemented in a later stage.

if nargin ~= 1 || ~isstruct(solverOpt) || ~isfield(solverOpt, "convOpt")
    error("buildDefaultMonitorOptions:invalidInput", ...
        "solverOpt with field convOpt is required.");
end
if ~isfield(solverOpt.convOpt, "resTol")
    error("buildDefaultMonitorOptions:missingResTol", ...
        "solverOpt.convOpt.resTol is required.");
end

monitorOpt = struct();
monitorOpt.stateTol = struct();
monitorOpt.stateTol.T = 1e-12;
monitorOpt.stateTol.p = 1e-8;
monitorOpt.stateTol.X = 1e-14;

monitorOpt.totalMassTol = solverOpt.convOpt.resTol;
monitorOpt.massCompareTol = 1000 * eps;

end
