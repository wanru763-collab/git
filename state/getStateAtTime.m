function state = getStateAtTime(history, tQuery, model, idx)
%GETSTATEATTIME Return the saved state nearest to tQuery.
%   This is a history lookup helper. It does not interpolate or recompute
%   derived quantities.

localValidateHistory(history, idx);

if ~isscalar(tQuery) || ~isnumeric(tQuery) || ~isfinite(tQuery)
    error("getStateAtTime:invalidTimeQuery", ...
        "tQuery must be a finite scalar.");
end
if history.nSaved < 1
    error("getStateAtTime:noSavedState", ...
        "history contains no saved states.");
end

[~, saveId] = min(abs(history.time(1:history.nSaved) - tQuery));
state = unpackState(history.z(:, saveId), model, idx);

end

function localValidateHistory(history, idx)
localAssertOnlyFields(history, ["time", "z", "nSaved"], "history");

if size(history.z, 1) ~= idx.nUnknown
    error("getStateAtTime:historyRowMismatch", ...
        "history.z row count must equal idx.nUnknown.");
end
if ~isrow(history.time) || numel(history.time) ~= size(history.z, 2)
    error("getStateAtTime:historyTimeMismatch", ...
        "history.time must be a row vector with one entry per history.z column.");
end
if ~isscalar(history.nSaved) || history.nSaved < 0 || ...
        history.nSaved ~= round(history.nSaved) || history.nSaved > size(history.z, 2)
    error("getStateAtTime:invalidNSaved", "history.nSaved is invalid.");
end
end

function localAssertOnlyFields(s, allowed, context)
if ~isstruct(s) || numel(s) ~= 1
    error("getStateAtTime:invalidStruct", "%s must be a scalar struct.", context);
end

actual = string(fieldnames(s));
if ~isequal(sort(actual), sort(allowed(:)))
    error("getStateAtTime:unexpectedField", ...
        "%s must contain only fields: %s.", context, strjoin(allowed, ", "));
end
end
