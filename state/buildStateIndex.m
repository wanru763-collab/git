function idx = buildStateIndex(model)
%BUILDSTATEINDEX Build global unknown indices for T, p, X, vn, and vs.
%   idx is a scalar struct. Per-part indices are stored in idx.part(k).

if nargin ~= 1 || ~isstruct(model) || ~isfield(model, "geometry")
    error("buildStateIndex:invalidModel", ...
        "model with field geometry is required.");
end

nPart = numel(model.geometry);
if nPart ~= 3
    error("buildStateIndex:invalidPartCount", ...
        "The formal model must contain exactly three parts.");
end

idx = struct();
idx.nPart = nPart;
idx.part = repmat(struct( ...
    "T", [], "p", [], "X", [], "vn", [], "vs", [], ...
    "range", [], "nBlock", []), 1, nPart);

cursor = 0;
for k = 1:nPart
    if ~isfield(model.geometry(k), "N")
        error("buildStateIndex:missingN", ...
            "model.geometry(%d).N is required.", k);
    end
    Nk = model.geometry(k).N;
    if ~isscalar(Nk) || ~isnumeric(Nk) || ~isfinite(Nk) || Nk <= 0 || Nk ~= round(Nk)
        error("buildStateIndex:invalidN", ...
            "model.geometry(%d).N must be a positive integer.", k);
    end

    blockStart = cursor + 1;

    idx.part(k).T = cursor + (1:Nk).';
    cursor = cursor + Nk;

    idx.part(k).p = cursor + (1:Nk).';
    cursor = cursor + Nk;

    idx.part(k).X = cursor + (1:Nk).';
    cursor = cursor + Nk;

    idx.part(k).vn = cursor + (1:(Nk + 1)).';
    cursor = cursor + Nk + 1;

    idx.part(k).vs = cursor + (1:(Nk + 1)).';
    cursor = cursor + Nk + 1;

    idx.part(k).range = (blockStart:cursor).';
    idx.part(k).nBlock = numel(idx.part(k).range);
end

idx.nUnknown = cursor;

localValidateIndex(idx);

end

function localValidateIndex(idx)
if ~isscalar(idx) || ~isstruct(idx) || ~isfield(idx, "nUnknown") || ~isfield(idx, "part")
    error("buildStateIndex:invalidIdxShape", ...
        "idx must be a scalar struct with fields nUnknown and part.");
end

allIdx = [];
for k = 1:numel(idx.part)
    localAssertColumn(idx.part(k).T, "T", k);
    localAssertColumn(idx.part(k).p, "p", k);
    localAssertColumn(idx.part(k).X, "X", k);
    localAssertColumn(idx.part(k).vn, "vn", k);
    localAssertColumn(idx.part(k).vs, "vs", k);
    localAssertColumn(idx.part(k).range, "range", k);

    allIdx = [allIdx; idx.part(k).T; idx.part(k).p; idx.part(k).X; ...
        idx.part(k).vn; idx.part(k).vs]; %#ok<AGROW>

    if idx.part(k).nBlock ~= numel(idx.part(k).range)
        error("buildStateIndex:nBlockMismatch", ...
            "idx.part(%d).nBlock must equal numel(range).", k);
    end
end

if ~isequal(sort(allIdx(:)), (1:idx.nUnknown).')
    error("buildStateIndex:indexCoverageFailure", ...
        "idx entries must cover 1:idx.nUnknown without repeats or gaps.");
end

if idx.part(1).nBlock ~= 252 || idx.part(2).nBlock ~= 1002 || ...
        idx.part(3).nBlock ~= 252 || idx.nUnknown ~= 1506
    error("buildStateIndex:formalSizeMismatch", ...
        "Formal stage 1 index sizes must be 252, 1002, 252, and 1506.");
end
end

function localAssertColumn(value, name, k)
if ~isnumeric(value) || ~iscolumn(value)
    error("buildStateIndex:notColumn", ...
        "idx.part(%d).%s must be a numeric column vector.", k, name);
end
end
