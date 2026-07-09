function history = initHistory(model, idx, Nt)
%INITHISTORY Initialize the accepted-state history container.
%   history stores only time, z, and nSaved.

if ~isstruct(model) || ~isfield(model, "geometry")
    error("initHistory:invalidModel", "model.geometry is required.");
end
if ~isstruct(idx) || ~isscalar(idx) || ~isfield(idx, "nUnknown")
    error("initHistory:invalidIdx", "idx.nUnknown is required.");
end
if ~isscalar(Nt) || ~isnumeric(Nt) || ~isfinite(Nt) || Nt < 0 || Nt ~= round(Nt)
    error("initHistory:invalidNt", "Nt must be a nonnegative integer scalar.");
end

history = struct();
history.time = zeros(1, Nt + 1);
history.z = zeros(idx.nUnknown, Nt + 1);
history.nSaved = 0;

end
