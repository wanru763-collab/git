function solverOpt = buildDefaultSolverOptions()
%BUILDDEFAULTSOLVEROPTIONS Build default nonlinear solver options.
%   Stage 1 only constructs option values. Newton iteration, Jacobian
%   construction, and line search are implemented in later stages.

solverOpt = struct();

solverOpt.maxNewton = 50;
solverOpt.alphaMin = 2^-20;
solverOpt.fdEps = 1e-6;

solverOpt.convOpt = struct();
solverOpt.convOpt.resTol = 1e-6;
solverOpt.convOpt.updateTol = 1e-6;

solverOpt.debug = struct();
solverOpt.debug.saveJacobianOnFailure = false;

end
