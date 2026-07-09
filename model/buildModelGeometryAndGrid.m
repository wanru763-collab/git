function model = buildModelGeometryAndGrid(config)
%BUILDMODELGEOMETRYANDGRID Build the fixed three-part geometry and grid.
%   Areas are computed from diameters and stored only in model.geometry(k).A.
%   The grid volume field V is an Nk-by-1 vector equal to A*dx.

localValidateConfig(config);

N = [config.N1, config.N2, config.N3];
L = [config.L1, config.L2, config.L3];
d = [config.d1, config.d2, config.d3];
partName = ["lower_chamber", "capillary", "upper_liquid"];

model = struct();
model.nPart = 3;
model.totalLength = sum(L);
model.nCell = sum(N);

geometry = repmat(struct( ...
    "id", [], "name", "", "N", [], "L", [], "d", [], "A", [], ...
    "xStart", [], "xEnd", []), 1, model.nPart);
grid = repmat(struct( ...
    "dx", [], "xc", [], "xf", [], "V", []), 1, model.nPart);

xStart = 0;
for k = 1:model.nPart
    area = pi * d(k)^2 / 4;
    localCheckOptionalArea(config, k, area);

    dx = L(k) / N(k);
    xEnd = xStart + L(k);

    geometry(k).id = k;
    geometry(k).name = partName(k);
    geometry(k).N = N(k);
    geometry(k).L = L(k);
    geometry(k).d = d(k);
    geometry(k).A = area;
    geometry(k).xStart = xStart;
    geometry(k).xEnd = xEnd;

    grid(k).dx = dx;
    grid(k).xc = xStart + ((1:N(k)).' - 0.5) * dx;
    grid(k).xf = xStart + (0:N(k)).' * dx;
    grid(k).V = area * dx * ones(N(k), 1);

    xStart = xEnd;
end

model.geometry = geometry;
model.grid = grid;

model.interface = repmat(struct( ...
    "name", "", "leftPart", [], "rightPart", [], "x", [], ...
    "leftFace", [], "rightFace", []), 1, 2);
model.interface(1).name = "if12";
model.interface(1).leftPart = 1;
model.interface(1).rightPart = 2;
model.interface(1).x = geometry(1).xEnd;
model.interface(1).leftFace = geometry(1).N + 1;
model.interface(1).rightFace = 1;

model.interface(2).name = "if23";
model.interface(2).leftPart = 2;
model.interface(2).rightPart = 3;
model.interface(2).x = geometry(2).xEnd;
model.interface(2).leftFace = geometry(2).N + 1;
model.interface(2).rightFace = 1;

localValidateModel(model);

end

function localValidateConfig(config)
required = ["N1", "N2", "N3", "L1", "L2", "L3", "d1", "d2", "d3"];
for iField = 1:numel(required)
    name = required(iField);
    if ~isfield(config, char(name))
        error("buildModelGeometryAndGrid:missingConfigField", ...
            "Missing config.%s.", char(name));
    end
end

N = [config.N1, config.N2, config.N3];
L = [config.L1, config.L2, config.L3];
d = [config.d1, config.d2, config.d3];

if ~isequal(N, [50, 200, 50])
    error("buildModelGeometryAndGrid:invalidFormalGrid", ...
        "Stage 1 must use the formal grid N1=50, N2=200, N3=50.");
end
if any(~isfinite(L)) || any(L <= 0) || any(~isfinite(d)) || any(d <= 0)
    error("buildModelGeometryAndGrid:invalidGeometry", ...
        "Lengths and diameters must be positive finite scalars.");
end
end

function localCheckOptionalArea(config, k, computedArea)
fieldName = sprintf("A%d", k);
if ~isfield(config, fieldName)
    return
end

givenArea = config.(fieldName);
tol = 100 * eps(max(1, abs(computedArea)));
if ~isscalar(givenArea) || ~isnumeric(givenArea) || ...
        ~isfinite(givenArea) || abs(givenArea - computedArea) > tol
    error("buildModelGeometryAndGrid:areaMismatch", ...
        "config.%s does not match pi*d^2/4.", fieldName);
end
end

function localValidateModel(model)
if model.nPart ~= 3 || numel(model.geometry) ~= 3 || numel(model.grid) ~= 3
    error("buildModelGeometryAndGrid:invalidPartCount", ...
        "Model must contain exactly three parts.");
end

for k = 1:model.nPart
    Nk = model.geometry(k).N;
    if numel(model.grid(k).xc) ~= Nk || ~iscolumn(model.grid(k).xc)
        error("buildModelGeometryAndGrid:invalidXc", ...
            "model.grid(%d).xc must be Nk-by-1.", k);
    end
    if numel(model.grid(k).xf) ~= Nk + 1 || ~iscolumn(model.grid(k).xf)
        error("buildModelGeometryAndGrid:invalidXf", ...
            "model.grid(%d).xf must be Nk+1-by-1.", k);
    end
    if numel(model.grid(k).V) ~= Nk || ~iscolumn(model.grid(k).V)
        error("buildModelGeometryAndGrid:invalidVolume", ...
            "model.grid(%d).V must be Nk-by-1.", k);
    end
    expectedV = model.geometry(k).A * model.grid(k).dx * ones(Nk, 1);
    if max(abs(model.grid(k).V - expectedV)) > 100 * eps(max(1, max(abs(expectedV))))
        error("buildModelGeometryAndGrid:volumeMismatch", ...
            "model.grid(%d).V must equal model.geometry(%d).A*dx.", k, k);
    end
end
end
