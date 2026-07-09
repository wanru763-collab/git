function [config, solverOpt, monitorOpt] = applyUserConfig( ...
    config, solverOpt, monitorOpt, userConfig)
%APPLYUSERCONFIG Apply user overrides to default option structures.
%   Only known, allowed fields are accepted. Geometry/grid fields and
%   computed reference masses are not user-overridable in stage 1.

if nargin < 4 || isempty(userConfig)
    config.Nt = localComputeNt(config.dt, config.tEnd);
    return
end

if ~isstruct(userConfig) || numel(userConfig) ~= 1
    error("applyUserConfig:invalidUserConfig", ...
        "userConfig must be a scalar struct or empty.");
end

allowedConfigFields = [ ...
    "dt", "tEnd", "Q", "Tb", "TInit", "XInit", "pCold0", ...
    "logEvery", "saveOutput", "outputFile"];

names = fieldnames(userConfig);
for iName = 1:numel(names)
    name = string(names{iName});
    value = userConfig.(names{iName});

    if name == "solverOpt"
        solverOpt = localMergeKnownFields(solverOpt, value, "solverOpt");
    elseif name == "monitorOpt"
        monitorOpt = localMergeKnownFields(monitorOpt, value, "monitorOpt");
    elseif any(name == allowedConfigFields)
        config.(char(name)) = value;
    elseif isfield(config, char(name))
        error("applyUserConfig:nonOverridableConfigField", ...
            "config.%s is not user-overridable in stage 1.", char(name));
    else
        error("applyUserConfig:unknownUserConfigField", ...
            "Unknown userConfig field: %s.", char(name));
    end
end

config.Nt = localComputeNt(config.dt, config.tEnd);

end

function target = localMergeKnownFields(target, override, context)
if ~isstruct(override) || numel(override) ~= 1
    error("applyUserConfig:invalidNestedOverride", ...
        "%s override must be a scalar struct.", context);
end

names = fieldnames(override);
for iName = 1:numel(names)
    name = names{iName};
    if ~isfield(target, name)
        error("applyUserConfig:unknownNestedField", ...
            "Unknown %s field: %s.", context, name);
    end

    if isstruct(target.(name)) && isstruct(override.(name))
        target.(name) = localMergeKnownFields( ...
            target.(name), override.(name), context + "." + string(name));
    elseif isstruct(target.(name)) || isstruct(override.(name))
        error("applyUserConfig:nestedTypeMismatch", ...
            "Nested override type mismatch at %s.%s.", context, name);
    else
        target.(name) = override.(name);
    end
end
end

function Nt = localComputeNt(dt, tEnd)
if ~isscalar(dt) || ~isnumeric(dt) || ~isfinite(dt) || dt <= 0
    error("applyUserConfig:invalidDt", "config.dt must be a positive finite scalar.");
end
if ~isscalar(tEnd) || ~isnumeric(tEnd) || ~isfinite(tEnd) || tEnd < 0
    error("applyUserConfig:invalidTEnd", "config.tEnd must be a nonnegative finite scalar.");
end

ntExact = tEnd / dt;
ntRound = round(ntExact);
tol = 100 * eps(max(1, abs(ntExact)));
if abs(ntExact - ntRound) > tol
    error("applyUserConfig:nonIntegerNt", "config.tEnd/config.dt must be an integer.");
end

Nt = ntRound;
end
