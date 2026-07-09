function history = recordState(history, saveId, t, state, model, idx)
%RECORDSTATE Store one accepted state in history.
%   This function records only accepted states provided by the caller. It
%   does not decide whether a time step is accepted.

localValidateHistory(history, idx);

if ~isscalar(saveId) || ~isnumeric(saveId) || ~isfinite(saveId) || ...
        saveId ~= round(saveId) || saveId < 1 || saveId > size(history.z, 2)
    error("recordState:invalidSaveId", ...
        "saveId must be an integer in 1:size(history.z,2).");
end
if saveId > history.nSaved + 1
    error("recordState:saveIdGap", ...
        "recordState does not allow gaps in saved history layers.");
end
if ~isscalar(t) || ~isnumeric(t) || ~isfinite(t)
    error("recordState:invalidTime", "t must be a finite scalar.");
end

z = packState(state, model, idx);

history.time(saveId) = t;
history.z(:, saveId) = z;
history.nSaved = max(history.nSaved, saveId);

localValidateHistory(history, idx);

end

function localValidateHistory(history, idx)
localAssertOnlyFields(history, ["time", "z", "nSaved"], "history");

if size(history.z, 1) ~= idx.nUnknown
    error("recordState:historyRowMismatch", ...
        "history.z row count must equal idx.nUnknown.");
end
if ~isrow(history.time) || numel(history.time) ~= size(history.z, 2)
    error("recordState:historyTimeMismatch", ...
        "history.time must be a row vector with one entry per history.z column.");
end
if ~isscalar(history.nSaved) || history.nSaved < 0 || ...
        history.nSaved ~= round(history.nSaved) || history.nSaved > size(history.z, 2)
    error("recordState:invalidNSaved", "history.nSaved is invalid.");
end
end

function localAssertOnlyFields(s, allowed, context)
if ~isstruct(s) || numel(s) ~= 1
    error("recordState:invalidStruct", "%s must be a scalar struct.", context);
end

actual = string(fieldnames(s));
if ~isequal(sort(actual), sort(allowed(:)))
    error("recordState:unexpectedField", ...
        "%s must contain only fields: %s.", context, strjoin(allowed, ", "));
end
end
