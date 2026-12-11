param(
  [string]$EnrollmentToken = '',
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$ExtId = 'ppecaadbinpmhmmfnkahhfdjcobhgmbh'
$BaseUrl = 'https://daominhhai129.github.io/pancake_proid-releases'
$UpdateUrl = "$BaseUrl/update.xml"
$ForcelistVal = "$ExtId;$UpdateUrl"
$SourcePattern = "$BaseUrl/*"
$ChromeRoot = 'HKLM:\SOFTWARE\Policies\Google\Chrome'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Write-Error 'Vui long chay PowerShell voi quyen Administrator (Run as Administrator).'
  exit 1
}

function Add-PolicyListEntry([string]$SubKey, [string]$Value) {
  $path = Join-Path $ChromeRoot $SubKey
  if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
  $props = Get-ItemProperty -Path $path
  $max = 0
  foreach ($p in $props.PSObject.Properties) {
    if ($p.Name -match '^\d+$') {
      if ($p.Value -eq $Value) {
        Write-Host "Da ton tai [$SubKey] $($p.Name) = $Value"
        return
      }
      $n = [int]$p.Name
      if ($n -gt $max) { $max = $n }
    }
  }
  $next = [string]($max + 1)
  New-ItemProperty -Path $path -Name $next -Value $Value -PropertyType String -Force | Out-Null
  Write-Host "Da them [$SubKey] $next = $Value"
}

function Remove-PolicyListEntry([string]$SubKey, [string]$MatchPattern) {
  $path = Join-Path $ChromeRoot $SubKey
  if (-not (Test-Path $path)) { return }
  $props = Get-ItemProperty -Path $path
  foreach ($p in $props.PSObject.Properties) {
    if ($p.Name -match '^\d+$' -and $p.Value -like $MatchPattern) {
      Remove-ItemProperty -Path $path -Name $p.Name -Force
      Write-Host "Da go [$SubKey] $($p.Name) = $($p.Value)"
    }
  }
}

if ($Uninstall) {
  Remove-PolicyListEntry 'ExtensionInstallForcelist' "$ExtId*"
  Remove-PolicyListEntry 'ExtensionInstallAllowlist' $ExtId
  Remove-PolicyListEntry 'ExtensionInstallSources' $SourcePattern
  Write-Host 'Da go Policy cua Pancake Light Redesign. Hay khoi dong lai Chrome.'
  exit 0
}

if (-not (Test-Path $ChromeRoot)) { New-Item -Path $ChromeRoot -Force | Out-Null }

if ($EnrollmentToken) {
  New-ItemProperty -Path $ChromeRoot -Name 'CloudManagementEnrollmentToken' -Value $EnrollmentToken.Trim() -PropertyType String -Force | Out-Null
  Write-Host 'Da ghi CloudManagementEnrollmentToken cho Chrome Enterprise Core.'
}

Add-PolicyListEntry 'ExtensionInstallForcelist' $ForcelistVal
Add-PolicyListEntry 'ExtensionInstallAllowlist' $ExtId
Add-PolicyListEntry 'ExtensionInstallSources' $SourcePattern

# Kiem tra dieu kien quan ly doanh nghiep cua Chrome tren Windows
$cs = Get-CimInstance Win32_ComputerSystem
$dsreg = (dsregcmd /status 2>&1) -join "`n"
$isManaged = $cs.PartOfDomain -or ($dsreg -match 'AzureAdJoined\s*:\s*YES')
$hasToken = $null -ne (Get-ItemProperty -Path $ChromeRoot -Name 'CloudManagementEnrollmentToken' -ErrorAction SilentlyContinue)

if (-not $isManaged -and -not $hasToken) {
  Write-Warning @'
May nay chua join Domain/Entra ID va chua co CloudManagementEnrollmentToken.
Chrome tren Windows doc lap (Workgroup) se chan tu dong cai extension ngoai Store.
Hay dang ky Chrome Enterprise Core mien phi ($0) tai https://admin.google.com bang ten mien cua ban (vd: proid.vn),
lay Enrollment Token roi chay lai lenh:
  .\install-chrome-policy.ps1 -EnrollmentToken "<TOKEN_CUA_BAN>"
'@
} else {
  Write-Host 'Hoan tat! Hay tat hoan toan Chrome roi mo lai va kiem tra tai chrome://policy va chrome://extensions.'
}
