function state = unpackState(z, model, idx)
%UNPACKSTATE Unpack the global unknown vector into primary state fields.
%   The returned state contains only cell T/p/X and face vn/vs.

localValidateInputs(z, model, idx);

nPart = numel(model.geometry);
template = struct();
template.cell = struct("T", [], "p", [], "X", []);
template.face = struct("vn", [], "vs", []);
state = repmat(template, nPart, 1);

z = z(:);
for k = 1:nPart
    state(k).cell.T = z(idx.part(k).T);
    state(k).cell.p = z(idx.part(k).p);
    state(k).cell.X = z(idx.part(k).X);
    state(k).face.vn = z(idx.part(k).vn);
    state(k).face.vs = z(idx.part(k).vs);
end

end

function localValidateInputs(z, model, idx)
if ~isnumeric(z) || numel(z) ~= idx.nUnknown
    error("unpackState:invalidZLength", ...
        "z must contain idx.nUnknown numeric values.");
end
if any(~isfinite(z(:)))
    error("unpackState:nonfiniteZ", "z contains NaN or Inf.");
end
if ~isstruct(model) || ~isfield(model, "geometry")
    error("unpackState:invalidModel", "model.geometry is required.");
end
if ~isstruct(idx) || ~isscalar(idx) || ~isfield(idx, "nUnknown") || ~isfield(idx, "part")
    error("unpackState:invalidIdx", "idx must be a scalar struct with nUnknown and part.");
end
if numel(idx.part) ~= numel(model.geometry)
    error("unpackState:partCountMismatch", ...
        "idx.part count must match model.geometry count.");
end
end
