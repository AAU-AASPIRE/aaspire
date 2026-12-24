# Clone every AASPIRE repository side by side, into the folder above this repository (AAU-AASPIRE),
# and install the Python parts editable into the current environment:
#   .\workspace\clone.ps1             # clone what is missing
#   .\workspace\clone.ps1 -Install    # ... and pip install -e every Python part, with the packages they need
param([switch]$Install)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$names = Get-Content (Join-Path $PSScriptRoot 'repositories.txt') | Where-Object { $_ -notmatch '^\s*#' -and $_.Trim() } |
    ForEach-Object { ($_ -split '\s+')[0] }
foreach ($name in $names) {
    $dir = Join-Path $root $name
    if (Test-Path -LiteralPath (Join-Path $dir '.git')) { "${name}: there"; continue }
    git clone "https://github.com/AAU-AASPIRE/$name.git" $dir
    if ($LASTEXITCODE -ne 0) { throw "clone of $name failed" }
}
# The MQTT message schemas aas-model reads when it is loaded: without them it asks the internet for them each time.
# (Not its other submodule: the paths of IDTA's templates are too long for Windows.)
if (-not (Test-Path (Join-Path $root 'aas-model/MQTTSchemas/command.schema.json'))) {
    git -C (Join-Path $root 'aas-model') submodule update --init MQTTSchemas
    if ($LASTEXITCODE -ne 0) { throw 'the submodule MQTTSchemas of aas-model failed' }
}
if ($Install) {
    # The packages from PyPI, the tests' too; then the parts themselves, as they are checked out here.
    $needs = [IO.Path]::GetTempFileName()
    python (Join-Path $PSScriptRoot 'dependencies.py') | Set-Content -Encoding ascii $needs
    if ($LASTEXITCODE -ne 0) { throw 'dependencies.py failed' }
    python -m pip install -r $needs
    if ($LASTEXITCODE -ne 0) { throw 'pip install of the packages failed' }
    Remove-Item $needs
    foreach ($name in 'aas-model', 'iec61499-mgmt-py', 'aaspire-tools', 'aaspire-mas') {
        python -m pip install --no-deps -e (Join-Path $root $name)
        if ($LASTEXITCODE -ne 0) { throw "pip install of $name failed" }
    }
}
