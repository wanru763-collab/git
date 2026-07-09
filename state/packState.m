function z = packState(state, model, idx)
%PACKSTATE Pack the primary state fields into the global unknown vector.
%   Only T, p, X, vn, and vs are packed. No derived quantities are computed.

localValidateModelAndIdx(model, idx);

nPart = numel(model.geometry);
if ~isstruct(state) || numel(state) ~= nPart
    error("packState:invalidState", ...
        "state must be a struct array with one element per model part.");
end

z = zeros(idx.nUnknown, 1);

for k = 1:nPart
    Nk = model.geometry(k).N;
    localValidateStatePart(state(k), Nk, k);

    z(idx.part(k).T) = state(k).cell.T(:);
    z(idx.part(k).p) = state(k).cell.p(:);
    z(idx.part(k).X) = state(k).cell.X(:);
    z(idx.part(k).vn) = state(k).face.vn(:);
    z(idx.part(k).vs) = state(k).face.vs(:);
end

if numel(z) ~= idx.nUnknown || ~iscolumn(z)
    error("packState:invalidZShape", ...
        "Packed z must be idx.nUnknown-by-1.");
end
if any(~isfinite(z))
    error("packState:nonfiniteZ", "Packed z contains NaN or Inf.");
end

end

function localValidateModelAndIdx(model, idx)
if ~isstruct(model) || ~isfield(model, "geometry")
    error("packState:invalidModel", "model.geometry is required.");
end
if ~isstruct(idx) || ~isscalar(idx) || ~isfield(idx, "nUnknown") || ~isfield(idx, "part")
    error("packState:invalidIdx", "idx must be a scalar struct with nUnknown and part.");
end
if numel(idx.part) ~= numel(model.geometry)
    error("packState:partCountMismatch", ...
        "idx.part count must match model.geometry count.");
end
end

function localValidateStatePart(partState, Nk, k)
if ~isfield(partState, "cell") || ~isfield(partState, "face")
    error("packState:missingStateFields", ...
        "state(%d) must contain cell and face fields.", k);
end

localAssertOnlyFields(partState.cell, ["T", "p", "X"], sprintf("state(%d).cell", k));
localAssertOnlyFields(partState.face, ["vn", "vs"], sprintf("state(%d).face", k));

localAssertVector(partState.cell.T, Nk, sprintf("state(%d).cell.T", k));
localAssertVector(partState.cell.p, Nk, sprintf("state(%d).cell.p", k));
localAssertVector(partState.cell.X, Nk, sprintf("state(%d).cell.X", k));
localAssertVector(partState.face.vn, Nk + 1, sprintf("state(%d).face.vn", k));
localAssertVector(partState.face.vs, Nk + 1, sprintf("state(%d).face.vs", k));
end

function localAssertOnlyFields(s, allowed, context)
if ~isstruct(s) || numel(s) ~= 1
    error("packState:invalidNestedStruct", "%s must be a scalar struct.", context);
end

actual = string(fieldnames(s));
if ~isequal(sort(actual), sort(allowed(:)))
    error("packState:unexpectedStateField", ...
        "%s must contain only fields: %s.", context, strjoin(allowed, ", "));
end
end

function localAssertVector(value, nExpected, context)
if ~isnumeric(value) || numel(value) ~= nExpected
    error("packState:invalidVectorLength", ...
        "%s must contain %d numeric values.", context, nExpected);
end
if any(~isfinite(value(:)))
    error("packState:nonfiniteState", "%s contains NaN or Inf.", context);
end
end
