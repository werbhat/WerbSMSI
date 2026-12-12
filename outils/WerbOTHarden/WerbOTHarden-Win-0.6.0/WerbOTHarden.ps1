<#
.SYNOPSIS
    WerbOTHarden (Windows) - configuration de base, durcissement et rapport pour machines OT isolées.

.NOTES
    Développé par @WerbHat

.DESCRIPTION
    Audit par défaut (lecture seule). Aucune modification sans -Mode Apply.
    -WhatIf simule l'application. Chaque modification est sauvegardée (rollback possible).

.EXAMPLE
    .\WerbOTHarden.ps1                                   # interface graphique
    .\WerbOTHarden.ps1 -Mode Audit                       # audit + rapport
    .\WerbOTHarden.ps1 -Mode Apply -Dns 10.0.0.2 -NtpServer 10.0.0.1 -UpdateMode Manual -PolicyProfile standard -WhatIf
    .\WerbOTHarden.ps1 -Mode Rollback                    # annule la dernière session
    .\WerbOTHarden.ps1 -Mode Net -NetTool list           # catalogue des outils réseau
    .\WerbOTHarden.ps1 -Mode Net -NetTool listen         # ports en écoute (lecture seule)
    .\WerbOTHarden.ps1 -Mode Net -NetTool port -Target 10.0.0.5 -Port 502
    .\WerbOTHarden.ps1 -Mode Net -NetTool link -Target 10.0.0.50 -Links dockprotosim -ReportPath .\liaison   # liaisons attendues vs constaté
    .\WerbOTHarden.ps1 -Mode Net -NetTool bootadd -ExePath C:\Outils\supervision.exe -EntryName Supervision -Execute -WhatIf   # programme au démarrage (simulation)
    .\WerbOTHarden.ps1 -Mode Net -NetTool fwset -FwProfile Public -FwIn Block -Execute -WhatIf   # profil de pare-feu (simulation)
    .\WerbOTHarden.ps1 -Mode Net -NetTool fwadd -RuleName Supervision -RuleDir in -RuleAction allow -RuleProto tcp -RulePorts 502 -RuleAddr 10.0.0.0/24 -Execute -WhatIf
    .\WerbOTHarden.ps1 -Mode Sys -SysTool inventory -InventoryPath E:\inventaire                # relevé JSON pour WerbExploitation
    .\WerbOTHarden.ps1 -Mode Net -NetTool ipset -Interface Ethernet -IpAddress 10.0.0.20 -PrefixLength 24 -Gateway 10.0.0.1 -Execute -WhatIf
#>
#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Gui', 'Audit', 'Apply', 'Rollback', 'Purge', 'SelfTest', 'Net', 'Guide', 'Sig', 'Sys')][string]$Mode = 'Gui',
    [string]$SysTool,
    [switch]$Explain,
    [string]$SigTool,
    [string]$SignPath,
    [string]$Thumbprint,
    [string]$PfxPath,
    [string]$CertName,
    [string]$CertPurpose,
    [string]$CertAlgo,
    [string]$CertHash,
    [string]$CertPadding,
    [string]$CertDays,
    [string]$CertOrg,
    [string]$CertCountry,
    [string]$CertSan,
    [ValidateSet('soft', 'strict')][string]$TrustMode,
    [string]$TrustCert,
    [string]$GuideName,
    [string]$ConfigFile,
    [string[]]$Dns,
    [string[]]$NtpServer,
    [ValidateSet('Unmanaged', 'Manual', 'Notify', 'Server', 'Blocked')][string]$UpdateMode,
    [string]$UpdateServer,
    [ValidateSet('safe', 'standard', 'strict')][string]$PolicyProfile,
    [string]$PolicyPath,
    [string]$DataDir,
    [string]$ReportPath,
    [string]$Session = 'last',
    [string]$NetTool,
    [string]$Target,
    [string]$Port,
    [string]$NameServer,
    [string]$Interface,
    [string]$PingCount,
    [string]$IpAddress,
    [string]$PrefixLength,
    [string]$Gateway,
    [string]$Links,
    [string]$ExePath,
    [string]$EntryName,
    [string]$ExeArgs,
    [string]$FwProfile,
    [string]$FwState,
    [string]$FwIn,
    [string]$FwOut,
    [string]$RuleName,
    [string]$RuleDir,
    [string]$RuleAction,
    [string]$RuleProto,
    [string]$RulePorts,
    [string]$RuleAddr,
    [string]$RuleEnable,
    [string]$InventoryPath,
    [switch]$InventoryAppx,
    [switch]$InventoryNoNetwork,
    [switch]$InventoryNoAccounts,
    [switch]$InventoryNoHardening,
    [switch]$Execute,
    [switch]$AllowUnsigned,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

#region Core.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Core : contexte, journal, validation, sauvegarde/rollback
# ============================================================

$script:OTH = @{
    Product   = 'WerbOTHarden'
    Author    = 'Développé par @WerbHat'
    Version   = '0.6.0'
    DryRun    = $false
    Persist   = $false
    TempDir   = ''
    Root      = ''
    DataDir   = ''
    SessionId = ''
    Backups   = $null
    TrustMode = 'soft'     # soft : non signé = confirmation ; strict : non signé = refus (voir Signature.ps1)
    GuiMode   = $false
}

function Show-OTHBanner {
    $v = "{0} v{1}" -f $script:OTH.Product, $script:OTH.Version
    Write-Host ''
    Write-Host '  __        __          _     _   _       _   ' -ForegroundColor Cyan
    Write-Host '  \ \      / /__ _ __ | |__ | | | | __ _| |_ ' -ForegroundColor Cyan
    Write-Host '   \ \ /\ / / _ \ ''__|| ''_ \| |_| |/ _` | __|' -ForegroundColor Cyan
    Write-Host '    \ V  V /  __/ |   | |_) |  _  | (_| | |_ ' -ForegroundColor Cyan
    Write-Host '     \_/\_/ \___|_|   |_.__/|_| |_|\__,_|\__|' -ForegroundColor Cyan
    Write-Host ("  {0}  -  {1}" -f $v, $script:OTH.Author) -ForegroundColor White
    Write-Host ''
}

function Initialize-OTH {
    param([string]$Root, [string]$DataDir)
    $script:OTH.Root = $Root
    if (-not $DataDir) {
        $base = if ($env:ProgramData) { $env:ProgramData } else { [IO.Path]::GetTempPath() }
        $DataDir = Join-Path $base 'OTHarden'
    }
    $script:OTH.DataDir = $DataDir      # PRINCIPE ZERO TRACE : rien n'est créé ici (écriture paresseuse)
    $script:OTH.SessionId = '{0}-{1}' -f (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N').Substring(0, 4)
    $script:OTH.TempDir = Join-Path ([IO.Path]::GetTempPath()) ('oth_' + $script:OTH.SessionId)
    $script:OTH.Persist = $false
    $script:OTH.Backups = New-Object System.Collections.ArrayList
}

# ------------------------------------------------------------
#  Principe ZERO TRACE (docs/SECURITE.md)
#  - Audit / simulation : aucune écriture disque.
#  - Journal + état de rollback : créés uniquement lors d'une vraie modification (Persist).
#  - Tout fichier de travail (ex. ouverture d'un rapport) va dans le dossier temporaire de
#    session, supprimé à la sortie. Un fichier durable n'existe que sur demande explicite.
# ------------------------------------------------------------
function Get-OTHDataSubDir([string]$Name) {
    $p = Join-Path $script:OTH.DataDir $Name
    if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Path $p -Force | Out-Null }
    $p
}

function New-OTHTempPath([string]$Name) {
    if (-not (Test-Path -LiteralPath $script:OTH.TempDir)) { New-Item -ItemType Directory -Path $script:OTH.TempDir -Force | Out-Null }
    Join-Path $script:OTH.TempDir $Name
}

function Remove-OTHTemp {
    $d = $script:OTH.TempDir
    if (-not $d -or -not (Test-Path -LiteralPath $d)) { return }
    for ($i = 0; $i -lt 3; $i++) {
        Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path -LiteralPath $d)) { return }
        Start-Sleep -Milliseconds 800
    }
    Write-Warning "Dossier temporaire non supprimé (fichier ouvert ?) : $d"
}

# Supprime journaux, états de rollback et rapports d'OT-Harden (uniquement les fichiers reconnus).
function Clear-OTHTraces {
    $dd = $script:OTH.DataDir
    $res = @()
    $targets = @(
        @{ Dir = 'logs';    Filter = 'otharden-*.log' },
        @{ Dir = 'state';   Filter = '*.json' },
        @{ Dir = 'reports'; Filter = 'otharden-*' }
    )
    foreach ($t in $targets) {
        $p = Join-Path $dd $t.Dir
        if (-not (Test-Path -LiteralPath $p)) { continue }
        $files = @(Get-ChildItem -LiteralPath $p -Filter $t.Filter -File -ErrorAction SilentlyContinue)
        if ($t.Dir -eq 'state') { $files = @($files | Where-Object { $_.BaseName -match '^[0-9]{8}-[0-9]{6}-[0-9a-f]{4}$' }) }
        foreach ($f in $files) {
            try {
                if (-not $script:OTH.DryRun) { Remove-Item -LiteralPath $f.FullName -Force }
                $res += New-OTHResult -Domain 'Traces' -Id 'TRACE-DEL' -Title ('Fichier ' + $t.Dir + '\' + $f.Name) -Status $(if ($script:OTH.DryRun) { 'WouldApply' } else { 'Applied' })
            } catch { $res += New-OTHResult -Domain 'Traces' -Id 'TRACE-DEL' -Title $f.Name -Status 'Error' -Detail $_.Exception.Message }
        }
        if (-not $script:OTH.DryRun -and -not (Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue)) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }
    if (-not $script:OTH.DryRun -and (Test-Path -LiteralPath $dd) -and -not (Get-ChildItem -LiteralPath $dd -Force -ErrorAction SilentlyContinue)) { Remove-Item -LiteralPath $dd -Force -ErrorAction SilentlyContinue }
    if (-not $res.Count) { $res += New-OTHResult -Domain 'Traces' -Id 'TRACE-NONE' -Title 'Aucune trace locale à supprimer' -Status 'Info' }
    $res
}

function Test-OTHAdmin {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { $false }
}

function Write-OTHLog {
    param([ValidateSet('INFO', 'WARN', 'ERROR', 'CHANGE')][string]$Level = 'INFO', [string]$Message)
    if (-not $script:OTH.DataDir -or -not $script:OTH.Persist) { return }   # zéro trace tant qu'on ne modifie rien
    try {
        $file = Join-Path (Get-OTHDataSubDir 'logs') ('otharden-{0}.log' -f (Get-Date).ToUniversalTime().ToString('yyyyMMdd'))
        $msg = ($Message -replace "[\r\n]+", ' ')
        $line = "{0}`t{1}`t{2}`t{3}`t{4}`t{5}`t{6}" -f (Get-Date).ToUniversalTime().ToString('o'), $env:COMPUTERNAME, $env:USERNAME, $script:OTH.SessionId, $Level, $(if ($script:OTH.DryRun) { 'DRYRUN' } else { 'LIVE' }), $msg
        Add-Content -LiteralPath $file -Value $line -Encoding UTF8
    } catch { }   # le journal ne doit jamais interrompre l'outil
}

# ------------------------------------------------------------
#  Validation des entrées (liste blanche)
# ------------------------------------------------------------
function Test-OTHHost([string]$Value) {
    if ([string]::IsNullOrWhiteSpace($Value)) { return $false }
    $ip = $null
    if ([System.Net.IPAddress]::TryParse($Value, [ref]$ip)) { return $true }
    return ($Value -match '^[A-Za-z0-9]([A-Za-z0-9.\-]{0,251}[A-Za-z0-9])?$')
}

function Test-OTHIp([string]$Value) {
    $ip = $null
    return ([System.Net.IPAddress]::TryParse($Value, [ref]$ip) -and $Value -notmatch '[\s%]')
}

function Test-OTHUrl([string]$Value) {
    return ($Value -match '^https?://[A-Za-z0-9]([A-Za-z0-9.\-]*[A-Za-z0-9])?(:[0-9]{1,5})?(/[A-Za-z0-9._~/\-]*)?$')
}

function Split-OTHList($Value) {
    @(@($Value) | ForEach-Object { [string]$_ -split '[,; ]+' } | Where-Object { $_ -and $_.Trim() } | ForEach-Object { $_.Trim() })
}

# ------------------------------------------------------------
#  Résultats
# ------------------------------------------------------------
function New-OTHResult {
    param($Domain, $Id, $Title, $Status, $Current = '', $Expected = '', $After = '',
          $Severity = 'low', $Impact = 'none', $Reboot = $false, $Detail = '')
    [pscustomobject]@{
        Domain = $Domain; Id = $Id; Title = $Title; Status = $Status
        Current = $Current; Expected = $Expected; After = $After
        Severity = $Severity; Impact = $Impact; Reboot = [bool]$Reboot; Detail = $Detail
    }
}

# ------------------------------------------------------------
#  Sauvegarde / rollback
# ------------------------------------------------------------
function Save-OTHState {
    if (-not $script:OTH.DataDir -or -not $script:OTH.Backups) { return }
    $file = Join-Path (Get-OTHDataSubDir 'state') ($script:OTH.SessionId + '.json')
    @{ session = $script:OTH.SessionId; entries = @($script:OTH.Backups) } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $file -Encoding UTF8
}

function Add-OTHBackup {
    param([hashtable]$Entry)
    [void]$script:OTH.Backups.Add($Entry)
    $script:OTH.Persist = $true     # une vraie modification a lieu : journal et état de rollback autorisés
    Save-OTHState    # persisté immédiatement : exploitable même après un plantage
}

function Invoke-OTHRollback {
    param([string]$SessionId = 'last')
    $dir = Join-Path $script:OTH.DataDir 'state'
    if ($SessionId -eq 'last') {
        $f = Get-ChildItem -LiteralPath $dir -Filter '*.json' -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1
    } else {
        if ($SessionId -notmatch '^[0-9]{8}-[0-9]{6}-[0-9a-f]{4}$') { throw "Identifiant de session invalide : $SessionId" }
        $f = Get-Item -LiteralPath (Join-Path $dir ($SessionId + '.json')) -ErrorAction SilentlyContinue
    }
    if (-not $f) { throw 'Aucune session à restaurer.' }
    if (-not $script:OTH.DryRun) { $script:OTH.Persist = $true }
    $entries = @((Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).entries)
    [array]::Reverse($entries)
    $results = @()
    foreach ($e in $entries) {
        $title = "Restauration $($e.Type) : $($e.Name)"
        try {
            if ($script:OTH.DryRun) { $st = 'WouldApply' }
            else { Restore-OTHEntry $e; $st = 'Applied'; Write-OTHLog CHANGE "Rollback $($e.Type) $($e.Path) $($e.Name) (session $($f.BaseName))" }
            $results += New-OTHResult -Domain 'Rollback' -Id ('RB-' + $e.Type) -Title $title -Status $st -Detail ("Session " + $f.BaseName)
        } catch {
            $results += New-OTHResult -Domain 'Rollback' -Id ('RB-' + $e.Type) -Title $title -Status 'Error' -Detail $_.Exception.Message
        }
    }
    $results
}

function Restore-OTHEntry($e) {
    switch ($e.Type) {
        'registry' {
            if ($e.Existed) { Set-OTHRegRaw -Path $e.Path -Name $e.Name -Kind $e.Kind -Value $e.Value }
            else { Remove-ItemProperty -LiteralPath $e.Path -Name $e.Name -ErrorAction SilentlyContinue }
        }
        'service' {
            Set-Service -Name $e.Name -StartupType $e.Startup
            $svc = Get-Service -Name $e.Name
            if ($e.Running -and $svc.Status -ne 'Running') { Start-Service -Name $e.Name }
            elseif (-not $e.Running -and $svc.Status -eq 'Running') { Stop-Service -Name $e.Name -Force }
        }
        'dns' { Set-OTHDnsRaw -Index ([int]$e.Index) -Servers @($e.Servers) }
        'ip' {
            if ($e.Dhcp) { Set-OTHDhcpRaw -Index ([int]$e.Index) }
            elseif (@($e.Addresses).Count) { Set-OTHIPv4Raw -Index ([int]$e.Index) -Addresses @($e.Addresses) -Masks @($e.Masks) -Gateways @($e.Gateways) }
            else { throw 'Sauvegarde IP vide : restauration impossible.' }
        }
        'fwprofile' { Restore-OTHFwEntry $e }
        'fwrule'    { Restore-OTHFwEntry $e }
        default { throw "Type de sauvegarde inconnu : $($e.Type)" }
    }
}

# ------------------------------------------------------------
#  Registre (bas niveau)
# ------------------------------------------------------------
function Get-OTHRegState {
    param([string]$Path, [string]$Name)
    $r = @{ Exists = $false; Kind = $null; Value = $null }
    try {
        $key = Get-Item -LiteralPath $Path -ErrorAction Stop
        if (@($key.GetValueNames()) -contains $Name) {
            $r.Exists = $true
            $r.Kind   = [string]$key.GetValueKind($Name)
            $r.Value  = $key.GetValue($Name, $null, 'DoNotExpandEnvironmentNames')
        }
    } catch { }
    $r
}

function Format-OTHValue($Value, $Exists = $true) {
    if (-not $Exists) { return '<absent>' }
    if ($Value -is [array]) { return (@($Value) -join '; ') }
    [string]$Value
}

function Test-OTHValueEqual($a, $b) {
    if ($a -is [array] -or $b -is [array]) { return ((@($a) -join "`n") -eq (@($b) -join "`n")) }
    if ($null -eq $a -or $null -eq $b) { return ($null -eq $a -and $null -eq $b) }
    $ia = 0L; $ib = 0L
    if ([int64]::TryParse([string]$a, [ref]$ia) -and [int64]::TryParse([string]$b, [ref]$ib)) { return ($ia -eq $ib) }
    return ([string]$a -eq [string]$b)
}

function ConvertTo-OTHRegValue($Kind, $Value) {
    switch ($Kind) {
        'DWord' {
            $n = [int64]$Value
            if ($n -gt [int]::MaxValue) { return [BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$n), 0) }
            return [int]$n
        }
        'QWord'       { return [int64]$Value }
        'MultiString' { return [string[]]@($Value) }
        default       { return [string]$Value }
    }
}

function Set-OTHRegRaw {
    param([string]$Path, [string]$Name, [string]$Kind, $Value)
    if (-not (Test-Path -LiteralPath $Path)) { New-Item -Path $Path -Force | Out-Null }
    New-ItemProperty -LiteralPath $Path -Name $Name -PropertyType $Kind -Value (ConvertTo-OTHRegValue $Kind $Value) -Force | Out-Null
}

#endregion
#region Engine.ps1
# ============================================================
#  OT-Harden - Moteur : un "élément" = une exigence vérifiable/applicable
#  Types : registry | service | dns | ip | unsupported
# ============================================================

function New-OTHItem {
    param($Domain, $Id, $Title, $Type, [hashtable]$Target, $Severity = 'medium', $Impact = 'low', $Reboot = $false)
    [pscustomobject]@{
        Domain = $Domain; Id = $Id; Title = $Title; Type = $Type; Target = $Target
        Severity = $Severity; Impact = $Impact; Reboot = [bool]$Reboot
    }
}

# ---------- Services ----------
function Get-OTHServiceInfo([string]$Name) {
    $svc = Get-Service -Name $Name -ErrorAction SilentlyContinue
    if (-not $svc) { return $null }
    $start = Get-OTHRegState -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$Name" -Name 'Start'
    $map = @{ 0 = 'Boot'; 1 = 'System'; 2 = 'Automatic'; 3 = 'Manual'; 4 = 'Disabled' }
    $startup = if ($start.Exists) { $map[[int]$start.Value] } else { 'Unknown' }
    @{ Status = [string]$svc.Status; Startup = $startup }
}

# ---------- DNS ----------
function Get-OTHAdapters {
    @(Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=TRUE' -ErrorAction Stop)
}

function Set-OTHDnsRaw {
    param([int]$Index, [string[]]$Servers)
    $cfg = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$Index" -ErrorAction Stop
    $arg = if ($Servers -and $Servers.Count) { [string[]]$Servers } else { $null }
    $r = Invoke-CimMethod -InputObject $cfg -MethodName SetDNSServerSearchOrder -Arguments @{ DNSServerSearchOrder = $arg }
    if ($r.ReturnValue -ne 0 -and $r.ReturnValue -ne 1) { throw "SetDNSServerSearchOrder a échoué (code $($r.ReturnValue))" }
}

# ---------- Test d'un élément ----------
function Test-OTHItem($Item) {
    $t = $Item.Target
    switch ($Item.Type) {
        'registry' {
            $s = Get-OTHRegState -Path $t.Path -Name $t.Name
            $ensure = if ($t.Ensure) { $t.Ensure } else { 'present' }
            if ($ensure -eq 'absent') {
                return @{ Compliant = (-not $s.Exists); Current = (Format-OTHValue $s.Value $s.Exists); Expected = '<absent>' }
            }
            $ok = $s.Exists -and ($s.Kind -eq $t.Kind) -and (Test-OTHValueEqual $s.Value $t.Value)
            $cur = if ($s.Exists) { '{0} ({1})' -f (Format-OTHValue $s.Value), $s.Kind } else { '<absent>' }
            return @{ Compliant = $ok; Current = $cur; Expected = ('{0} ({1})' -f (Format-OTHValue $t.Value), $t.Kind) }
        }
        'service' {
            $i = Get-OTHServiceInfo $t.Name
            if (-not $i) { return @{ Compliant = $true; NotApplicable = $true; Current = '<service absent>'; Expected = 'n/a' } }
            $ok = $true; $exp = @()
            if ($t.Startup) { $exp += "Startup=$($t.Startup)"; if ($i.Startup -ne $t.Startup) { $ok = $false } }
            if ($t.State)   { $exp += "State=$($t.State)";     if ($i.Status -ne $t.State)     { $ok = $false } }
            return @{ Compliant = $ok; Current = "Startup=$($i.Startup), State=$($i.Status)"; Expected = ($exp -join ', ') }
        }
        'dns' {
            $c = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$([int]$t.Index)" -ErrorAction Stop
            $cur = @($c.DNSServerSearchOrder)
            $curTxt = if ($cur.Count) { $cur -join ', ' } else { '<aucun / DHCP>' }
            return @{ Compliant = (Test-OTHValueEqual $cur @($t.Servers)); Current = $curTxt; Expected = (@($t.Servers) -join ', ') }
        }
        'ip' {
            $c = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$([int]$t.Index)" -ErrorAction Stop
            $v4 = Get-OTHIPv4Config $c
            $mask = ConvertTo-OTHMask ([int]$t.Prefix)
            $ok = (-not $v4.Dhcp) -and ($v4.Addr.Count -ge 1) -and ($v4.Addr[0] -eq $t.Address) -and ($v4.Mask[0] -eq $mask)
            if ($t.Gateway) { $ok = $ok -and ($v4.Gw -contains $t.Gateway) }
            $cur = if ($v4.Dhcp) { 'DHCP' } else { 'statique' }
            if ($v4.Addr.Count) { $cur += ' ; {0}/{1}' -f $v4.Addr[0], (ConvertTo-OTHPrefix $v4.Mask[0]) }
            if ($v4.Gw.Count) { $cur += ' ; passerelle ' + ($v4.Gw -join ', ') }
            $exp = 'statique ; {0}/{1}' -f $t.Address, $t.Prefix
            if ($t.Gateway) { $exp += ' ; passerelle ' + $t.Gateway }
            return @{ Compliant = $ok; Current = $cur; Expected = $exp }
        }
        'fwprofile' { return (Test-OTHFwProfileItem $t) }
        'fwrule'    { return (Test-OTHFwRuleItem $t) }
        default { throw "Type non supporté : $($Item.Type)" }
    }
}

# ---------- Application d'un élément (avec sauvegarde) ----------
function Invoke-OTHItem($Item) {
    $t = $Item.Target
    switch ($Item.Type) {
        'registry' {
            $s = Get-OTHRegState -Path $t.Path -Name $t.Name
            Add-OTHBackup @{ Type = 'registry'; Path = $t.Path; Name = $t.Name; Existed = $s.Exists; Kind = $s.Kind; Value = $s.Value }
            $ensure = if ($t.Ensure) { $t.Ensure } else { 'present' }
            if ($ensure -eq 'absent') { Remove-ItemProperty -LiteralPath $t.Path -Name $t.Name -ErrorAction SilentlyContinue }
            else { Set-OTHRegRaw -Path $t.Path -Name $t.Name -Kind $t.Kind -Value $t.Value }
            Write-OTHLog CHANGE "registry $($t.Path)\$($t.Name) : $(Format-OTHValue $s.Value $s.Exists) -> $(if ($ensure -eq 'absent') {'<absent>'} else {Format-OTHValue $t.Value})"
        }
        'service' {
            $i = Get-OTHServiceInfo $t.Name
            if (-not $i) { throw "Service introuvable : $($t.Name)" }
            Add-OTHBackup @{ Type = 'service'; Name = $t.Name; Startup = $i.Startup; Running = ($i.Status -eq 'Running') }
            if ($t.Startup) { Set-Service -Name $t.Name -StartupType $t.Startup }
            if ($t.State -eq 'Running' -and $i.Status -ne 'Running') { Start-Service -Name $t.Name }
            if ($t.State -eq 'Stopped' -and $i.Status -eq 'Running') { Stop-Service -Name $t.Name -Force }
            Write-OTHLog CHANGE "service $($t.Name) : Startup=$($i.Startup)/$($i.Status) -> Startup=$($t.Startup) State=$($t.State)"
        }
        'dns' {
            $c = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$([int]$t.Index)" -ErrorAction Stop
            Add-OTHBackup @{ Type = 'dns'; Name = "adapter $($t.Index)"; Index = [int]$t.Index; Servers = @($c.DNSServerSearchOrder) }
            Set-OTHDnsRaw -Index ([int]$t.Index) -Servers @($t.Servers)
            Write-OTHLog CHANGE "dns adapter $($t.Index) : $(@($c.DNSServerSearchOrder) -join ',') -> $(@($t.Servers) -join ',')"
        }
        'ip' {
            $c = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$([int]$t.Index)" -ErrorAction Stop
            $v4 = Get-OTHIPv4Config $c
            Add-OTHBackup @{ Type = 'ip'; Name = "adapter $($t.Index)"; Index = [int]$t.Index; Dhcp = [bool]$v4.Dhcp; Addresses = @($v4.Addr); Masks = @($v4.Mask); Gateways = @($v4.Gw) }
            $gw = $null; if ($t.Gateway) { $gw = @($t.Gateway) }
            Set-OTHIPv4Raw -Index ([int]$t.Index) -Addresses @($t.Address) -Masks @(ConvertTo-OTHMask ([int]$t.Prefix)) -Gateways $gw
            Write-OTHLog CHANGE "ip adapter $($t.Index) : $(if ($v4.Dhcp) {'DHCP'} else {$v4.Addr -join ','}) -> $($t.Address)/$($t.Prefix) gw $($t.Gateway)"
        }
        'fwprofile' { Invoke-OTHFwProfileItem $t }
        'fwrule'    { Invoke-OTHFwRuleItem $t }
        default { throw "Type non supporté : $($Item.Type)" }
    }
}

# ---------- Exécution d'un plan ----------
function Invoke-OTHPlan {
    param([object[]]$Items, [switch]$Apply)
    foreach ($it in $Items) {
        $r = New-OTHResult -Domain $it.Domain -Id $it.Id -Title $it.Title -Status 'Error' -Severity $it.Severity -Impact $it.Impact -Reboot $it.Reboot
        if ($it.Type -eq 'unsupported') {
            $r.Status = 'Skipped'; $r.Detail = $it.Target.Reason; $r; continue
        }
        try {
            $t = Test-OTHItem $it
            if ($t.NotApplicable) { $r.Status = 'Skipped'; $r.Current = $t.Current; $r.Detail = 'Non applicable : ce service n''existe pas sur cette machine.'; $r; continue }
            $r.Current = $t.Current; $r.Expected = $t.Expected
            if ($t.Compliant)            { $r.Status = 'Compliant' }
            elseif (-not $Apply)         { $r.Status = 'NonCompliant' }
            elseif ($script:OTH.DryRun)  { $r.Status = 'WouldApply' }
            else {
                Invoke-OTHItem $it
                $t2 = Test-OTHItem $it
                $r.After = $t2.Current
                if ($t2.Compliant) { $r.Status = 'Applied' } else { $r.Status = 'Error'; $r.Detail = 'Valeur non conforme après application.' }
            }
        } catch {
            $r.Status = 'Error'; $r.Detail = $_.Exception.Message
            Write-OTHLog ERROR "$($it.Id) : $($_.Exception.Message)"
        }
        $r
    }
}

#endregion
#region Firewall.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Pare-feu Windows : profils (activation, action par défaut entrante / sortante) et règles.
#  Moteur : objet COM HNetCfg.FwPolicy2 (Windows 7 / Server 2008 R2 et suivants) : indépendant de la langue, sans analyse de texte,
#  sans exécutable externe. Même discipline que le reste de l'outil : simulation, sauvegarde avant modification, rollback.
#  Portée VOLONTAIREMENT limitée pour les règles :
#    - AJOUTER / RETIRER : seulement les règles créées par WerbOTHarden (groupe « WerbOTHarden », préfixe « WerbOTH - »)
#    - ACTIVER / DÉSACTIVER : n'importe quelle règle, par son nom exact (état sauvegardé)
#    - jamais de modification des autres propriétés d'une règle existante, jamais d'import / export de stratégie
# ============================================================

$script:FwBit = @{ Domain = 1; Private = 2; Public = 4 }
$script:FwGroup = 'WerbOTHarden'
$script:FwPrefix = 'WerbOTH - '

function Get-OTHFwPolicy { New-Object -ComObject HNetCfg.FwPolicy2 }

function Get-OTHFwProfileNames([string]$P) {
    if ($P -eq 'All' -or -not $P) { return @('Domain', 'Private', 'Public') }
    @($P)
}

function ConvertTo-OTHFwProfilesMask([string]$P) {
    $m = 0; foreach ($n in (Get-OTHFwProfileNames $P)) { $m = $m -bor $script:FwBit[$n] }; $m
}

function Get-OTHFwProp($Obj, [string]$Name, $Arg) {
    $Obj.GetType().InvokeMember($Name, 'GetProperty', $null, $Obj, @($Arg))
}
function Set-OTHFwProp($Obj, [string]$Name, $Arg, $Value) {
    [void]$Obj.GetType().InvokeMember($Name, 'SetProperty', $null, $Obj, @($Arg, $Value))
}

# ---------------- Profils ----------------
function Get-OTHFwProfileState([string]$Profile) {
    $fw = Get-OTHFwPolicy; $b = $script:FwBit[$Profile]
    @{ Enabled = [bool](Get-OTHFwProp $fw 'FirewallEnabled' $b)
       In  = $(if ([int](Get-OTHFwProp $fw 'DefaultInboundAction' $b) -eq 1) { 'Allow' } else { 'Block' })
       Out = $(if ([int](Get-OTHFwProp $fw 'DefaultOutboundAction' $b) -eq 1) { 'Allow' } else { 'Block' }) }
}

function Format-OTHFwProfileState($s) { 'activé {0} ; entrant {1} ; sortant {2}' -f $(if ($s.Enabled) { 'oui' } else { 'NON' }), $s.In, $s.Out }

function Test-OTHFwProfileItem($t) {
    $s = Get-OTHFwProfileState $t.Profile
    $ok = $true; $exp = @()
    if ($null -ne $t.Enabled) { $exp += 'activé ' + $(if ($t.Enabled) { 'oui' } else { 'NON' }); if ($s.Enabled -ne [bool]$t.Enabled) { $ok = $false } }
    if ($t.In)  { $exp += 'entrant ' + $t.In;  if ($s.In -ne $t.In) { $ok = $false } }
    if ($t.Out) { $exp += 'sortant ' + $t.Out; if ($s.Out -ne $t.Out) { $ok = $false } }
    @{ Compliant = $ok; Current = (Format-OTHFwProfileState $s); Expected = ($exp -join ' ; ') }
}

function Invoke-OTHFwProfileItem($t) {
    $fw = Get-OTHFwPolicy; $b = $script:FwBit[$t.Profile]; $s = Get-OTHFwProfileState $t.Profile
    Add-OTHBackup @{ Type = 'fwprofile'; Name = "profil $($t.Profile)"; Profile = $t.Profile; Enabled = [bool]$s.Enabled; In = $s.In; Out = $s.Out }
    if ($null -ne $t.Enabled) { Set-OTHFwProp $fw 'FirewallEnabled' $b ([bool]$t.Enabled) }
    if ($t.In)  { Set-OTHFwProp $fw 'DefaultInboundAction' $b $(if ($t.In -eq 'Allow') { 1 } else { 0 }) }
    if ($t.Out) { Set-OTHFwProp $fw 'DefaultOutboundAction' $b $(if ($t.Out -eq 'Allow') { 1 } else { 0 }) }
    Write-OTHLog CHANGE ("pare-feu profil {0} : {1} -> {2}" -f $t.Profile, (Format-OTHFwProfileState $s), (Format-OTHFwProfileState (Get-OTHFwProfileState $t.Profile)))
}

# ---------------- Règles ----------------
function Find-OTHFwRules([string]$Name) {
    $fw = Get-OTHFwPolicy
    @($fw.Rules | Where-Object { $_.Name -eq $Name })
}

function Format-OTHFwRule($r) {
    $dir = if ([int]$r.Direction -eq 1) { 'entrant' } else { 'sortant' }
    $act = if ([int]$r.Action -eq 1) { 'autorise' } else { 'bloque' }
    $pr  = switch ([int]$r.Protocol) { 6 { 'tcp' } 17 { 'udp' } 256 { 'tout protocole' } default { [string]$r.Protocol } }
    $ports = if ([int]$r.Direction -eq 1) { [string]$r.LocalPorts } else { [string]$r.RemotePorts }
    '{0} {1} {2}{3} ; adresses distantes {4} ; {5}' -f $dir, $act, $pr, $(if ($ports -and $ports -ne '*') { " ports $ports" } else { '' }), $(if ($r.RemoteAddresses) { [string]$r.RemoteAddresses } else { '*' }), $(if ($r.Enabled) { 'activée' } else { 'désactivée' })
}

function Test-OTHFwRuleItem($t) {
    $found = @(Find-OTHFwRules $t.Name)
    switch ($t.Op) {
        'add' {
            if (-not $found.Count) { return @{ Compliant = $false; Current = '<absente>'; Expected = ('règle « ' + $t.Name + ' » : ' + $t.Summary) } }
            $r = $found[0]
            $ok = ([int]$r.Direction -eq [int]$t.Direction) -and ([int]$r.Action -eq [int]$t.Action) -and ([int]$r.Protocol -eq [int]$t.Protocol) -and [bool]$r.Enabled -and ([string]$r.Grouping -eq $script:FwGroup)
            return @{ Compliant = $ok; Current = (Format-OTHFwRule $r); Expected = ('règle « ' + $t.Name + ' » : ' + $t.Summary) }
        }
        'remove' {
            if (-not $found.Count) { return @{ Compliant = $true; Current = '<absente>'; Expected = '<absente>' } }
            return @{ Compliant = $false; Current = (Format-OTHFwRule $found[0]); Expected = '<absente>' }
        }
        default {   # enable | disable
            if (-not $found.Count) { return @{ Compliant = $true; NotApplicable = $true; Current = '<règle introuvable>'; Expected = 'n/a' } }
            $want = ($t.Op -eq 'enable')
            return @{ Compliant = ([bool]$found[0].Enabled -eq $want); Current = (Format-OTHFwRule $found[0]); Expected = $(if ($want) { 'activée' } else { 'désactivée' }) }
        }
    }
}

function Invoke-OTHFwRuleItem($t) {
    $fw = Get-OTHFwPolicy
    switch ($t.Op) {
        'add' {
            $old = @(Find-OTHFwRules $t.Name)
            if ($old.Count) {
                if ([string]$old[0].Grouping -ne $script:FwGroup) { throw "Une règle de ce nom existe déjà et n'a pas été créée par WerbOTHarden : $($t.Name)" }
                Add-OTHBackup @{ Type = 'fwrule'; Name = $t.Name; Op = 'restore'; Rule = (ConvertTo-OTHFwRuleSnapshot $old[0]) }
                $fw.Rules.Remove($t.Name)
            } else { Add-OTHBackup @{ Type = 'fwrule'; Name = $t.Name; Op = 'added' } }
            $r = New-Object -ComObject HNetCfg.FWRule
            $r.Name = $t.Name; $r.Description = 'Créée par WerbOTHarden (retirer avec « Retirer une règle de pare-feu »)'; $r.Grouping = $script:FwGroup
            $r.Direction = [int]$t.Direction; $r.Action = [int]$t.Action; $r.Protocol = [int]$t.Protocol
            if ($t.Ports) { if ([int]$t.Direction -eq 1) { $r.LocalPorts = $t.Ports } else { $r.RemotePorts = $t.Ports } }
            if ($t.Remote) { $r.RemoteAddresses = $t.Remote }
            $r.Profiles = [int]$t.Profiles; $r.Enabled = $true
            $fw.Rules.Add($r)
            Write-OTHLog CHANGE "pare-feu règle ajoutée : $($t.Name) ($($t.Summary))"
        }
        'remove' {
            $f = @(Find-OTHFwRules $t.Name)
            if (-not $f.Count) { return }
            if ([string]$f[0].Grouping -ne $script:FwGroup) { throw "Suppression refusée : la règle « $($t.Name) » n'a pas été créée par WerbOTHarden (désactivez-la plutôt)." }
            Add-OTHBackup @{ Type = 'fwrule'; Name = $t.Name; Op = 'restore'; Rule = (ConvertTo-OTHFwRuleSnapshot $f[0]) }
            $fw.Rules.Remove($t.Name)
            Write-OTHLog CHANGE "pare-feu règle retirée : $($t.Name)"
        }
        default {
            $f = @(Find-OTHFwRules $t.Name)
            if (-not $f.Count) { throw "Règle introuvable : $($t.Name)" }
            Add-OTHBackup @{ Type = 'fwrule'; Name = $t.Name; Op = 'enabled'; Enabled = [bool]$f[0].Enabled }
            foreach ($r in $f) { $r.Enabled = ($t.Op -eq 'enable') }
            Write-OTHLog CHANGE "pare-feu règle $($t.Op) : $($t.Name)"
        }
    }
}

# Instantané d'une règle (pour la recréer au rollback) : uniquement des valeurs simples
function ConvertTo-OTHFwRuleSnapshot($r) {
    @{ Name = [string]$r.Name; Description = [string]$r.Description; Grouping = [string]$r.Grouping; Direction = [int]$r.Direction; Action = [int]$r.Action; Protocol = [int]$r.Protocol
       LocalPorts = [string]$r.LocalPorts; RemotePorts = [string]$r.RemotePorts; RemoteAddresses = [string]$r.RemoteAddresses; Profiles = [int]$r.Profiles; Enabled = [bool]$r.Enabled }
}

# Restauration (appelée par Restore-OTHEntry)
function Restore-OTHFwEntry($e) {
    $fw = Get-OTHFwPolicy
    if ($e.Type -eq 'fwprofile') {
        $b = $script:FwBit[[string]$e.Profile]
        Set-OTHFwProp $fw 'FirewallEnabled' $b ([bool]$e.Enabled)
        Set-OTHFwProp $fw 'DefaultInboundAction' $b $(if ($e.In -eq 'Allow') { 1 } else { 0 })
        Set-OTHFwProp $fw 'DefaultOutboundAction' $b $(if ($e.Out -eq 'Allow') { 1 } else { 0 })
        return
    }
    switch ($e.Op) {
        'added'   { $fw.Rules.Remove([string]$e.Name) }
        'enabled' { foreach ($r in @(Find-OTHFwRules ([string]$e.Name))) { $r.Enabled = [bool]$e.Enabled } }
        'restore' {
            $s = $e.Rule
            foreach ($x in @(Find-OTHFwRules ([string]$s.Name))) { $fw.Rules.Remove([string]$s.Name); break }
            $r = New-Object -ComObject HNetCfg.FWRule
            $r.Name = [string]$s.Name; $r.Description = [string]$s.Description; $r.Grouping = [string]$s.Grouping
            $r.Direction = [int]$s.Direction; $r.Action = [int]$s.Action; $r.Protocol = [int]$s.Protocol
            if ($s.LocalPorts) { $r.LocalPorts = [string]$s.LocalPorts }
            if ($s.RemotePorts) { $r.RemotePorts = [string]$s.RemotePorts }
            if ($s.RemoteAddresses) { $r.RemoteAddresses = [string]$s.RemoteAddresses }
            $r.Profiles = [int]$s.Profiles; $r.Enabled = [bool]$s.Enabled
            $fw.Rules.Add($r)
        }
        default { throw "Opération de sauvegarde pare-feu inconnue : $($e.Op)" }
    }
}

# ---------------- Plans (éléments du moteur) ----------------
function Get-OTHFwSetItems($p) {
    foreach ($n in (Get-OTHFwProfileNames $p.FwProfile)) {
        New-OTHItem -Domain $script:NetDomain -Id ('FW-' + $n.ToUpper()) -Title ('Pare-feu : profil ' + $n) -Type 'fwprofile' `
            -Target @{ Profile = $n; Enabled = $p.FwState; In = $p.FwIn; Out = $p.FwOut } -Severity 'high' -Impact 'high'
    }
}

function Get-OTHFwRuleDisplayName([string]$Name) {
    $n = $Name.Trim()
    if ($n.StartsWith($script:FwPrefix, [StringComparison]::OrdinalIgnoreCase)) { $n = $n.Substring($script:FwPrefix.Length) }
    $script:FwPrefix + $n
}

function Get-OTHFwAddItem($p) {
    $name = Get-OTHFwRuleDisplayName $p.RuleName
    $dir = if ($p.RuleDir -eq 'in') { 1 } else { 2 }
    $act = if ($p.RuleAction -eq 'allow') { 1 } else { 0 }
    $proto = switch ($p.RuleProto) { 'tcp' { 6 } 'udp' { 17 } default { 256 } }
    $sum = '{0} {1} {2}{3}{4}' -f $(if ($dir -eq 1) { 'entrant' } else { 'sortant' }), $(if ($act -eq 1) { 'autorise' } else { 'bloque' }), $p.RuleProto, $(if ($p.RulePorts) { ' ports ' + $p.RulePorts } else { '' }), $(if ($p.RuleAddr) { ' ; distant ' + $p.RuleAddr } else { '' })
    New-OTHItem -Domain $script:NetDomain -Id ('FWR-' + (($name -replace '[^A-Za-z0-9]', '').ToUpper())) -Title ('Pare-feu : ajouter la règle « ' + $name + ' »') -Type 'fwrule' `
        -Target @{ Op = 'add'; Name = $name; Direction = $dir; Action = $act; Protocol = $proto; Ports = $p.RulePorts; Remote = $p.RuleAddr; Profiles = (ConvertTo-OTHFwProfilesMask $p.FwProfile); Summary = $sum } -Severity 'high' -Impact 'high'
}

function Get-OTHFwDelItem($p) {
    $name = Get-OTHFwRuleDisplayName $p.RuleName
    $f = @(Find-OTHFwRules $name)
    if ($f.Count -and [string]$f[0].Grouping -ne $script:FwGroup) { throw "Suppression refusée : la règle « $name » n'a pas été créée par WerbOTHarden (désactivez-la plutôt)." }
    New-OTHItem -Domain $script:NetDomain -Id ('FWR-' + (($name -replace '[^A-Za-z0-9]', '').ToUpper())) -Title ('Pare-feu : retirer la règle « ' + $name + ' »') -Type 'fwrule' `
        -Target @{ Op = 'remove'; Name = $name } -Severity 'medium' -Impact 'medium'
}

function Get-OTHFwStateItem($p) {
    New-OTHItem -Domain $script:NetDomain -Id ('FWR-' + (($p.RuleName -replace '[^A-Za-z0-9]', '').ToUpper())) -Title ('Pare-feu : ' + $(if ($p.RuleEnable) { 'activer' } else { 'désactiver' }) + ' la règle « ' + $p.RuleName + ' »') -Type 'fwrule' `
        -Target @{ Op = $(if ($p.RuleEnable) { 'enable' } else { 'disable' }); Name = $p.RuleName } -Severity 'high' -Impact 'high'
}

function Get-OTHFwInfoResult($Key, $p) {
    $w = switch ($Key) {
        'fwset' { 'Fixer l''action entrante par défaut sur Block, ou désactiver le profil, change ce que la machine accepte. Une session à distance (RDP, WinRM, VNC) que aucune règle n''autorise sera COUPÉE : gardez un accès local et testez d''abord sur une machine de test. Désactiver le pare-feu d''un profil n''est jamais recommandé, même en OT : préférez des règles précises.' }
        'fwadd' { 'Une règle « autorise » ouvre un flux : limitez-la à des adresses distantes précises et à des ports précis. Elle est créée dans le groupe WerbOTHarden : vous pourrez la retirer avec « Retirer une règle de pare-feu ».' }
        'fwstate' { 'Désactiver une règle fournie par Windows peut couper un service (partage, découverte, mises à jour). Vérifiez son rôle avant. L''état précédent est sauvegardé.' }
        default { '' }
    }
    New-OTHNetResult -Id 'FW-INFO' -Title 'Pare-feu Windows : à savoir avant d''appliquer' -Current $(if ($Key -eq 'fwset') { (@(Get-OTHFwProfileNames $p.FwProfile | ForEach-Object { $_ + ' : ' + (Format-OTHFwProfileState (Get-OTHFwProfileState $_)) }) -join ' | ') } else { '' }) -Detail $w
}

#endregion
#region Modules.ps1
# ============================================================
#  OT-Harden - Domaines de base : DNS, NTP, Windows Update
#  Chaque domaine fournit un PLAN (éléments) et un ETAT (résultats Info).
# ============================================================

# ------------------------------ DNS ------------------------------
function Get-OTHDnsPlan([string[]]$Servers) {
    foreach ($a in (Get-OTHAdapters)) {
        New-OTHItem -Domain 'DNS' -Id ('DNS-{0}' -f $a.Index) -Title ('Serveurs DNS - ' + $a.Description) -Type 'dns' `
            -Target @{ Index = [int]$a.Index; Servers = @($Servers) } -Severity 'medium' -Impact 'low'
    }
}

function Get-OTHDnsInfo {
    foreach ($a in (Get-OTHAdapters)) {
        $cur = @($a.DNSServerSearchOrder)
        New-OTHResult -Domain 'DNS' -Id ('DNS-{0}' -f $a.Index) -Title ('Serveurs DNS - ' + $a.Description) -Status 'Info' `
            -Current $(if ($cur.Count) { $cur -join ', ' } else { '<aucun / DHCP>' }) -Detail $(if ($a.DHCPEnabled) { 'DHCP activé' } else { 'IP statique' })
    }
}

# ------------------------------ NTP ------------------------------
$script:W32 = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time'

function Get-OTHNtpPlan([string[]]$Servers) {
    $peers = (@($Servers) | ForEach-Object { "$_,0x9" }) -join ' '
    @(
        (New-OTHItem -Domain 'NTP' -Id 'NTP-001' -Title 'Mode de synchronisation : serveurs manuels (Type=NTP)' -Type 'registry' `
            -Target @{ Path = "$script:W32\Parameters"; Name = 'Type'; Kind = 'String'; Value = 'NTP' } -Severity 'medium' -Impact 'low'),
        (New-OTHItem -Domain 'NTP' -Id 'NTP-002' -Title 'Liste des serveurs NTP' -Type 'registry' `
            -Target @{ Path = "$script:W32\Parameters"; Name = 'NtpServer'; Kind = 'String'; Value = $peers } -Severity 'medium' -Impact 'low'),
        (New-OTHItem -Domain 'NTP' -Id 'NTP-003' -Title 'Fournisseur NtpClient activé' -Type 'registry' `
            -Target @{ Path = "$script:W32\TimeProviders\NtpClient"; Name = 'Enabled'; Kind = 'DWord'; Value = 1 } -Severity 'medium' -Impact 'low'),
        (New-OTHItem -Domain 'NTP' -Id 'NTP-004' -Title 'Service W32Time : automatique et démarré' -Type 'service' `
            -Target @{ Name = 'W32Time'; Startup = 'Automatic'; State = 'Running' } -Severity 'medium' -Impact 'low')
    )
}

function Get-OTHNtpInfo {
    $p = Get-OTHRegState -Path "$script:W32\Parameters" -Name 'Type'
    $s = Get-OTHRegState -Path "$script:W32\Parameters" -Name 'NtpServer'
    $i = Get-OTHServiceInfo 'W32Time'
    New-OTHResult -Domain 'NTP' -Id 'NTP-INFO' -Title 'Client NTP (W32Time)' -Status 'Info' `
        -Current ('Type={0} ; NtpServer={1} ; Service={2}/{3}' -f (Format-OTHValue $p.Value $p.Exists), (Format-OTHValue $s.Value $s.Exists), $(if ($i) { $i.Startup } else { 'absent' }), $(if ($i) { $i.Status } else { '-' }))
}

# Après application : recharger la configuration W32Time
function Invoke-OTHNtpRefresh {
    $out = @()
    try {
        Restart-Service -Name W32Time -Force -ErrorAction Stop
        $out += (& w32tm /config /update 2>&1 | Out-String).Trim()
        $out += (& w32tm /resync /nowait 2>&1 | Out-String).Trim()
        Write-OTHLog INFO 'W32Time rechargé (config /update, resync demandé)'
    } catch { Write-OTHLog WARN "Rechargement W32Time : $($_.Exception.Message)"; $out += $_.Exception.Message }
    ($out -join ' | ')
}

# Après application : prise en compte immédiate de la configuration (équivalent du « Restart-Service wuauserv » du script d'origine).
# Pas de gpupdate : la stratégie est LOCALE, écrite directement dans le registre. Jamais de redémarrage pendant une installation.
function Invoke-OTHUpdateRefresh {
    try {
        $svc = Get-Service -Name wuauserv -ErrorAction Stop
        if ($svc.Status -ne 'Running') { return 'wuauserv arrêté : la configuration sera lue à son prochain démarrage.' }
        if (Get-Process -Name TiWorker, wusa -ErrorAction SilentlyContinue) { return 'Installation en cours : wuauserv n''est pas redémarré (relancez-le ou redémarrez la machine après l''installation).' }
        Restart-Service -Name wuauserv -Force -ErrorAction Stop
        Write-OTHLog INFO 'wuauserv redémarré (prise en compte immédiate de la configuration Windows Update)'
        'wuauserv redémarré : configuration prise en compte.'
    } catch { Write-OTHLog WARN "Rechargement wuauserv : $($_.Exception.Message)"; $_.Exception.Message }
}

# ------------------------- Windows Update -------------------------
$script:WU = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'

function Get-OTHUpdatePlan {
    param([ValidateSet('Unmanaged', 'Manual', 'Notify', 'Server', 'Blocked')][string]$Mode, [string]$Server)
    $au = "$script:WU\AU"
    $reg = New-Object System.Collections.ArrayList
    function Add-R($n, $path, $name, $kind, $value, $ensure = 'present', $sev = 'medium', $imp = 'low') {
        [void]$reg.Add((New-OTHItem -Domain 'WindowsUpdate' -Id $n -Title ("Windows Update : $name" + $(if ($ensure -eq 'absent') { ' (absent)' } else { " = $value" })) -Type 'registry' `
            -Target @{ Path = $path; Name = $name; Kind = $kind; Value = $value; Ensure = $ensure } -Severity $sev -Impact $imp))
    }
    $noAuto = ($Mode -ne 'Unmanaged')
    # Notify : stratégie « mises à jour automatiques » ACTIVE mais en notification (AUOptions = 2 : l'opérateur valide le téléchargement et l'installation)
    Add-R 'WU-001' $au 'NoAutoUpdate' 'DWord' $(if ($Mode -eq 'Notify') { 0 } else { 1 }) $(if ($noAuto) { 'present' } else { 'absent' })
    Add-R 'WU-002' $au 'NoAutoRebootWithLoggedOnUsers' 'DWord' 1 $(if ($noAuto) { 'present' } else { 'absent' })
    Add-R 'WU-003' $au 'UseWUServer' 'DWord' 1 $(if ($Mode -eq 'Server') { 'present' } else { 'absent' })
    Add-R 'WU-004' $script:WU 'WUServer' 'String' $Server $(if ($Mode -eq 'Server') { 'present' } else { 'absent' })
    Add-R 'WU-005' $script:WU 'WUStatusServer' 'String' $Server $(if ($Mode -eq 'Server') { 'present' } else { 'absent' })
    Add-R 'WU-006' $script:WU 'DoNotConnectToWindowsUpdateInternetLocations' 'DWord' 1 $(if ($Mode -in 'Server', 'Blocked') { 'present' } else { 'absent' })
    Add-R 'WU-007' $script:WU 'DisableWindowsUpdateAccess' 'DWord' 1 $(if ($Mode -eq 'Blocked') { 'present' } else { 'absent' }) 'high' 'medium'
    Add-R 'WU-009' $au 'AUOptions' 'DWord' 2 $(if ($Mode -eq 'Notify') { 'present' } else { 'absent' }) 'low' 'low'
    Add-R 'WU-010' $au 'AlwaysAutoRebootAtScheduledTime' 'DWord' 0 $(if ($Mode -eq 'Notify') { 'present' } else { 'absent' }) 'low' 'low'
    $items = @($reg)
    if ($Mode -eq 'Blocked') {
        $items += New-OTHItem -Domain 'WindowsUpdate' -Id 'WU-008' -Title 'Service wuauserv : désactivé et arrêté' -Type 'service' `
            -Target @{ Name = 'wuauserv'; Startup = 'Disabled'; State = 'Stopped' } -Severity 'high' -Impact 'medium'
    } elseif ($Mode -in 'Manual', 'Notify', 'Server') {
        $items += New-OTHItem -Domain 'WindowsUpdate' -Id 'WU-008' -Title 'Service wuauserv : démarrage manuel (MAJ à la demande)' -Type 'service' `
            -Target @{ Name = 'wuauserv'; Startup = 'Manual' } -Severity 'low' -Impact 'low'
        # Service d'orchestration (Windows 10 / Server 2016+) : absent des versions plus anciennes = « Ignoré »
        $items += New-OTHItem -Domain 'WindowsUpdate' -Id 'WU-011' -Title 'Service UsoSvc (orchestrateur de mise à jour) : démarrage manuel' -Type 'service' `
            -Target @{ Name = 'UsoSvc'; Startup = 'Manual' } -Severity 'low' -Impact 'low'
    }
    $items
}

function Get-OTHUpdateMode {
    $g = { param($p, $n) (Get-OTHRegState -Path $p -Name $n) }
    $dis = & $g $script:WU 'DisableWindowsUpdateAccess'
    $use = & $g "$script:WU\AU" 'UseWUServer'
    $noa = & $g "$script:WU\AU" 'NoAutoUpdate'
    $srv = & $g $script:WU 'WUServer'
    $auo = & $g "$script:WU\AU" 'AUOptions'
    if ($dis.Exists -and [int]$dis.Value -eq 1) { return @{ Mode = 'Blocked'; Server = '' } }
    if ($use.Exists -and [int]$use.Value -eq 1) { return @{ Mode = 'Server'; Server = [string]$srv.Value } }
    if ($noa.Exists -and [int]$noa.Value -eq 1) { return @{ Mode = 'Manual'; Server = '' } }
    if ($noa.Exists -and [int]$noa.Value -eq 0 -and $auo.Exists -and [int]$auo.Value -eq 2) { return @{ Mode = 'Notify'; Server = '' } }
    @{ Mode = 'Unmanaged'; Server = '' }
}

function Get-OTHUpdateInfo {
    $m = Get-OTHUpdateMode
    $svc = Get-OTHServiceInfo 'wuauserv'
    New-OTHResult -Domain 'WindowsUpdate' -Id 'WU-INFO' -Title 'Mode Windows Update détecté' -Status 'Info' `
        -Current ('{0}{1} ; wuauserv={2}/{3}' -f $m.Mode, $(if ($m.Server) { " ($($m.Server))" } else { '' }), $(if ($svc) { $svc.Startup } else { 'absent' }), $(if ($svc) { $svc.Status } else { '-' })) `
        -Detail 'Unmanaged = défaut Windows (MAJ automatiques possibles) | Manual = pas d''automatique | Notify = notification, l''opérateur valide | Server = WSUS | Blocked = interdit'
}

#endregion
#region Network.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Réseau : diagnostic local, tests actifs (sur demande), exposition, configuration IP
#  Reprise des commandes réseau de l'ancien carnet PSbook (legacy/commands.csv), réécrites
#  conformément à la charte : aucune chaîne évaluée (pas d'Invoke-Expression), paramètres validés
#  par liste blanche, exécutables système appelés par chemin absolu, aucune écriture disque.
#  Compatibilité : PS 5.1 / Windows 7 SP1+ (repli WMI/.NET quand un cmdlet moderne est absent).
# ============================================================

$script:NetMaxRows = 200

# Paramètre -> libellé de la grille GUI (source unique ; le jeton de domaine GUI est 'Net' + nom)
$script:NetParamLabel = [ordered]@{
    Target = 'CIBLE'; Port = 'PORT'; DnsServer = 'SERVEUR_DNS'; Iface = 'INTERFACE'; Count = 'NB_PINGS'
    Ip = 'IP'; Prefix = 'PREFIXE'; Gateway = 'PASSERELLE'; Links = 'LIAISONS'
    Exe = 'PROGRAMME'; ExeName = 'NOM_ENTREE'; ExeArgs = 'ARGUMENTS'
    FwProfile = 'PROFIL_PAREFEU'; FwState = 'ETAT_PAREFEU'; FwIn = 'ENTRANT_DEFAUT'; FwOut = 'SORTANT_DEFAUT'
    RuleName = 'NOM_REGLE'; RuleDir = 'SENS_REGLE'; RuleAction = 'ACTION_REGLE'; RuleProto = 'PROTOCOLE_REGLE'; RulePorts = 'PORTS_REGLE'; RuleAddr = 'ADRESSES_DISTANTES'; RuleEnable = 'ACTIVER_REGLE'
}
$script:NetParamHelp = @{
    Target = 'Hôte ou IP à tester (aucune cible par défaut)'; Port = 'Port 1-65535 (tests de protocole : vide = port par défaut)'
    DnsServer = 'IP du serveur DNS interrogé (vide = serveur du poste)'; Iface = 'Nom de la carte (ex. Ethernet) ; vide = toutes'
    Count = 'Nombre de requêtes 1-10 (défaut 4)'; Ip = 'Adresse IPv4 statique à fixer'; Prefix = 'Longueur de préfixe 8-30 (ex. 24)'
    Gateway = 'Passerelle IPv4 (vide = inchangée)'
    Links = 'Profil (dockprotosim, segmentation-ot ; list = lister) ou chemin d''un fichier .json'
    Exe = 'Chemin COMPLET du programme (.exe, .com, .bat, .cmd) sur un disque local, ex. C:\Outils\supervision.exe'
    ExeName = 'Nom de l''entrée de démarrage (vide = WerbOTH_ + nom du fichier) ; pour retirer : nom exact de l''entrée'
    ExeArgs = 'Arguments facultatifs (200 caractères, ni guillemet ni caractère de contrôle)'
    FwProfile = 'Domain | Private | Public | All (tous les profils)'
    FwState = 'on | off : pare-feu activé ou non sur le profil (vide = inchangé)'
    FwIn = 'allow | block : action entrante par défaut (vide = inchangée)'
    FwOut = 'allow | block : action sortante par défaut (vide = inchangée)'
    RuleName = 'Nom de la règle (60 caractères) ; préfixe « WerbOTH - » ajouté. Activer / désactiver : nom EXACT de la règle'
    RuleDir = 'in (entrant) | out (sortant)'
    RuleAction = 'allow (autorise) | block (bloque)'
    RuleProto = 'tcp | udp | any'
    RulePorts = 'Ports : 502 ou 502,44818 ou 1000-2000 (tcp / udp seulement ; vide = tous)'
    RuleAddr = 'Adresses distantes : 10.0.0.5 ; 10.0.0.0/24 ; 10.0.0.1-10.0.0.9 ; LocalSubnet ; listes séparées par des virgules. Obligatoire pour autoriser en entrée'
    RuleEnable = 'on | off : activer ou désactiver la règle'
}

# ------------------------------------------------------------
#  Catalogue (Group : diag = local sans trafic | test = actif sur demande | expo = exposition | conf = modifiant)
# ------------------------------------------------------------
function Get-OTHNetTools {
    @(
        @{ Key = 'ipcfg';    Group = 'diag'; Name = 'Configuration IP';           Req = @(); Opt = @('Iface'); Desc = 'Adresses, masques, passerelles, DHCP, DNS et MAC de chaque carte active.' }
        @{ Key = 'ifstat';   Group = 'diag'; Name = 'Statistiques interfaces'; Req = @(); Opt = @('Iface'); Desc = 'État, débit, octets/paquets reçus et émis, erreurs et rejets.' }
        @{ Key = 'conn';     Group = 'diag'; Name = 'Connexions TCP établies';    Req = @(); Opt = @(); Desc = 'Connexions établies avec le processus associé (PID visible en administrateur).' }
        @{ Key = 'listen';   Group = 'diag'; Name = 'Ports TCP en écoute';        Req = @(); Opt = @(); Desc = 'Ports ouverts sur le poste et processus associé : surface d''attaque locale.' }
        @{ Key = 'arp';      Group = 'diag'; Name = 'Table ARP';                  Req = @(); Opt = @(); Desc = 'Voisins IPv4 connus (adresse IP, MAC, état).' }
        @{ Key = 'route';    Group = 'diag'; Name = 'Table de routage IPv4';      Req = @(); Opt = @(); Desc = 'Routes IPv4 actives, triées par métrique.' }
        @{ Key = 'dnscache'; Group = 'diag'; Name = 'Cache DNS client';           Req = @(); Opt = @(); Desc = 'Contenu du cache du client DNS.' }
        @{ Key = 'proxy';    Group = 'diag'; Name = 'Proxy WinHTTP';              Req = @(); Opt = @(); Desc = 'Configuration du proxy système (WinHTTP).' }
        @{ Key = 'profile';  Group = 'diag'; Name = 'Profil réseau';              Req = @(); Opt = @(); Desc = 'Catégorie du réseau (Public / Privé / Domaine) et connectivité.' }
        @{ Key = 'time';     Group = 'diag'; Name = 'Synchro horaire (W32Time)';    Req = @(); Opt = @(); Desc = 'État local de W32Time : source, strate, dernière synchronisation (aucune requête émise).' }

        @{ Key = 'ping';     Group = 'test'; Name = 'Ping';                       Req = @('Target'); Opt = @('Count'); Active = $true; Desc = 'ICMP vers la cible. Émet du trafic : uniquement au clic sur Exécuter.' }
        @{ Key = 'port';     Group = 'test'; Name = 'Test de port TCP';           Req = @('Target', 'Port'); Opt = @(); Active = $true; Desc = 'Tentative de connexion TCP (délai 3 s) : ouvert, fermé ou filtré.' }
        @{ Key = 'trace';    Group = 'test'; Name = 'Traceroute';                 Req = @('Target'); Opt = @(); Active = $true; Desc = 'Chemin réseau jusqu''à la cible (tracert, sans résolution de noms ; peut durer 1 à 2 min).' }
        @{ Key = 'resolve';  Group = 'test'; Name = 'Résolution DNS';             Req = @('Target'); Opt = @('DnsServer'); Active = $true; Desc = 'Résout un nom (ou une IP, en inverse) via le serveur indiqué. Requête DNS uniquement (ni LLMNR ni NetBIOS).' }

        @{ Key = 'modbus';   Group = 'indus'; Name = 'Modbus/TCP : identité';  Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Lit l''identité (fonction 0x2B/0x0E, LECTURE SEULE) d''un équipement Modbus. Port 502 par défaut. Aucune écriture n''est jamais émise.' }
        @{ Key = 's7';       Group = 'indus'; Name = 'Siemens S7 : ISO-TSAP'; Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Demande de connexion COTP seule (port 102) : vérifie qu''un automate S7 répond. Aucune lecture ni écriture de données.' }
        @{ Key = 'enip';     Group = 'indus'; Name = 'EtherNet/IP : identité';   Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Commande List Identity (lecture seule, port 44818) : fabricant, produit, révision, n° de série.' }
        @{ Key = 'opcua';    Group = 'indus'; Name = 'OPC UA : Hello';                Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Message Hello/Acknowledge (port 4840) : vérifie qu''un serveur OPC UA répond. Aucune session ouverte.' }
        @{ Key = 'iec104';   Group = 'indus'; Name = 'IEC 104 : TESTFR';      Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Trame de test de liaison TESTFR (port 2404), sans démarrage de transfert de données.' }

        @{ Key = 'ntp';      Group = 'it'; Name = 'NTP : requête d''heure';           Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Interroge un serveur NTP (UDP 123) : strate, décalage et délai. Ne modifie pas l''horloge du poste.' }
        @{ Key = 'http';     Group = 'it'; Name = 'HTTP : en-tête (HEAD)';            Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Requête HEAD sans proxy (port 80 par défaut) : code de réponse et serveur. Utile pour tester un WSUS (ex. port 8530).' }
        @{ Key = 'tls';      Group = 'it'; Name = 'TLS : certificat';    Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Poignée de main TLS (port 443 par défaut) : version, certificat, expiration. Aucune donnée applicative envoyée ; la chaîne n''est pas validée (diagnostic).' }
        @{ Key = 'banner';   Group = 'it'; Name = 'Bannière TCP'; Req = @('Target'); Opt = @('Port'); Active = $true; Desc = 'Se connecte (port 22 par défaut) et lit ce que le service annonce, sans rien envoyer.' }

        @{ Key = 'link';     Group = 'link'; Name = 'Test de liaison (attendu / constaté)'; Req = @('Target', 'Links'); Opt = @(); Active = $true
           Desc = 'Teste une liste de liaisons attendues (protocole + port : ouvert, fermé, filtré) vers la cible et compare au résultat : conforme / non conforme. Profils fournis ou fichier JSON. 3 s maximum par liaison, 64 liaisons maximum.' }

        @{ Key = 'fwprof';   Group = 'expo'; Name = 'Pare-feu : profils';         Req = @(); Opt = @(); Desc = 'État et actions par défaut des profils du pare-feu Windows.' }
        @{ Key = 'fwrules';  Group = 'expo'; Name = 'Pare-feu : règles entrantes'; Req = @(); Opt = @(); Desc = 'Règles entrantes actives qui autorisent le trafic (Windows 8 / 2012 et suivants).' }
        @{ Key = 'shares';   Group = 'expo'; Name = 'Partages réseau';            Req = @(); Opt = @(); Desc = 'Partages exposés par le poste (SMB).' }
        @{ Key = 'smbcfg';   Group = 'expo'; Name = 'Configuration SMB';          Req = @(); Opt = @(); Desc = 'SMBv1, SMBv2, signature et chiffrement côté serveur.' }

        @{ Key = 'ipset';    Group = 'conf'; Name = 'Adresse IP statique';        Req = @('Iface', 'Ip', 'Prefix'); Opt = @('Gateway'); Mutating = $true
           Desc = 'Fixe IP, masque et passerelle d''une carte (DHCP désactivé). Sauvegarde et rollback. ATTENTION : coupe la session si vous êtes connecté à distance par cette carte.' }
        @{ Key = 'fwset';    Group = 'fw'; Name = 'Profil de pare-feu : configurer'; Req = @('FwProfile'); Opt = @('FwState', 'FwIn', 'FwOut'); Mutating = $true
           Desc = 'Active ou désactive le pare-feu d''un profil (Domain, Private, Public) et fixe son action entrante et sortante par défaut. Sauvegarde et rollback. ATTENTION : bloquer l''entrant coupe les sessions à distance non autorisées par une règle.' }
        @{ Key = 'fwadd';    Group = 'fw'; Name = 'Règle de pare-feu : ajouter';      Req = @('RuleName', 'RuleDir', 'RuleAction', 'RuleProto'); Opt = @('RulePorts', 'RuleAddr', 'FwProfile'); Mutating = $true
           Desc = 'Crée une règle dans le groupe WerbOTHarden (entrante ou sortante, autorise ou bloque, protocole, ports, adresses distantes). Autoriser en entrée exige des ports et des adresses précis. Sauvegarde et rollback.' }
        @{ Key = 'fwdel';    Group = 'fw'; Name = 'Règle de pare-feu : retirer';      Req = @('RuleName'); Opt = @(); Mutating = $true
           Desc = 'Retire une règle créée par WerbOTHarden (jamais une règle de Windows ou d''un autre produit). Sauvegarde et rollback.' }
        @{ Key = 'fwstate';  Group = 'fw'; Name = 'Règle de pare-feu : activer / désactiver'; Req = @('RuleName', 'RuleEnable'); Opt = @(); Mutating = $true
           Desc = 'Active ou désactive une règle existante, par son nom exact. L''état précédent est sauvegardé. Désactiver une règle de Windows peut couper un service : vérifier son rôle.' }
        @{ Key = 'bootadd';  Group = 'boot'; Name = 'Ajouter un programme au démarrage'; Req = @('Exe'); Opt = @('ExeName', 'ExeArgs'); Mutating = $true
           Desc = 'Lance un programme à l''ouverture de session de tous les utilisateurs (clé Run de la machine). Chemin local contrôlé, SHA-256 et signature affichés ; sauvegarde et rollback.' }
        @{ Key = 'bootdel';  Group = 'boot'; Name = 'Retirer une entrée de démarrage'; Req = @('ExeName'); Opt = @(); Mutating = $true
           Desc = 'Retire une entrée de la clé Run de la machine (le programme lui-même n''est pas supprimé). Sauvegarde et rollback.' }
        @{ Key = 'dnsflush'; Group = 'conf'; Name = 'Vider le cache DNS';         Req = @(); Opt = @(); Mutating = $true; Desc = 'Purge le cache du client DNS (non réversible, sans effet persistant).' }
    )
}

# Port par défaut des tests de protocole (le champ PORT peut rester vide)
$script:NetDefaultPort = @{ modbus = 502; s7 = 102; enip = 44818; opcua = 4840; iec104 = 2404; ntp = 123; http = 80; tls = 443; banner = 22 }

function Get-OTHNetTool([string]$Key) {
    foreach ($t in (Get-OTHNetTools)) { if ($t.Key -eq $Key) { return $t } }
    $null
}

# Entrées de menu GUI d'un groupe (consommé par Get-OTHMenu)
function Get-OTHNetMenuItems([string]$Group) {
    foreach ($t in (Get-OTHNetTools | Where-Object { $_.Group -eq $Group })) {
        $doms = @(@($t.Req) + @($t.Opt) | ForEach-Object { 'Net' + $_ })
        @{ Key = 'net-' + $t.Key; Name = $t.Name; Apply = [bool]$t.Mutating; Domains = $doms; Desc = $t.Desc; Nature = $(if ($t.Mutating) { 'write' } elseif ($t.Group -in 'test', 'link', 'indus', 'it' -or $t.Active) { 'net' } else { 'read' }) }
    }
}

function Get-OTHNetSectionDomains([string]$Group) {
    $d = @()
    foreach ($i in (Get-OTHNetMenuItems $Group)) { $d += $i.Domains }
    @($d | Select-Object -Unique)
}

# ------------------------------------------------------------
#  Validation (liste blanche) et utilitaires IPv4
# ------------------------------------------------------------
function Test-OTHIpV4([string]$Value) {
    if ($Value -notmatch '^[0-9]{1,3}(\.[0-9]{1,3}){3}$') { return $false }
    $ip = $null
    [System.Net.IPAddress]::TryParse($Value, [ref]$ip)
}

function Test-OTHNetTarget([string]$Value) {
    if ([string]::IsNullOrWhiteSpace($Value) -or $Value.Length -gt 253) { return $false }
    if (Test-OTHIp $Value) { return ($Value -notmatch '^-') }
    $Value -match '^[A-Za-z0-9]([A-Za-z0-9.\-]*[A-Za-z0-9])?$'
}

function Test-OTHNetAlias([string]$Value) {
    $Value -match '^[\p{L}\p{N} ._()#\-]{1,64}$'
}

function ConvertTo-OTHIpValue([string]$Ip) {
    $b = ([System.Net.IPAddress]::Parse($Ip)).GetAddressBytes()
    ([int64]$b[0] -shl 24) + ([int64]$b[1] -shl 16) + ([int64]$b[2] -shl 8) + [int64]$b[3]
}

function ConvertTo-OTHMask([int]$Prefix) {
    if ($Prefix -lt 0 -or $Prefix -gt 32) { throw "Préfixe invalide : $Prefix" }
    $m = [int64]0
    if ($Prefix -gt 0) { $m = ([int64]4294967295 -shl (32 - $Prefix)) -band [int64]4294967295 }
    '{0}.{1}.{2}.{3}' -f (($m -shr 24) -band 255), (($m -shr 16) -band 255), (($m -shr 8) -band 255), ($m -band 255)
}

function ConvertTo-OTHPrefix([string]$Mask) {
    $n = 0
    foreach ($b in ([System.Net.IPAddress]::Parse($Mask)).GetAddressBytes()) { $v = [int]$b; while ($v -gt 0) { $n += ($v -band 1); $v = $v -shr 1 } }
    $n
}

# ------------------------------------------------------------
#  Programmes au démarrage (clé Run de la MACHINE). Ajout contrôlé : chemin local fixe, extension connue, hors dossiers
#  temporaires ou publics ; l'empreinte SHA-256 et la signature sont affichées ; sauvegarde et rollback par le moteur.
#  Une entrée de démarrage est un mécanisme de PERSISTANCE : jamais d'écriture sans administrateur, simulation par défaut.
# ------------------------------------------------------------
$script:BootRunKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'

function Test-OTHBootExe([string]$Path) {
    if ($Path.Length -gt 240 -or $Path -notmatch '^[A-Za-z]:\\[^<>:"/|?*\x00-\x1f]+$') { throw "Chemin invalide : indiquez un chemin complet local (ex. C:\Outils\app.exe), sans partage réseau ni caractère spécial : $Path" }
    if ($Path -match '(^|\\)\.\.?(\\|$)') { throw "Chemin invalide : « . » et « .. » sont interdits : $Path" }
    if ($Path -notmatch '\.(exe|com|bat|cmd)$') { throw 'Extension non acceptée : .exe, .com, .bat ou .cmd seulement.' }
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Fichier introuvable : $Path" }
    $full = (Get-Item -LiteralPath $Path).FullName
    $drv = $null; try { $drv = New-Object System.IO.DriveInfo ($full.Substring(0, 1)) } catch { }
    if (-not $drv -or $drv.DriveType -ne 'Fixed') { throw "Le programme doit être sur un disque local fixe (ni réseau, ni amovible) : $full" }
    foreach ($t in @($env:TEMP, $env:TMP)) { if ($t -and $full.StartsWith($t.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { throw "Dossier temporaire refusé (un programme de démarrage ne doit pas y résider) : $full" } }
    if ($full -match '(?i)\\(Downloads|Users\\Public|AppData\\Local\\Temp)\\') { throw "Dossier refusé (téléchargements, public ou temporaire) : $full" }
    $full
}

function Get-OTHBootInfoResult($p) {
    $h = 'indisponible'; try { $h = (Get-FileHash -LiteralPath $p.Exe -Algorithm SHA256 -ErrorAction Stop).Hash.ToLower() } catch { }
    $sig = 'non vérifiée'
    try { $s = Get-AuthenticodeSignature -LiteralPath $p.Exe -ErrorAction Stop; $sig = [string]$s.Status; if ($s.SignerCertificate) { $sig += ' : ' + $s.SignerCertificate.Subject } } catch { }
    $warn = @('Ce programme sera lancé à l''ouverture de session de TOUS les utilisateurs (HKLM Run) : vérifiez son origine et son empreinte avant d''appliquer.')
    if ($p.Exe -match '(?i)\\Users\\') { $warn += 'Il se trouve dans un profil utilisateur : un utilisateur pourrait le remplacer.' }
    New-OTHNetResult -Id 'BOOT-INFO' -Title ('Programme : ' + $p.Exe) -Current ('SHA-256 ' + $h + ' ; signature : ' + $sig) -Detail ($warn -join ' ')
}

function Get-OTHBootAddItem($p) {
    $value = '"' + $p.Exe + '"' + $(if ($p.ExeArgs) { ' ' + $p.ExeArgs } else { '' })
    New-OTHItem -Domain $script:NetDomain -Id ('BOOT-' + (($p.ExeName -replace '[^A-Za-z0-9]', '').ToUpper())) -Title ('Démarrage automatique : ajouter « ' + $p.ExeName + ' »') -Type 'registry' `
        -Target @{ Path = $script:BootRunKey; Name = $p.ExeName; Kind = 'String'; Value = $value } -Severity 'medium' -Impact 'medium'
}

function Get-OTHBootDelItem($p) {
    New-OTHItem -Domain $script:NetDomain -Id ('BOOT-' + (($p.ExeName -replace '[^A-Za-z0-9]', '').ToUpper())) -Title ('Démarrage automatique : retirer « ' + $p.ExeName + ' »') -Type 'registry' `
        -Target @{ Path = $script:BootRunKey; Name = $p.ExeName; Kind = 'String'; Value = ''; Ensure = 'absent' } -Severity 'low' -Impact 'low'
}

# Validations des règles de pare-feu (liste blanche)
function Test-OTHFwPorts([string]$V) {
    $parts = @($V.Split(','))
    if ($parts.Count -gt 20) { return $false }
    foreach ($p in $parts) {
        $m = [regex]::Match($p.Trim(), '^(\d{1,5})(?:-(\d{1,5}))?$')
        if (-not $m.Success) { return $false }
        $a = [int]$m.Groups[1].Value; $b = $(if ($m.Groups[2].Success) { [int]$m.Groups[2].Value } else { $a })
        if ($a -lt 1 -or $a -gt 65535 -or $b -lt $a -or $b -gt 65535) { return $false }
    }
    $true
}

function Test-OTHFwAddresses([string]$V) {
    $parts = @($V.Split(','))
    if ($parts.Count -gt 20) { return $false }
    foreach ($p0 in $parts) {
        $p = $p0.Trim()
        if ($p -in 'LocalSubnet', 'DNS', 'DHCP', 'WINS', 'DefaultGateway') { continue }
        if (Test-OTHIpV4 $p) { continue }
        $m = [regex]::Match($p, '^(\d{1,3}(?:\.\d{1,3}){3})/(\d{1,2})$')
        if ($m.Success -and (Test-OTHIpV4 $m.Groups[1].Value) -and [int]$m.Groups[2].Value -ge 1 -and [int]$m.Groups[2].Value -le 32) { continue }
        $r = [regex]::Match($p, '^(\d{1,3}(?:\.\d{1,3}){3})-(\d{1,3}(?:\.\d{1,3}){3})$')
        if ($r.Success -and (Test-OTHIpV4 $r.Groups[1].Value) -and (Test-OTHIpV4 $r.Groups[2].Value) -and (ConvertTo-OTHIpValue $r.Groups[1].Value) -le (ConvertTo-OTHIpValue $r.Groups[2].Value)) { continue }
        return $false
    }
    $true
}

# Valide et normalise les paramètres UTILISÉS par l'outil (les autres champs de la grille sont ignorés).
function Test-OTHNetParams {
    param([string]$Key, [hashtable]$P)
    $tool = Get-OTHNetTool $Key
    if (-not $tool) { throw "Outil réseau inconnu : $Key" }
    $o = @{}
    foreach ($n in @($tool.Req)) {
        if ($Key -eq 'link' -and $n -eq 'Target' -and ([string]$P['Links']).Trim() -eq 'list') { continue }
        if ([string]::IsNullOrWhiteSpace([string]$P[$n])) { throw "Paramètre requis : $($script:NetParamLabel[$n])" }
    }
    foreach ($n in (@($tool.Req) + @($tool.Opt))) {
        $v = ([string]$P[$n]).Trim()
        if ($n -eq 'Count' -and $v -eq '') { $o.Count = 4; continue }
        if ($v -eq '') { continue }
        switch ($n) {
            'Target'    { if (-not (Test-OTHNetTarget $v)) { throw "Cible invalide : $v" }; $o.Target = $v }
            'Port'      { $i = 0; if (-not [int]::TryParse($v, [ref]$i) -or $i -lt 1 -or $i -gt 65535) { throw "Port invalide (1-65535) : $v" }; $o.Port = $i }
            'DnsServer' { if (-not (Test-OTHIp $v)) { throw "Serveur DNS invalide : $v" }; $o.DnsServer = $v }
            'Iface'     { if (-not (Test-OTHNetAlias $v)) { throw "Nom d'interface invalide : $v" }; $o.Iface = $v }
            'Count'     { $i = 0; if (-not [int]::TryParse($v, [ref]$i) -or $i -lt 1 -or $i -gt 10) { throw "Nombre de requêtes invalide (1-10) : $v" }; $o.Count = $i }
            'Ip'        { if (-not (Test-OTHIpV4 $v)) { throw "Adresse IPv4 invalide : $v" }; $o.Ip = $v }
            'Prefix'    { $i = 0; if (-not [int]::TryParse($v, [ref]$i) -or $i -lt 8 -or $i -gt 30) { throw "Préfixe invalide (8-30) : $v" }; $o.Prefix = $i }
            'Gateway'   { if (-not (Test-OTHIpV4 $v)) { throw "Passerelle IPv4 invalide : $v" }; $o.Gateway = $v }
            'Exe'       { $o.Exe = Test-OTHBootExe $v }
            'FwProfile' { $m = @('Domain', 'Private', 'Public', 'All') | Where-Object { $_ -ieq $v }; if (-not $m) { throw "Profil invalide (Domain, Private, Public ou All) : $v" }; $o.FwProfile = [string]$m }
            'FwState'   { if ($v -notin 'on', 'off') { throw "ETAT_PAREFEU : on ou off : $v" }; $o.FwState = ($v -eq 'on') }
            'FwIn'      { if ($v -notin 'allow', 'block') { throw "ENTRANT_DEFAUT : allow ou block : $v" }; $o.FwIn = (Get-Culture).TextInfo.ToTitleCase($v) }
            'FwOut'     { if ($v -notin 'allow', 'block') { throw "SORTANT_DEFAUT : allow ou block : $v" }; $o.FwOut = (Get-Culture).TextInfo.ToTitleCase($v) }
            'RuleName'  { if ($v -notmatch '^[\p{L}\p{N} ._()#\-]{1,60}$') { throw "Nom de règle invalide (lettres, chiffres, espace . _ ( ) # -, 60 caractères) : $v" }; $o.RuleName = $v }
            'RuleDir'   { if ($v -notin 'in', 'out') { throw "SENS_REGLE : in ou out : $v" }; $o.RuleDir = $v }
            'RuleAction' { if ($v -notin 'allow', 'block') { throw "ACTION_REGLE : allow ou block : $v" }; $o.RuleAction = $v }
            'RuleProto' { if ($v -notin 'tcp', 'udp', 'any') { throw "PROTOCOLE_REGLE : tcp, udp ou any : $v" }; $o.RuleProto = $v }
            'RulePorts' { if (-not (Test-OTHFwPorts $v)) { throw "Ports invalides (ex. 502 ; 502,44818 ; 1000-2000 ; 1 à 65535, 20 éléments au plus) : $v" }; $o.RulePorts = $v }
            'RuleAddr'  { if (-not (Test-OTHFwAddresses $v)) { throw "Adresses distantes invalides (IPv4, IPv4/préfixe, plage IPv4-IPv4, LocalSubnet, DNS, DHCP, WINS, DefaultGateway ; « Any » refusé) : $v" }; $o.RuleAddr = $v }
            'RuleEnable' { if ($v -notin 'on', 'off') { throw "ACTIVER_REGLE : on ou off : $v" }; $o.RuleEnable = ($v -eq 'on') }
            'ExeName'   { if ($v -notmatch '^[\p{L}\p{N} ._()#\-]{1,60}$') { throw "Nom d'entrée invalide (lettres, chiffres, espace . _ ( ) # -, 60 caractères) : $v" }; $o.ExeName = $v }
            'ExeArgs'   { if ($v.Length -gt 200 -or $v -match '["\x00-\x1f]') { throw 'Arguments invalides : 200 caractères au plus, ni guillemet ni caractère de contrôle.' }; $o.ExeArgs = $v }
            'Links'     {
                if ($v -notmatch '^[a-z0-9][a-z0-9\-]{0,40}$') {
                    if ($v.Length -gt 260 -or $v -notmatch '\.json$' -or $v -match '[<>|"*?]') { throw "Profil ou fichier de liaisons invalide : $v" }
                }
                $o.Links = $v
            }
        }
    }
    if ($Key -eq 'fwset' -and $null -eq $o.FwState -and -not $o.FwIn -and -not $o.FwOut) { throw 'Indiquez au moins une valeur à fixer : ETAT_PAREFEU, ENTRANT_DEFAUT ou SORTANT_DEFAUT.' }
    if ($Key -eq 'fwadd') {
        if (-not $o.FwProfile) { $o.FwProfile = 'All' }
        if ($o.RuleProto -eq 'any' -and $o.RulePorts) { throw 'Des ports ne se combinent qu''avec le protocole tcp ou udp.' }
        if ($o.RuleAction -eq 'allow' -and $o.RuleDir -eq 'in') {
            if (-not $o.RulePorts) { throw 'Autoriser en entrée exige des PORTS_REGLE précis (jamais « tous les ports »).' }
            if (-not $o.RuleAddr) { throw 'Autoriser en entrée exige des ADRESSES_DISTANTES précises (ex. 10.0.0.0/24 ou LocalSubnet) : jamais « tout le monde ».' }
        }
    }
    if ($Key -eq 'bootadd' -and -not $o.ExeName) {
        $base = [IO.Path]::GetFileNameWithoutExtension($o.Exe) -replace '[^\p{L}\p{N}._\-]', ''
        $o.ExeName = ('WerbOTH_' + $base); if ($o.ExeName.Length -gt 60) { $o.ExeName = $o.ExeName.Substring(0, 60) }
    }
    if (($tool.Opt -contains 'Port') -and -not $o.Port -and $script:NetDefaultPort.ContainsKey($Key)) { $o.Port = [int]$script:NetDefaultPort[$Key] }
    if ($Key -eq 'ipset') {
        $first = [int]($o.Ip.Split('.')[0]); $ipv = ConvertTo-OTHIpValue $o.Ip
        if ($first -lt 1 -or $first -gt 223 -or $first -eq 127) { throw "Adresse IPv4 non utilisable sur une carte : $($o.Ip)" }
        $maskv = ConvertTo-OTHIpValue (ConvertTo-OTHMask $o.Prefix)
        $net = $ipv -band $maskv; $bcast = $net -bor ((-bnot $maskv) -band [int64]4294967295)
        if ($ipv -eq $net -or $ipv -eq $bcast) { throw "L'adresse $($o.Ip)/$($o.Prefix) est l'adresse réseau ou de diffusion." }
        if ($o.Gateway) {
            $gv = ConvertTo-OTHIpValue $o.Gateway
            if (($gv -band $maskv) -ne $net) { throw "La passerelle $($o.Gateway) n'est pas dans le sous-réseau $($o.Ip)/$($o.Prefix)." }
            if ($gv -eq $ipv) { throw 'La passerelle ne peut pas être identique à l''adresse IP.' }
        }
    }
    $o
}

# ------------------------------------------------------------
#  Utilitaires système
# ------------------------------------------------------------
function Test-OTHCmd([string]$Name) { [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

# Exécutable système par CHEMIN ABSOLU (pas de détournement via PATH / dossier courant), arguments séparés (pas de shell).
function Invoke-OTHNative {
    param([string]$Exe, [string[]]$Arguments)
    $ErrorActionPreference = 'Continue'      # les lignes stderr ne doivent pas lever d'exception
    $p = Join-Path ([Environment]::GetFolderPath('System')) $Exe
    if (-not (Test-Path -LiteralPath $p)) { throw "$Exe introuvable" }
    @(& $p @Arguments 2>&1 | ForEach-Object { ([string]$_).TrimEnd() } | Where-Object { $_ -ne '' })
}

# Messages d'échec de connexion (classés par le test de liaison)
$script:NetMsgFiltered = 'Délai de connexion dépassé'
$script:NetMsgRefused  = 'Connexion refusée'

# Outcome (facultatif) : open | notrecognized | closed | filtered  -> exploité par le test de liaison
function New-OTHNetResult {
    param($Id, $Title, $Current = '', $Detail = '', $Status = 'Info', $Outcome = '')
    $r = New-OTHResult -Domain $script:NetDomain -Id $Id -Title $Title -Status $Status -Current $Current -Detail $Detail
    if ($Outcome) { $r | Add-Member -NotePropertyName Outcome -NotePropertyValue $Outcome }
    $r
}

function New-OTHNetSkipped($Id, $Title, $Why) { New-OTHNetResult -Id $Id -Title $Title -Status 'Skipped' -Detail $Why }

function Get-OTHNetAdapterNames {
    $h = @{}
    try { foreach ($a in @(Get-CimInstance -ClassName Win32_NetworkAdapter -ErrorAction Stop)) { $h[[int]$a.Index] = [string]$a.NetConnectionID } } catch { }
    $h
}

function Resolve-OTHAdapterIndex([string]$Alias) {
    if (-not (Test-OTHNetAlias $Alias)) { throw "Nom d'interface invalide : $Alias" }
    $a = @(Get-CimInstance -ClassName Win32_NetworkAdapter -Filter "NetConnectionID='$Alias'" -ErrorAction Stop)
    if ($a.Count -ne 1) { throw "Interface introuvable ou ambiguë : $Alias" }
    [int]$a[0].Index
}

# Configuration IPv4 d'une carte (WMI) : adresses/masques (parallèles), passerelles, DHCP
function Get-OTHIPv4Config($Cfg) {
    $addr = @(); $mask = @()
    $ips = @($Cfg.IPAddress); $sub = @($Cfg.IPSubnet)
    for ($i = 0; $i -lt $ips.Count; $i++) {
        if ([string]$ips[$i] -match '^[0-9]{1,3}(\.[0-9]{1,3}){3}$') { $addr += [string]$ips[$i]; $mask += [string]$sub[$i] }
    }
    $gw = @(@($Cfg.DefaultIPGateway) | Where-Object { $_ -match '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' })
    @{ Dhcp = [bool]$Cfg.DHCPEnabled; Addr = $addr; Mask = $mask; Gw = $gw }
}

# Application bas niveau (WMI) - appelée par le moteur (Engine.ps1) et par le rollback (Core.ps1)
function Set-OTHIPv4Raw {
    param([int]$Index, [string[]]$Addresses, [string[]]$Masks, [string[]]$Gateways)
    $cfg = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$Index" -ErrorAction Stop
    $r = Invoke-CimMethod -InputObject $cfg -MethodName EnableStatic -Arguments @{ IPAddress = [string[]]$Addresses; SubnetMask = [string[]]$Masks }
    if ($r.ReturnValue -ne 0 -and $r.ReturnValue -ne 1) { throw "EnableStatic a échoué (code $($r.ReturnValue))" }
    if ($Gateways -and $Gateways.Count) {
        $metrics = [uint16[]]@($Gateways | ForEach-Object { [uint16]1 })
        $r = Invoke-CimMethod -InputObject $cfg -MethodName SetGateways -Arguments @{ DefaultIPGateway = [string[]]$Gateways; GatewayCostMetric = $metrics }
        if ($r.ReturnValue -ne 0 -and $r.ReturnValue -ne 1) { throw "SetGateways a échoué (code $($r.ReturnValue))" }
    }
}

function Set-OTHDhcpRaw([int]$Index) {
    $cfg = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "Index=$Index" -ErrorAction Stop
    $r = Invoke-CimMethod -InputObject $cfg -MethodName EnableDHCP
    if ($r.ReturnValue -ne 0 -and $r.ReturnValue -ne 1) { throw "EnableDHCP a échoué (code $($r.ReturnValue))" }
}

# ------------------------------------------------------------
#  Diagnostic local (aucun trafic émis, aucune écriture)
# ------------------------------------------------------------
function Get-OTHNetIpConfig([string]$Iface) {
    $names = Get-OTHNetAdapterNames
    $found = 0
    foreach ($c in @(Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=TRUE' -ErrorAction Stop)) {
        $n = $names[[int]$c.Index]; if (-not $n) { $n = [string]$c.Description }
        if ($Iface -and $n -ne $Iface) { continue }
        $found++
        $ipv4 = Get-OTHIPv4Config $c
        $cur = 'IP {0} ; masque {1} ; passerelle {2} ; DHCP {3} ; DNS {4} ; MAC {5}' -f `
            (@($c.IPAddress) -join ', '), ($ipv4.Mask -join ', '), $(if ($ipv4.Gw.Count) { $ipv4.Gw -join ', ' } else { '-' }), `
            $(if ($c.DHCPEnabled) { 'oui' } else { 'non' }), $(if (@($c.DNSServerSearchOrder).Count) { @($c.DNSServerSearchOrder) -join ', ' } else { '-' }), [string]$c.MACAddress
        New-OTHNetResult -Id 'NET-IPCFG' -Title $n -Current $cur -Detail ([string]$c.Description)
    }
    if (-not $found) { New-OTHNetResult -Id 'NET-IPCFG' -Title 'Aucune carte active' -Detail $(if ($Iface) { "Interface : $Iface" } else { '' }) }
}

function Get-OTHNetIfStats([string]$Iface) {
    foreach ($n in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        if ($n.NetworkInterfaceType -in 'Loopback', 'Tunnel') { continue }
        if ($Iface -and $n.Name -ne $Iface) { continue }
        try {
            $s = $n.GetIPv4Statistics()
            $cur = '{0} ; {1} Mb/s ; reçus {2} o / {3} paquets ; émis {4} o / {5} paquets ; erreurs {6}/{7} ; rejets {8}/{9}' -f `
                $n.OperationalStatus, [math]::Round($n.Speed / 1e6), $s.BytesReceived, $s.UnicastPacketsReceived, $s.BytesSent, $s.UnicastPacketsSent, `
                $s.IncomingPacketsWithErrors, $s.OutgoingPacketsWithErrors, $s.IncomingPacketsDiscarded, $s.OutgoingPacketsDiscarded
        } catch { $cur = [string]$n.OperationalStatus + ' ; statistiques indisponibles' }
        New-OTHNetResult -Id 'NET-IFSTAT' -Title $n.Name -Current $cur -Detail $n.Description
    }
}

function Format-OTHEndPoint($Ep) {
    if ($Ep.AddressFamily -eq 'InterNetworkV6') { '[{0}]:{1}' -f $Ep.Address, $Ep.Port } else { '{0}:{1}' -f $Ep.Address, $Ep.Port }
}

# Table TCP : Get-NetTCPConnection si présent, sinon .NET (état indépendant de la langue) + PID via netstat -ano
function Get-OTHTcpTable {
    param([switch]$NoCmdlet)
    $procs = @{}
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) { $procs[[int]$p.Id] = [string]$p.ProcessName }
    if (-not $NoCmdlet -and (Test-OTHCmd 'Get-NetTCPConnection')) {
        foreach ($c in @(Get-NetTCPConnection -ErrorAction Stop)) {
            $id = [int]$c.OwningProcess
            [pscustomobject]@{ State = [string]$c.State; LocalAddress = [string]$c.LocalAddress; LocalPort = [int]$c.LocalPort
                               RemoteAddress = [string]$c.RemoteAddress; RemotePort = [int]$c.RemotePort; Pid = $id; Process = $procs[$id] }
        }
        return
    }
    $map = @{}
    foreach ($fam in 'tcp', 'tcpv6') {
        try {
            foreach ($l in (Invoke-OTHNative 'netstat.exe' @('-ano', '-p', $fam))) {
                if ($l -match '^\s*TCP\s+(\S+)\s+(\S+)\s+\S+\s+([0-9]+)\s*$') { $map[$Matches[1] + '|' + $Matches[2]] = [int]$Matches[3] }
            }
        } catch { }
    }
    foreach ($ep in [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()) {
        $anyRemote = if ($ep.AddressFamily -eq 'InterNetworkV6') { '[::]:0' } else { '0.0.0.0:0' }
        $key = (Format-OTHEndPoint $ep) + '|' + $anyRemote
        $id = 0; if ($map.ContainsKey($key)) { $id = $map[$key] }
        [pscustomobject]@{ State = 'Listen'; LocalAddress = [string]$ep.Address; LocalPort = [int]$ep.Port
                           RemoteAddress = ($anyRemote -replace ':0$', ''); RemotePort = 0; Pid = $id; Process = $procs[$id] }
    }
    foreach ($c in [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpConnections()) {
        $key = (Format-OTHEndPoint $c.LocalEndPoint) + '|' + (Format-OTHEndPoint $c.RemoteEndPoint)
        $id = 0; if ($map.ContainsKey($key)) { $id = $map[$key] }
        [pscustomobject]@{ State = [string]$c.State; LocalAddress = [string]$c.LocalEndPoint.Address; LocalPort = [int]$c.LocalEndPoint.Port
                           RemoteAddress = [string]$c.RemoteEndPoint.Address; RemotePort = [int]$c.RemoteEndPoint.Port; Pid = $id; Process = $procs[$id] }
    }
}

function Format-OTHProc($Row) {
    if ($Row.Process) { 'processus : {0} (PID {1})' -f $Row.Process, $Row.Pid }
    elseif ($Row.Pid) { 'processus : PID {0}' -f $Row.Pid }
    else { 'processus : inconnu (droits administrateur requis ?)' }
}

function Get-OTHNetConnections {
    foreach ($r in @(Get-OTHTcpTable | Where-Object { $_.State -eq 'Established' } | Sort-Object RemoteAddress, RemotePort)) {
        New-OTHNetResult -Id 'NET-CONN' -Title ('{0}:{1} -> {2}:{3}' -f $r.LocalAddress, $r.LocalPort, $r.RemoteAddress, $r.RemotePort) -Current (Format-OTHProc $r)
    }
}

function Get-OTHNetListeners {
    foreach ($r in @(Get-OTHTcpTable | Where-Object { $_.State -eq 'Listen' } | Sort-Object LocalPort, LocalAddress)) {
        New-OTHNetResult -Id 'NET-LISTEN' -Title ('TCP {0}:{1}' -f $r.LocalAddress, $r.LocalPort) -Current (Format-OTHProc $r)
    }
}

function Get-OTHNetArp {
    if (Test-OTHCmd 'Get-NetNeighbor') {
        foreach ($n in @(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction Stop | Where-Object { [string]$_.State -ne 'Unreachable' } | Sort-Object IPAddress)) {
            New-OTHNetResult -Id 'NET-ARP' -Title ([string]$n.IPAddress) -Current ('MAC {0} ; état {1} ; interface {2}' -f $n.LinkLayerAddress, $n.State, $n.InterfaceAlias)
        }
        return
    }
    foreach ($l in (Invoke-OTHNative 'arp.exe' @('-a'))) {
        if ($l -match '^\s*([0-9]{1,3}(\.[0-9]{1,3}){3})\s+([0-9a-fA-F]{2}(-[0-9a-fA-F]{2}){5})\s+(\S+)') {
            New-OTHNetResult -Id 'NET-ARP' -Title $Matches[1] -Current ('MAC {0} ; type {1}' -f $Matches[3], $Matches[5])
        }
    }
}

function Get-OTHNetRoutes {
    $names = Get-OTHNetAdapterNames
    foreach ($r in @(Get-CimInstance -ClassName Win32_IP4RouteTable -ErrorAction Stop | Sort-Object Metric1)) {
        $if = $names[[int]$r.InterfaceIndex]; if (-not $if) { $if = 'idx ' + $r.InterfaceIndex }
        New-OTHNetResult -Id 'NET-ROUTE' -Title ('{0}/{1}' -f $r.Destination, (ConvertTo-OTHPrefix $r.Mask)) -Current ('via {0} ; métrique {1} ; interface {2}' -f $r.NextHop, $r.Metric1, $if)
    }
}

function Get-OTHNetDnsCache {
    if (-not (Test-OTHCmd 'Get-DnsClientCache')) { return (New-OTHNetSkipped 'NET-DNSCACHE' 'Cache DNS client' 'Cmdlet Get-DnsClientCache absent (Windows 8 / Server 2012 requis)') }
    foreach ($e in @(Get-DnsClientCache -ErrorAction Stop | Sort-Object Entry)) {
        New-OTHNetResult -Id 'NET-DNSCACHE' -Title ([string]$e.Entry) -Current ('{0} ; TTL {1}' -f $e.Data, $e.TimeToLive)
    }
}

function Get-OTHNetProxy {
    $l = @(Invoke-OTHNative 'netsh.exe' @('winhttp', 'show', 'proxy'))
    New-OTHNetResult -Id 'NET-PROXY' -Title 'Proxy WinHTTP' -Current ($l -join ' / ')
}

function Get-OTHNetProfile {
    if (-not (Test-OTHCmd 'Get-NetConnectionProfile')) { return (New-OTHNetSkipped 'NET-PROFILE' 'Profil réseau' 'Cmdlet Get-NetConnectionProfile absent (Windows 8 / Server 2012 requis)') }
    foreach ($p in @(Get-NetConnectionProfile -ErrorAction Stop)) {
        New-OTHNetResult -Id 'NET-PROFILE' -Title ([string]$p.Name) -Current ('{0} ; interface {1} ; IPv4 {2}' -f $p.NetworkCategory, $p.InterfaceAlias, $p.IPv4Connectivity)
    }
}

function Get-OTHNetTimeStatus {
    $lines = @(Invoke-OTHNative 'w32tm.exe' @('/query', '/status'))
    $n = 0
    foreach ($l in $lines) {
        $i = $l.IndexOf(':')
        if ($i -gt 0) { New-OTHNetResult -Id 'NET-TIME' -Title $l.Substring(0, $i).Trim() -Current $l.Substring($i + 1).Trim(); $n++ }
    }
    if (-not $n) { New-OTHNetResult -Id 'NET-TIME' -Title 'W32Time' -Current ($lines -join ' / ') -Detail 'Service arrêté ou aucune information.' }
}

# ------------------------------------------------------------
#  Exposition (lecture seule)
# ------------------------------------------------------------
function Get-OTHNetFwProfiles {
    if (Test-OTHCmd 'Get-NetFirewallProfile') {
        foreach ($p in @(Get-NetFirewallProfile -ErrorAction Stop)) {
            $d = ''; if ([string]$p.Enabled -ne 'True') { $d = 'Pare-feu non activé sur ce profil' }
            New-OTHNetResult -Id 'NET-FWPROF' -Title ([string]$p.Name) -Current ('activé {0} ; entrant {1} ; sortant {2}' -f $p.Enabled, $p.DefaultInboundAction, $p.DefaultOutboundAction) -Detail $d
        }
        return
    }
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy'
    foreach ($m in @(@('Domaine', 'DomainProfile'), @('Privé', 'StandardProfile'), @('Public', 'PublicProfile'))) {
        $s = Get-OTHRegState -Path "$base\$($m[1])" -Name 'EnableFirewall'
        $cur = if (-not $s.Exists) { 'EnableFirewall absent' } elseif ([int]$s.Value -eq 1) { 'activé' } else { 'DÉSACTIVÉ' }
        New-OTHNetResult -Id 'NET-FWPROF' -Title $m[0] -Current $cur -Detail 'Lecture du registre (cmdlets pare-feu absents)'
    }
}

function Get-OTHNetFwRules {
    if (-not (Test-OTHCmd 'Get-NetFirewallRule')) { return (New-OTHNetSkipped 'NET-FWRULES' 'Règles entrantes' 'Cmdlet Get-NetFirewallRule absent (Windows 8 / Server 2012 requis)') }
    foreach ($r in @(Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True -ErrorAction Stop | Sort-Object DisplayName)) {
        New-OTHNetResult -Id 'NET-FWRULES' -Title ([string]$r.DisplayName) -Current ('profil {0}' -f $r.Profile)
    }
}

function Get-OTHNetShares {
    foreach ($s in @(Get-CimInstance -ClassName Win32_Share -ErrorAction Stop | Sort-Object Name)) {
        $special = ([uint64]$s.Type -ge 2147483648)
        New-OTHNetResult -Id 'NET-SHARES' -Title ([string]$s.Name) -Current ('{0} ; {1}' -f $s.Path, $s.Description) -Detail $(if ($special) { 'Partage administratif / spécial' } else { 'Partage utilisateur' })
    }
}

function Get-OTHNetSmbConfig {
    if (Test-OTHCmd 'Get-SmbServerConfiguration') {
        $c = Get-SmbServerConfiguration -ErrorAction Stop
        foreach ($n in 'EnableSMB1Protocol', 'EnableSMB2Protocol', 'RequireSecuritySignature', 'EnableSecuritySignature', 'EncryptData') {
            if (-not $c.PSObject.Properties[$n]) { continue }
            $d = ''; if ($n -eq 'EnableSMB1Protocol' -and $c.$n) { $d = 'SMBv1 activé : protocole obsolète, à désactiver' }
            New-OTHNetResult -Id 'NET-SMBCFG' -Title $n -Current ([string]$c.$n) -Detail $d
        }
        return
    }
    $k = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'
    foreach ($n in 'SMB1', 'SMB2', 'RequireSecuritySignature', 'EnableSecuritySignature') {
        $s = Get-OTHRegState -Path $k -Name $n
        New-OTHNetResult -Id 'NET-SMBCFG' -Title $n -Current $(if ($s.Exists) { [string]$s.Value } else { '<absent : valeur par défaut Windows>' }) -Detail 'Lecture du registre (cmdlets SMB absents)'
    }
}

# ------------------------------------------------------------
#  Tests actifs : émettent du trafic, uniquement sur demande explicite, cible validée, jamais de cible par défaut
# ------------------------------------------------------------
function Invoke-OTHNetPing([string]$Target, [int]$Count) {
    $ping = New-Object System.Net.NetworkInformation.Ping
    $times = @(); $lost = 0; $addr = ''; $why = ''
    try {
        for ($i = 0; $i -lt $Count; $i++) {
            try {
                $r = $ping.Send($Target, 2000)
                if ($r.Status -eq 'Success') { $times += [int64]$r.RoundtripTime; $addr = [string]$r.Address } else { $lost++; $why = [string]$r.Status }
            } catch { $lost++; $why = $(if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }) }
        }
    } finally { $ping.Dispose() }
    if ($times.Count) {
        $m = $times | Measure-Object -Minimum -Maximum -Average
        New-OTHNetResult -Id 'NET-PING' -Title "Ping $Target" -Current ('{0} ; reçus {1}/{2} ; min/moy/max {3}/{4}/{5} ms' -f $addr, $times.Count, $Count, $m.Minimum, [math]::Round($m.Average, 1), $m.Maximum) -Detail $(if ($lost) { "$lost perdu(s) : $why" } else { '' }) -Outcome 'open'
    } else {
        New-OTHNetResult -Id 'NET-PING' -Title "Ping $Target" -Current ('aucune réponse (0/{0})' -f $Count) -Detail $why -Status 'Error' -Outcome 'filtered'
    }
}

function Invoke-OTHNetPort([string]$Target, [int]$Port) {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $iar = $tcp.BeginConnect($Target, $Port, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(3000, $false)) {
            try { $tcp.EndConnect($iar); $cur = 'OUVERT'; $oc = 'open' } catch { $cur = 'FERMÉ (connexion refusée)'; $oc = 'closed' }
        } else { $cur = 'FILTRÉ (délai de 3 s dépassé)'; $oc = 'filtered' }
        New-OTHNetResult -Id 'NET-PORT' -Title ('TCP {0}:{1}' -f $Target, $Port) -Current $cur -Detail ('{0} ms' -f $sw.ElapsedMilliseconds) -Outcome $oc
    } catch {
        New-OTHNetResult -Id 'NET-PORT' -Title ('TCP {0}:{1}' -f $Target, $Port) -Current 'ERREUR' -Detail $_.Exception.Message -Status 'Error'
    } finally { $tcp.Close() }
}

function Invoke-OTHNetTrace([string]$Target) {
    $lines = @(Invoke-OTHNative 'tracert.exe' @('-d', '-h', '30', '-w', '1000', $Target))
    $n = 0
    foreach ($l in $lines) {
        if ($l -match '^\s*([0-9]+)\s+(.+)$') { New-OTHNetResult -Id 'NET-TRACE' -Title ('Saut ' + $Matches[1]) -Current (($Matches[2] -replace '\s{2,}', '  ').Trim()); $n++ }
    }
    if (-not $n) { New-OTHNetResult -Id 'NET-TRACE' -Title "Traceroute $Target" -Current ($lines -join ' / ') -Status 'Error' }
}

function Invoke-OTHNetResolve([string]$Target, [string]$Server) {
    if (Test-OTHCmd 'Resolve-DnsName') {
        $a = @{ Name = $Target; DnsOnly = $true; ErrorAction = 'Stop' }
        if ($Server) { $a.Server = $Server }
        try { $recs = @(Resolve-DnsName @a) }
        catch { return (New-OTHNetResult -Id 'NET-RESOLVE' -Title "Résolution $Target" -Current 'échec' -Detail $_.Exception.Message -Status 'Error') }
        $ans = @($recs | Where-Object { [string]$_.Section -eq 'Answer' }); if (-not $ans.Count) { $ans = $recs }
        foreach ($r in $ans) {
            $val = ''
            foreach ($pn in 'IPAddress', 'NameHost', 'NameTarget', 'NameExchange', 'PrimaryServer') { if ($r.PSObject.Properties[$pn] -and $r.$pn) { $val = [string]$r.$pn; break } }
            if (-not $val -and $r.PSObject.Properties['Strings']) { $val = (@($r.Strings) -join ' ') }
            New-OTHNetResult -Id 'NET-RESOLVE' -Title ('{0}  {1}' -f $r.Name, $r.Type) -Current ('{0} ; TTL {1}' -f $val, $r.TTL)
        }
        return
    }
    $args2 = @($Target); if ($Server) { $args2 += $Server }
    foreach ($l in (Invoke-OTHNative 'nslookup.exe' $args2)) { New-OTHNetResult -Id 'NET-RESOLVE' -Title "nslookup $Target" -Current $l.Trim() }
}

# ------------------------------------------------------------
#  Tests de protocoles (industriels et IT) : requêtes strictement NON modifiantes, sur demande explicite.
#  Aucune fonction d'écriture n'est implémentée (ni Modbus write, ni S7 write, ni CIP set...).
#  Les constructeurs/analyseurs de trames sont purs (testables sans réseau).
# ------------------------------------------------------------
function Format-OTHSafeText([string]$s, [int]$Max = 200) {
    $t = ($s -replace '[^\x20-\x7E]', '.')
    if ($t.Length -gt $Max) { $t = $t.Substring(0, $Max) + '...' }
    $t
}

function Get-OTHAscii([byte[]]$b, [int]$off, [int]$len) {
    if ($off -lt 0 -or $len -lt 0 -or ($off + $len) -gt $b.Length) { return '' }
    Format-OTHSafeText ([System.Text.Encoding]::ASCII.GetString($b, $off, $len))
}

# Échange TCP unique : connexion (délai), envoi optionnel, une lecture (délai). Retourne les octets reçus (peut être vide).
function Invoke-OTHTcpExchange {
    param([string]$Target, [int]$Port, [byte[]]$Send, [int]$TimeoutMs = 3000, [int]$Max = 1024)
    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $tcp.BeginConnect($Target, $Port, $null, $null)
        if (-not $iar.AsyncWaitHandle.WaitOne($TimeoutMs, $false)) { throw "$script:NetMsgFiltered sur le port $Port (filtré ?)" }
        try { $tcp.EndConnect($iar) } catch { throw "$script:NetMsgRefused sur le port $Port (service absent)" }
        $s = $tcp.GetStream(); $s.ReadTimeout = $TimeoutMs; $s.WriteTimeout = $TimeoutMs
        if ($Send -and $Send.Length) { $s.Write($Send, 0, $Send.Length); $s.Flush() }
        $buf = New-Object byte[] $Max
        $n = 0; try { $n = $s.Read($buf, 0, $Max) } catch { $n = 0 }
        $out = New-Object byte[] $n
        if ($n -gt 0) { [Array]::Copy($buf, $out, $n) }
        , $out
    } finally { $tcp.Close() }
}

function New-OTHProtoResult($Id, $Title, $Recognized, $Current, $Detail = '') {
    New-OTHNetResult -Id $Id -Title $Title -Current $Current -Detail $Detail -Status 'Info' -Outcome $(if ($Recognized) { 'open' } else { 'notrecognized' })
}

# ---- Modbus/TCP : Read Device Identification (FC 0x2B, MEI 0x0E) ----
function New-OTHModbusRequest { [byte[]]@(0x00, 0x01, 0x00, 0x00, 0x00, 0x05, 0x01, 0x2B, 0x0E, 0x01, 0x00) }

# Repli en lecture seule : fonction 0x03, 1 registre à l'adresse 0, unité 1 (équipements qui ignorent 0x2B)
function New-OTHModbusReadRequest { [byte[]]@(0x00, 0x02, 0x00, 0x00, 0x00, 0x06, 0x01, 0x03, 0x00, 0x00, 0x00, 0x01) }

function Read-OTHModbusReply([byte[]]$r) {
    $o = @{ Valid = $false; Exception = $null; Objects = @{} }
    if ($r.Length -lt 9 -or $r[2] -ne 0 -or $r[3] -ne 0) { return $o }
    if ((($r[4] * 256) + $r[5]) -ne ($r.Length - 6)) { return $o }
    if ($r[7] -eq 0xAB -or $r[7] -eq 0x83) { $o.Valid = $true; $o.Exception = [int]$r[8]; return $o }
    if ($r[7] -eq 0x03) { $o.Valid = $true; return $o }
    if ($r[7] -ne 0x2B) { return $o }
    $o.Valid = $true
    if ($r.Length -ge 14) {
        $pos = 14; $n = [int]$r[13]
        for ($i = 0; $i -lt $n -and ($pos + 2) -le $r.Length; $i++) {
            $id = [int]$r[$pos]; $len = [int]$r[$pos + 1]
            $o.Objects[$id] = Get-OTHAscii $r ($pos + 2) $len
            $pos += 2 + $len
        }
    }
    $o
}

function Invoke-OTHNetModbus([string]$Target, [int]$Port) {
    $t = 'Modbus/TCP {0}:{1}' -f $Target, $Port
    $r = Invoke-OTHTcpExchange $Target $Port (New-OTHModbusRequest)
    $m = Read-OTHModbusReply $r
    if (-not $m.Valid) {
        # Beaucoup d'équipements ignorent la fonction 0x2B : second essai en lecture seule (0x03, 1 registre)
        $r2 = Invoke-OTHTcpExchange $Target $Port (New-OTHModbusReadRequest)
        if ((Read-OTHModbusReply $r2).Valid) { return (New-OTHProtoResult 'NET-MODBUS' $t $true 'MODBUS DÉTECTÉ (lecture du registre 0, identification non supportée)' 'Équipement Modbus valide ; il ignore la fonction 0x2B.') }
    }
    if (-not $r.Length) { return (New-OTHProtoResult 'NET-MODBUS' $t $false 'connecté, aucune réponse : pas du Modbus ?') }
    if (-not $m.Valid) { return (New-OTHProtoResult 'NET-MODBUS' $t $false 'réponse NON reconnue comme Modbus/TCP' ('{0} octets reçus' -f $r.Length)) }
    if ($m.Exception -ne $null) { return (New-OTHProtoResult 'NET-MODBUS' $t $true ('MODBUS DÉTECTÉ (identification non supportée, exception {0:X2})' -f $m.Exception) 'Équipement Modbus valide ; il ne publie pas son identité.') }
    $names = @{ 0 = 'Fabricant'; 1 = 'Produit'; 2 = 'Révision' }
    $txt = (@($m.Objects.Keys | Sort-Object | Where-Object { $names.ContainsKey([int]$_) } | ForEach-Object { '{0} : {1}' -f $names[[int]$_], $m.Objects[$_] }) -join ' ; ')
    New-OTHProtoResult 'NET-MODBUS' $t $true ('MODBUS DÉTECTÉ ; ' + $txt)
}

# ---- Siemens S7 : COTP Connection Request (TPKT) ----
function New-OTHS7Request { [byte[]]@(0x03, 0x00, 0x00, 0x16, 0x11, 0xE0, 0x00, 0x00, 0x00, 0x01, 0x00, 0xC1, 0x02, 0x01, 0x00, 0xC2, 0x02, 0x01, 0x02, 0xC0, 0x01, 0x0A) }

function Invoke-OTHNetS7([string]$Target, [int]$Port) {
    $t = 'ISO-TSAP {0}:{1}' -f $Target, $Port
    $r = Invoke-OTHTcpExchange $Target $Port (New-OTHS7Request)
    if (-not $r.Length) { return (New-OTHProtoResult 'NET-S7' $t $false 'connecté, aucune réponse') }
    if ($r.Length -ge 7 -and $r[0] -eq 3 -and $r[5] -eq 0xD0) { return (New-OTHProtoResult 'NET-S7' $t $true 'COTP Connection Confirm : service ISO-TSAP / S7 ACTIF' 'Aucune donnée automate lue.') }
    New-OTHProtoResult 'NET-S7' $t $false 'réponse NON reconnue (pas de Connection Confirm)' ('{0} octets reçus' -f $r.Length)
}

# ---- EtherNet/IP : List Identity (encapsulation 0x0063) ----
function New-OTHEnipRequest { $b = New-Object byte[] 24; $b[0] = 0x63; , $b }

function Read-OTHEnipIdentity([byte[]]$r) {
    if ($r.Length -lt 64 -or $r[0] -ne 0x63 -or $r[1] -ne 0x00) { return $null }
    $nl = [int]$r[62]
    if (63 + $nl -gt $r.Length) { return $null }
    @{ Vendor = [int]($r[48] + 256 * $r[49]); DeviceType = [int]($r[50] + 256 * $r[51]); ProductCode = [int]($r[52] + 256 * $r[53])
       Revision = ('{0}.{1}' -f $r[54], $r[55]); Serial = ('{0:X8}' -f [BitConverter]::ToUInt32($r, 58)); Name = (Get-OTHAscii $r 63 $nl) }
}

function Invoke-OTHNetEnip([string]$Target, [int]$Port) {
    $t = 'EtherNet/IP {0}:{1}' -f $Target, $Port
    $r = Invoke-OTHTcpExchange $Target $Port (New-OTHEnipRequest) 3000 2048
    if (-not $r.Length) { return (New-OTHProtoResult 'NET-ENIP' $t $false 'connecté, aucune réponse') }
    $i = Read-OTHEnipIdentity $r
    if (-not $i) { return (New-OTHProtoResult 'NET-ENIP' $t $false 'réponse NON reconnue comme EtherNet/IP' ('{0} octets reçus' -f $r.Length)) }
    New-OTHProtoResult 'NET-ENIP' $t $true ('ETHERNET/IP DÉTECTÉ ; {0} ; fabricant n°{1} ; type {2} ; code produit {3} ; rév. {4} ; série {5}' -f $i.Name, $i.Vendor, $i.DeviceType, $i.ProductCode, $i.Revision, $i.Serial)
}

# ---- OPC UA : Hello (HEL) / Acknowledge (ACK) ----
function New-OTHOpcUaHello([string]$Url) {
    $u = [System.Text.Encoding]::ASCII.GetBytes($Url)
    $body = New-Object System.Collections.ArrayList
    foreach ($v in 0, 65536, 65536, 0, 0) { [void]$body.AddRange([BitConverter]::GetBytes([uint32]$v)) }
    [void]$body.AddRange([BitConverter]::GetBytes([int32]$u.Length)); [void]$body.AddRange($u)
    $msg = New-Object System.Collections.ArrayList
    [void]$msg.AddRange([System.Text.Encoding]::ASCII.GetBytes('HELF'))
    [void]$msg.AddRange([BitConverter]::GetBytes([uint32](8 + $body.Count)))
    [void]$msg.AddRange($body)
    , [byte[]]$msg.ToArray()
}

function Invoke-OTHNetOpcUa([string]$Target, [int]$Port) {
    $t = 'OPC UA {0}:{1}' -f $Target, $Port
    $hostPart = if ($Target -match ':') { "[$Target]" } else { $Target }
    $r = Invoke-OTHTcpExchange $Target $Port (New-OTHOpcUaHello ('opc.tcp://{0}:{1}' -f $hostPart, $Port))
    if (-not $r.Length) { return (New-OTHProtoResult 'NET-OPCUA' $t $false 'connecté, aucune réponse') }
    $kind = Get-OTHAscii $r 0 4
    if ($kind -eq 'ACKF' -and $r.Length -ge 28) {
        return (New-OTHProtoResult 'NET-OPCUA' $t $true ('OPC UA DÉTECTÉ (ACK) ; version {0} ; tampon {1} o' -f [BitConverter]::ToUInt32($r, 8), [BitConverter]::ToUInt32($r, 12)) 'Aucune session ouverte.')
    }
    if ($kind -eq 'ERRF') { return (New-OTHProtoResult 'NET-OPCUA' $t $true 'OPC UA DÉTECTÉ (le serveur a répondu par une erreur)' 'Message ERR : serveur OPC UA vivant mais Hello refusé.') }
    New-OTHProtoResult 'NET-OPCUA' $t $false 'réponse NON reconnue comme OPC UA' ('{0} octets reçus' -f $r.Length)
}

# ---- IEC 60870-5-104 : TESTFR act ----
function New-OTHIec104Test { [byte[]]@(0x68, 0x04, 0x43, 0x00, 0x00, 0x00) }

function Invoke-OTHNetIec104([string]$Target, [int]$Port) {
    $t = 'IEC 104 {0}:{1}' -f $Target, $Port
    $r = Invoke-OTHTcpExchange $Target $Port (New-OTHIec104Test)
    if (-not $r.Length) { return (New-OTHProtoResult 'NET-IEC104' $t $false 'connecté, aucune réponse') }
    if ($r.Length -ge 6 -and $r[0] -eq 0x68 -and $r[2] -eq 0x83) { return (New-OTHProtoResult 'NET-IEC104' $t $true 'TESTFR con reçu : IEC 104 ACTIF' 'Aucun transfert de données démarré (pas de STARTDT).') }
    New-OTHProtoResult 'NET-IEC104' $t $false 'réponse NON reconnue comme IEC 104' ('{0} octets reçus' -f $r.Length)
}

# ---- NTP (SNTP, UDP) ----
function ConvertFrom-OTHNtpStamp([byte[]]$b, [int]$o) {
    $sec = [uint64]0; for ($i = 0; $i -lt 4; $i++) { $sec = $sec * 256 + $b[$o + $i] }
    $frac = [uint64]0; for ($i = 4; $i -lt 8; $i++) { $frac = $frac * 256 + $b[$o + $i] }
    if ($sec -lt 2085978496) { $sec += 4294967296 }       # ère 1 (après 2036)
    $base = New-Object DateTime(1900, 1, 1, 0, 0, 0, [DateTimeKind]::Utc)
    $base.AddMilliseconds([double]$sec * 1000 + [double]$frac * 1000 / 4294967296)
}

function ConvertTo-OTHNtpBytes([datetime]$Utc) {
    $base = New-Object DateTime(1900, 1, 1, 0, 0, 0, [DateTimeKind]::Utc)
    $ms = ($Utc.ToUniversalTime() - $base).TotalMilliseconds
    $sec = [uint64][math]::Floor($ms / 1000) -band 4294967295
    $frac = [uint64](($ms % 1000) / 1000 * 4294967296)
    $o = New-Object byte[] 8
    for ($i = 0; $i -lt 4; $i++) { $o[3 - $i] = [byte](($sec -shr (8 * $i)) -band 255); $o[7 - $i] = [byte](($frac -shr (8 * $i)) -band 255) }
    , $o
}

function Read-OTHNtpReply([byte[]]$r, [datetime]$T1, [datetime]$T4) {
    if ($r.Length -lt 48) { return $null }
    $mode = $r[0] -band 7
    if ($mode -ne 4 -and $mode -ne 5) { return $null }
    $t2 = ConvertFrom-OTHNtpStamp $r 32; $t3 = ConvertFrom-OTHNtpStamp $r 40
    $off = ((($t2 - $T1).TotalMilliseconds) + (($t3 - $T4).TotalMilliseconds)) / 2
    $dly = (($T4 - $T1).TotalMilliseconds) - (($t3 - $t2).TotalMilliseconds)
    $strat = [int]$r[1]
    $ref = if ($strat -le 1) { Get-OTHAscii $r 12 4 } else { '{0}.{1}.{2}.{3}' -f $r[12], $r[13], $r[14], $r[15] }
    @{ Version = [int](($r[0] -shr 3) -band 7); Stratum = $strat; Ref = $ref; OffsetMs = [math]::Round($off, 1); DelayMs = [math]::Round($dly, 1); LeapAlarm = ((($r[0] -shr 6) -band 3) -eq 3) }
}

function Invoke-OTHNetNtp([string]$Target, [int]$Port) {
    $t = 'NTP {0}:{1}' -f $Target, $Port
    $ip = $null; $fam = [System.Net.Sockets.AddressFamily]::InterNetwork
    if ([System.Net.IPAddress]::TryParse($Target, [ref]$ip) -and $ip.AddressFamily -eq 'InterNetworkV6') { $fam = [System.Net.Sockets.AddressFamily]::InterNetworkV6 }
    $udp = New-Object System.Net.Sockets.UdpClient($fam)
    try {
        $udp.Client.ReceiveTimeout = 3000; $udp.Client.SendTimeout = 3000
        $udp.Connect($Target, $Port)
        $req = New-Object byte[] 48; $req[0] = 0x1B          # LI=0, VN=3, mode=3 (client)
        $t1 = [datetime]::UtcNow
        [void]$udp.Send($req, 48)
        $ep = New-Object System.Net.IPEndPoint(($(if ($fam -eq 'InterNetworkV6') { [System.Net.IPAddress]::IPv6Any } else { [System.Net.IPAddress]::Any })), 0)
        $resp = $null; try { $resp = $udp.Receive([ref]$ep) } catch { }
        $t4 = [datetime]::UtcNow
        if (-not $resp) { return (New-OTHNetResult -Id 'NET-NTP' -Title $t -Current 'aucune réponse NTP (délai de 3 s)' -Status 'Error' -Outcome 'filtered' -Detail 'Serveur absent, UDP 123 filtré, ou adresse incorrecte.') }
        $n = Read-OTHNtpReply $resp $t1 $t4
        if (-not $n) { return (New-OTHProtoResult 'NET-NTP' $t $false 'réponse NON reconnue comme NTP') }
        $d = @(); if ($n.Stratum -eq 0) { $d += 'Strate 0 : kiss-of-death, le serveur refuse le service.' }
        if ($n.LeapAlarm) { $d += 'Alarme : serveur non synchronisé.' }
        if ([math]::Abs($n.OffsetMs) -gt 1000) { $d += 'Décalage supérieur à 1 s par rapport à ce poste.' }
        New-OTHProtoResult 'NET-NTP' $t $true ('NTP v{0} ; strate {1} ; réf. {2} ; décalage {3} ms ; délai {4} ms' -f $n.Version, $n.Stratum, $n.Ref, $n.OffsetMs, $n.DelayMs) ($d -join ' ')
    } finally { $udp.Close() }
}

# ---- HTTP : HEAD sans proxy ----
function Invoke-OTHNetHttp([string]$Target, [int]$Port) {
    $hostPart = if ($Target -match ':') { "[$Target]" } else { $Target }
    $t = 'HTTP {0}:{1}' -f $Target, $Port
    $req = [System.Net.HttpWebRequest]::Create(('http://{0}:{1}/' -f $hostPart, $Port))
    $req.Method = 'HEAD'; $req.Timeout = 3000; $req.AllowAutoRedirect = $false; $req.Proxy = $null; $req.UserAgent = 'WerbOTHarden'
    $resp = $null
    try { $resp = $req.GetResponse() }
    catch [System.Net.WebException] {
        $resp = $_.Exception.Response
        if (-not $resp) { return (New-OTHNetResult -Id 'NET-HTTP' -Title $t -Current 'aucune réponse HTTP' -Detail (Format-OTHSafeText $_.Exception.Message) -Status 'Error' -Outcome $(if ($_.Exception.Status -eq 'ConnectFailure') { 'closed' } elseif ($_.Exception.Status -eq 'Timeout') { 'filtered' } else { 'notrecognized' })) }
    }
    try {
        $loc = [string]$resp.Headers['Location']
        New-OTHProtoResult 'NET-HTTP' $t $true ('HTTP {0} {1} ; serveur : {2}{3}' -f [int]$resp.StatusCode, (Format-OTHSafeText $resp.StatusDescription 60), $(if ($resp.Headers['Server']) { Format-OTHSafeText ([string]$resp.Headers['Server']) 80 } else { '-' }), $(if ($loc) { ' ; redirection : ' + (Format-OTHSafeText $loc 120) } else { '' }))
    } finally { $resp.Close() }
}

# ---- TLS : poignée de main, certificat non validé (diagnostic) ----
function Invoke-OTHNetTls([string]$Target, [int]$Port) {
    $t = 'TLS {0}:{1}' -f $Target, $Port
    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $tcp.BeginConnect($Target, $Port, $null, $null)
        if (-not $iar.AsyncWaitHandle.WaitOne(3000, $false)) { throw "$script:NetMsgFiltered sur le port $Port (filtré ?)" }
        try { $tcp.EndConnect($iar) } catch { throw "$script:NetMsgRefused sur le port $Port (service absent)" }
        $cb = [System.Net.Security.RemoteCertificateValidationCallback]{ param($s, $c, $ch, $e) $true }
        $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, $cb)
        try {
            $ssl.ReadTimeout = 3000; $ssl.WriteTimeout = 3000
            try { $ssl.AuthenticateAsClient($Target) } catch { return (New-OTHNetResult -Id 'NET-TLS' -Title $t -Current 'poignée de main TLS impossible' -Detail (Format-OTHSafeText $_.Exception.Message) -Status 'Error' -Outcome 'notrecognized') }
            $c = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
            $weak = @(); if ([string]$ssl.SslProtocol -in 'Ssl2', 'Ssl3', 'Tls', 'Tls11') { $weak += "Protocole $($ssl.SslProtocol) obsolète." }
            if ($c.NotAfter -lt (Get-Date)) { $weak += 'Certificat EXPIRÉ.' }
            if ($c.Subject -eq $c.Issuer) { $weak += 'Certificat auto-signé.' }
            if ($c.SignatureAlgorithm.FriendlyName -match 'md5|sha1') { $weak += "Signature faible ($($c.SignatureAlgorithm.FriendlyName))." }
            New-OTHNetResult -Id 'NET-TLS' -Title ($t + ' : protocole') -Current ('{0} ; chiffrement {1} {2} bits' -f $ssl.SslProtocol, $ssl.CipherAlgorithm, $ssl.CipherStrength) -Detail ($weak -join ' ') -Outcome 'open'
            New-OTHNetResult -Id 'NET-TLS' -Title ($t + ' : certificat') -Current ('sujet {0} ; émetteur {1}' -f (Format-OTHSafeText $c.Subject), (Format-OTHSafeText $c.Issuer))
            New-OTHNetResult -Id 'NET-TLS' -Title ($t + ' : validité') -Current ('du {0:yyyy-MM-dd} au {1:yyyy-MM-dd} ; empreinte {2}' -f $c.NotBefore, $c.NotAfter, $c.Thumbprint)
        } finally { $ssl.Dispose() }
    } finally { $tcp.Close() }
}

# ---- Bannière TCP : lecture passive ----
function Invoke-OTHNetBanner([string]$Target, [int]$Port) {
    $t = 'Bannière {0}:{1}' -f $Target, $Port
    $r = Invoke-OTHTcpExchange $Target $Port $null 2500 256
    if (-not $r.Length) { return (New-OTHProtoResult 'NET-BANNER' $t $false 'connecté, aucune bannière (le service attend une requête)') }
    New-OTHProtoResult 'NET-BANNER' $t $true (Format-OTHSafeText ([System.Text.Encoding]::ASCII.GetString($r)).Trim())
}

# ------------------------------------------------------------
#  Test de liaison : jeu de liaisons ATTENDUES (données JSON validées) comparé au constaté.
#  Une liaison = un contrôle (tcp, ping ou l'un des protocoles ci-dessus) + un port + un résultat attendu :
#    open (joignable et reconnu) | closed (refusé) | filtered (sans réponse) | unreachable (refusé OU filtré)
#  Les profils fournis sont dans policies/links/ ; un fichier .json de l'utilisateur est accepté (même schéma).
#  Les données ne sont jamais évaluées comme du code : seuls des champs typés et listés sont lus.
# ------------------------------------------------------------
$script:LinkChecks  = @('tcp', 'ping', 'modbus', 's7', 'enip', 'opcua', 'iec104', 'ntp', 'http', 'tls', 'banner')
$script:LinkExpects = @('open', 'closed', 'filtered', 'unreachable')
$script:LinkMax     = 64
$script:LinkMaxBytes = 262144

# Retourne la liste des erreurs (vide = valide)
function Test-OTHLinkSet($Set) {
    $err = @()
    if ($Set.schema_version -ne 1) { $err += 'schema_version doit valoir 1' }
    foreach ($k in $Set.PSObject.Properties.Name) { if ($k -notin 'schema_version', 'name', 'description', 'links') { $err += "champ inconnu : $k" } }
    if ([string]$Set.name -notmatch '^[A-Za-z0-9][A-Za-z0-9 _\-\.]{0,60}$') { $err += 'name invalide (lettres, chiffres, espace, _ - . ; 60 max)' }
    $links = @($Set.links)
    if (-not $links.Count -or $null -eq $Set.links) { return @($err + 'links vide ou absent') }
    if ($links.Count -gt $script:LinkMax) { return @($err + "trop de liaisons ($($links.Count) > $script:LinkMax)") }
    $seen = @{}
    foreach ($l in $links) {
        $id = [string]$l.id
        if ($id -notmatch '^[A-Za-z0-9_\-]{1,40}$') { $err += "id invalide : '$id'"; continue }
        if ($seen.ContainsKey($id)) { $err += "$id : id en double" }
        $seen[$id] = $true
        foreach ($k in $l.PSObject.Properties.Name) { if ($k -notin 'id', 'title', 'check', 'port', 'expect', 'severity') { $err += "$id : champ inconnu '$k'" } }
        if ([string]$l.title -notmatch '^[^\x00-\x1F\x7F<>]{1,80}$') { $err += "$id : title invalide (1-80 caractères imprimables, sans < >)" }
        if ([string]$l.check -notin $script:LinkChecks) { $err += "$id : check inconnu '$($l.check)'" }
        if ([string]$l.expect -notin $script:LinkExpects) { $err += "$id : expect inconnu '$($l.expect)' (open|closed|filtered|unreachable)" }
        if ($null -ne $l.severity -and [string]$l.severity -notin 'low', 'medium', 'high') { $err += "$id : severity inconnue" }
        if ([string]$l.check -eq 'ping') {
            if ($null -ne $l.port) { $err += "$id : ping n'a pas de port" }
        } else {
            $pi = 0
            if ($null -eq $l.port) { if ([string]$l.check -eq 'tcp' -or -not $script:NetDefaultPort.ContainsKey([string]$l.check)) { $err += "$id : port requis" } }
            elseif (-not [int]::TryParse([string]$l.port, [ref]$pi) -or $pi -lt 1 -or $pi -gt 65535 -or $l.port -is [string]) { $err += "$id : port invalide (entier 1-65535)" }
        }
    }
    $err
}

function Get-OTHLinkDir { $pd = Resolve-OTHPolicyDir $null; if ($pd) { $d = Join-Path $pd 'links'; if (Test-Path -LiteralPath $d -PathType Container) { return $d } }; $null }

function Get-OTHLinkProfiles {
    $d = Get-OTHLinkDir
    if (-not $d) { return @() }
    foreach ($f in @(Get-ChildItem -LiteralPath $d -Filter '*.json' -File | Sort-Object Name)) {
        $desc = ''; try { $desc = [string]((Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).description) } catch { }
        [pscustomobject]@{ Name = $f.BaseName; Description = $desc }
    }
}

# $Spec : nom de profil fourni, ou chemin d'un fichier .json
function Get-OTHLinkSet([string]$Spec) {
    if ($Spec -match '^[a-z0-9][a-z0-9\-]{0,40}$') {
        $d = Get-OTHLinkDir
        $f = if ($d) { Join-Path $d ($Spec + '.json') } else { '' }
        if (-not $f -or -not (Test-Path -LiteralPath $f -PathType Leaf)) { throw "Profil de liaisons introuvable : $Spec (voir -Links list)" }
        $src = "profil $Spec"
    } else {
        if (-not (Test-Path -LiteralPath $Spec -PathType Leaf)) { throw "Fichier de liaisons introuvable : $Spec" }
        $f = (Resolve-Path -LiteralPath $Spec).Path; $src = 'fichier ' + (Split-Path -Leaf $f)
    }
    if ((Get-Item -LiteralPath $f).Length -gt $script:LinkMaxBytes) { throw "Fichier de liaisons trop volumineux (> $($script:LinkMaxBytes / 1024) Ko)" }
    try { $set = Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json } catch { throw "Fichier de liaisons illisible (JSON invalide) : $src" }
    $e = @(Test-OTHLinkSet $set)
    if ($e.Count) { throw ("Liaisons rejetées ({0}) : {1}" -f $src, (($e | Select-Object -First 5) -join ' ; ') + $(if ($e.Count -gt 5) { " ; (+$($e.Count - 5) autre(s))" } else { '' })) }
    @{ Set = $set; Source = $src }
}

# Exécute UNE liaison et classe le constaté : open | notrecognized | closed | filtered | error
function Get-OTHLinkOutcome([string]$Check, [string]$Target, [int]$Port) {
    $r = $null
    try {
        $r = switch ($Check) {
            'tcp'    { Invoke-OTHNetPort $Target $Port }
            'ping'   { Invoke-OTHNetPing $Target 2 }
            'modbus' { Invoke-OTHNetModbus $Target $Port }
            's7'     { Invoke-OTHNetS7 $Target $Port }
            'enip'   { Invoke-OTHNetEnip $Target $Port }
            'opcua'  { Invoke-OTHNetOpcUa $Target $Port }
            'iec104' { Invoke-OTHNetIec104 $Target $Port }
            'ntp'    { Invoke-OTHNetNtp $Target $Port }
            'http'   { Invoke-OTHNetHttp $Target $Port }
            'tls'    { Invoke-OTHNetTls $Target $Port }
            'banner' { Invoke-OTHNetBanner $Target $Port }
        }
    } catch {
        $m = $_.Exception.Message
        if ($m -like "$script:NetMsgRefused*")  { return @{ Outcome = 'closed';   Text = 'refusé (aucun service)' } }
        if ($m -like "$script:NetMsgFiltered*") { return @{ Outcome = 'filtered'; Text = 'filtré / sans réponse' } }
        return @{ Outcome = 'error'; Text = (Format-OTHSafeText $m 120) }
    }
    $first = @($r)[0]
    $o = if ($first -and $first.PSObject.Properties['Outcome']) { [string]$first.Outcome } else { 'error' }
    $txt = @{ open = 'ouvert / reconnu'; notrecognized = 'répond, mais ce n''est pas ce protocole'; closed = 'refusé (aucun service)'; filtered = 'filtré / sans réponse'; error = 'test impossible' }[$o]
    $detail = if ($first) { [string]$first.Detail } else { '' }
    if ($Check -eq 'tcp') { $detail = '' }
    if ($o -eq 'error' -and $first) { $txt = [string]$first.Current; $detail = [string]$first.Detail }
    @{ Outcome = $o; Text = $txt; Detail = $detail; Raw = [string]$first.Current }
}

function Invoke-OTHNetLink([string]$Target, [string]$Spec) {
    if ($Spec -eq 'list') {
        $p = @(Get-OTHLinkProfiles)
        if (-not $p.Count) { return (New-OTHNetResult -Id 'NET-LINK' -Title 'Profils de liaisons' -Current 'aucun profil trouvé (dossier policies\links absent)' -Status 'Skipped') }
        foreach ($x in $p) { New-OTHNetResult -Id 'NET-LINK' -Title ('Profil : ' + $x.Name) -Current $x.Description }
        return
    }
    $ls = Get-OTHLinkSet $Spec
    $set = $ls.Set
    $script:NetDomain = 'Liaison : ' + [string]$set.name
    $expTxt = @{ open = 'ouvert / reconnu'; closed = 'fermé (refusé)'; filtered = 'filtré (sans réponse)'; unreachable = 'inaccessible (refusé ou filtré)' }
    $ok = 0; $n = 0
    New-OTHNetResult -Id 'LINK-INFO' -Title ('Jeu de liaisons : ' + $set.name) -Current ('{0} liaison(s) vers {1} ({2})' -f @($set.links).Count, $Target, $ls.Source) -Detail ([string]$set.description)
    foreach ($l in @($set.links)) {
        $n++
        $port = 0; if ($null -ne $l.port) { $port = [int]$l.port } elseif ($script:NetDefaultPort.ContainsKey([string]$l.check)) { $port = [int]$script:NetDefaultPort[[string]$l.check] }
        $o = Get-OTHLinkOutcome ([string]$l.check) $Target $port
        $sev = if ($l.severity) { [string]$l.severity } else { 'medium' }
        $label = if ($port) { '{0} ({1}:{2})' -f $l.title, $l.check, $port } else { '{0} ({1})' -f $l.title, $l.check }
        $exp = [string]$l.expect
        if ($o.Outcome -eq 'error') {
            New-OTHResult -Domain $script:NetDomain -Id ([string]$l.id) -Title $label -Status 'Error' -Current $o.Text -Expected $expTxt[$exp] -Severity $sev -Detail $o.Detail
            continue
        }
        $good = switch ($exp) { 'open' { $o.Outcome -eq 'open' } 'closed' { $o.Outcome -eq 'closed' } 'filtered' { $o.Outcome -eq 'filtered' } 'unreachable' { $o.Outcome -in 'closed', 'filtered' } }
        if ($good) { $ok++ }
        New-OTHResult -Domain $script:NetDomain -Id ([string]$l.id) -Title $label -Status $(if ($good) { 'Compliant' } else { 'NonCompliant' }) `
            -Current $o.Text -Expected $expTxt[$exp] -Severity $sev -Impact 'none' -Detail $(if ($good) { '' } else { $o.Detail })
    }
    New-OTHNetResult -Id 'LINK-SUM' -Title 'Synthèse' -Current ('{0}/{1} liaison(s) conforme(s)' -f $ok, $n)
}

# ------------------------------------------------------------
#  Actions modifiantes (passent par le moteur : audit / simulation / sauvegarde / rollback)
# ------------------------------------------------------------
function Get-OTHNetIpPlan {
    param([string]$Iface, [string]$Ip, [int]$Prefix, [string]$Gateway)
    $idx = Resolve-OTHAdapterIndex $Iface
    New-OTHItem -Domain ('Réseau : Adresse IP statique') -Id ('NET-IP-{0}' -f $idx) -Title ('Adresse IPv4 statique - ' + $Iface) -Type 'ip' `
        -Target @{ Index = $idx; Address = $Ip; Prefix = $Prefix; Gateway = $Gateway } -Severity 'high' -Impact 'high'
}

function Invoke-OTHNetDnsFlush {
    param([switch]$Apply)
    $id = 'NET-DNSFLUSH'; $title = 'Vider le cache DNS client'
    if (-not $Apply)            { return (New-OTHNetResult -Id $id -Title $title -Current 'non exécuté (audit)' -Detail 'Action non réversible sans effet persistant.') }
    if ($script:OTH.DryRun)     { return (New-OTHNetResult -Id $id -Title $title -Status 'WouldApply') }
    try {
        $script:OTH.Persist = $true
        $null = Invoke-OTHNative 'ipconfig.exe' @('/flushdns')
        Write-OTHLog CHANGE 'cache DNS client vidé (ipconfig /flushdns)'
        New-OTHNetResult -Id $id -Title $title -Status 'Applied'
    } catch { New-OTHNetResult -Id $id -Title $title -Status 'Error' -Detail $_.Exception.Message }
}

# ------------------------------------------------------------
#  Point d'entrée
# ------------------------------------------------------------
function Invoke-OTHNetTool {
    param([string]$Key, [hashtable]$Params = @{}, [switch]$Apply)
    $tool = Get-OTHNetTool $Key
    if (-not $tool) { throw "Outil réseau inconnu : $Key" }
    $p = Test-OTHNetParams $Key $Params
    $script:NetDomain = $(if ($tool.Group -eq 'boot') { 'Démarrage : ' } elseif ($tool.Group -eq 'fw') { 'Pare-feu : ' } else { 'Réseau : ' }) + $tool.Name
    if ($Apply -and $tool.Mutating -and -not $script:OTH.DryRun) { $script:OTH.Persist = $true }
    Write-OTHLog INFO "Outil réseau $Key"
    $res = @(
        try {
            switch ($Key) {
                'ipcfg'    { Get-OTHNetIpConfig $p.Iface }
                'ifstat'   { Get-OTHNetIfStats $p.Iface }
                'conn'     { Get-OTHNetConnections }
                'listen'   { Get-OTHNetListeners }
                'arp'      { Get-OTHNetArp }
                'route'    { Get-OTHNetRoutes }
                'dnscache' { Get-OTHNetDnsCache }
                'proxy'    { Get-OTHNetProxy }
                'profile'  { Get-OTHNetProfile }
                'time'     { Get-OTHNetTimeStatus }
                'ping'     { Invoke-OTHNetPing $p.Target $p.Count }
                'port'     { Invoke-OTHNetPort $p.Target $p.Port }
                'trace'    { Invoke-OTHNetTrace $p.Target }
                'resolve'  { Invoke-OTHNetResolve $p.Target $p.DnsServer }
                'modbus'   { Invoke-OTHNetModbus $p.Target $p.Port }
                's7'       { Invoke-OTHNetS7 $p.Target $p.Port }
                'enip'     { Invoke-OTHNetEnip $p.Target $p.Port }
                'opcua'    { Invoke-OTHNetOpcUa $p.Target $p.Port }
                'iec104'   { Invoke-OTHNetIec104 $p.Target $p.Port }
                'ntp'      { Invoke-OTHNetNtp $p.Target $p.Port }
                'http'     { Invoke-OTHNetHttp $p.Target $p.Port }
                'tls'      { Invoke-OTHNetTls $p.Target $p.Port }
                'banner'   { Invoke-OTHNetBanner $p.Target $p.Port }
                'link'     { Invoke-OTHNetLink $p.Target $p.Links }
                'fwprof'   { Get-OTHNetFwProfiles }
                'fwrules'  { Get-OTHNetFwRules }
                'shares'   { Get-OTHNetShares }
                'smbcfg'   { Get-OTHNetSmbConfig }
                'ipset'    { Invoke-OTHPlan -Items @(Get-OTHNetIpPlan -Iface $p.Iface -Ip $p.Ip -Prefix $p.Prefix -Gateway $p.Gateway) -Apply:$Apply }
                'dnsflush' { Invoke-OTHNetDnsFlush -Apply:$Apply }
                'fwset'    { Get-OTHFwInfoResult 'fwset' $p; Invoke-OTHPlan -Items @(Get-OTHFwSetItems $p) -Apply:$Apply }
                'fwadd'    { Get-OTHFwInfoResult 'fwadd' $p; Invoke-OTHPlan -Items @(Get-OTHFwAddItem $p) -Apply:$Apply }
                'fwdel'    { Invoke-OTHPlan -Items @(Get-OTHFwDelItem $p) -Apply:$Apply }
                'fwstate'  { Get-OTHFwInfoResult 'fwstate' $p; Invoke-OTHPlan -Items @(Get-OTHFwStateItem $p) -Apply:$Apply }
                'bootadd'  { Get-OTHBootInfoResult $p; Invoke-OTHPlan -Items @(Get-OTHBootAddItem $p) -Apply:$Apply }
                'bootdel'  { Invoke-OTHPlan -Items @(Get-OTHBootDelItem $p) -Apply:$Apply }
            }
        } catch {
            Write-OTHLog ERROR "Outil réseau $Key : $($_.Exception.Message)"
            New-OTHNetResult -Id ('NET-' + $Key.ToUpper()) -Title $tool.Name -Status 'Error' -Detail $_.Exception.Message
        }
    )
    if ($res.Count -gt $script:NetMaxRows) {
        $extra = $res.Count - $script:NetMaxRows
        $res = @($res | Select-Object -First $script:NetMaxRows) + (New-OTHNetResult -Id 'NET-TRUNC' -Title "$extra ligne(s) supplémentaire(s) non affichée(s)" -Detail "Limite d'affichage : $($script:NetMaxRows) lignes.")
    }
    if (-not $res.Count) { $res = @(New-OTHNetResult -Id ('NET-' + $Key.ToUpper()) -Title $tool.Name -Current 'aucun élément') }
    $res
}

#endregion
#region Audit.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Diagnostic système (LECTURE SEULE) : reprise des scripts d'audit de legacy/Private
#    - Audit-update.ps1        -> « Mises à jour : état détaillé »
#    - check_soft_startup.ps1  -> « Démarrage automatique »
#  Conformité à la charte : aucune écriture, aucun effet de bord (pas d'objet COM qui démarre un service),
#  valeurs affichées assainies, nombre de lignes plafonné.
# ============================================================

$script:AuditMaxRows = 200

function Get-OTHAuditTools {
    @(
        @{ Key = 'update';  Group = 'poste';   Name = 'Mises à jour : état détaillé'; Desc = 'Services de mise à jour, stratégies Windows Update, source (WSUS ou Microsoft Update), mode détecté, tâches de l''orchestrateur et derniers correctifs installés. Lecture seule.' }
        @{ Key = 'startup'; Group = 'persist'; Name = 'Démarrage automatique';        Desc = 'Ce qui se lance tout seul : tâches planifiées au démarrage ou à l''ouverture de session, clés Run du registre, dossiers de démarrage. Les éléments hors Microsoft sont signalés. Lecture seule.' }
        @{ Key = 'inventory'; Group = 'inventaire'; Name = 'Inventaire de la machine (JSON)'; Desc = 'Relevé complet : machine, système, matériel, réseau, applications installées, comptes, correctifs, certificats, points de durcissement. Enregistrable en JSON pour l''import « Inventaires de machines » de WerbExploitation. Lecture seule ; aucune clé de licence ni nom d''utilisateur.' }
        @{ Key = 'admins';   Group = 'compte';  Name = 'Administrateurs locaux';        Desc = 'Membres du groupe Administrateurs de la machine (comptes locaux et de domaine) : principe du moindre privilège.' }
        @{ Key = 'accounts'; Group = 'compte';  Name = 'Comptes locaux';                  Desc = 'Comptes locaux : actifs ou désactivés, mot de passe requis, expiration, verrouillage. Signale les comptes actifs sans mot de passe.' }
        @{ Key = 'pwdpol';   Group = 'compte';  Name = 'Politique de mot de passe locale'; Desc = 'Longueur minimale, durée de validité, historique, verrouillage après échecs (net accounts).' }
        @{ Key = 'seclog';   Group = 'compte';  Name = 'Journal de sécurité : événements sensibles'; Desc = 'Sur 7 jours : échecs de connexion, comptes verrouillés ou créés, ajouts à un groupe local et EFFACEMENT du journal (signe classique d''intrusion). Droits administrateur requis.' }
        @{ Key = 'defender'; Group = 'poste';   Name = 'Antivirus et Defender';           Desc = 'État de Microsoft Defender (service, temps réel, signatures) ou de l''antivirus déclaré au Centre de sécurité.' }
        @{ Key = 'bitlocker'; Group = 'poste';  Name = 'Chiffrement BitLocker';           Desc = 'État de protection de chaque volume. Jamais de clé de récupération affichée.' }
        @{ Key = 'certs';    Group = 'poste';   Name = 'Certificats expirés ou proches de l''expiration'; Desc = 'Certificats de la machine (personnel, racines, éditeurs approuvés) expirés ou expirant sous 90 jours.' }
        @{ Key = 'tasks';    Group = 'persist'; Name = 'Tâches planifiées hors Microsoft'; Desc = 'Toutes les tâches planifiées créées hors du dossier Microsoft : déclencheur, compte, programme lancé.' }
        @{ Key = 'svcauto';  Group = 'persist'; Name = 'Services automatiques arrêtés';  Desc = 'Services configurés pour démarrer seuls mais arrêtés : service en échec ou désactivé par erreur.' }
    )
}
function Get-OTHAuditTool([string]$Key) { foreach ($t in (Get-OTHAuditTools)) { if ($t.Key -eq $Key) { return $t } }; $null }

function Get-OTHAuditMenuItems([string[]]$Keys, [string]$Group) {
    foreach ($t in (Get-OTHAuditTools)) { if ((-not $Keys -or $Keys -contains $t.Key) -and (-not $Group -or $t.Group -eq $Group)) { @{ Key = 'sys-' + $t.Key; Name = $t.Name; Apply = $false; Domains = @(); Desc = $t.Desc; Nature = 'read' } } }
}

function New-OTHAuditRow($Id, $Title, $Current = '', $Detail = '', $Status = 'Info') {
    New-OTHResult -Domain $script:AuditDomain -Id $Id -Title $Title -Status $Status -Current $Current -Detail $Detail
}

# Valeurs d'une clé de registre sous forme de lignes (nom -> valeur typée)
function Get-OTHRegValueRows($Id, $Label, [string]$Path) {
    $key = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    if (-not $key) { return (New-OTHAuditRow $Id $Label 'clé absente (aucune stratégie définie)') }
    $names = @($key.GetValueNames())
    if (-not $names.Count) { return (New-OTHAuditRow $Id $Label 'clé présente, sans valeur') }
    foreach ($n in $names) {
        $disp = if ($n) { $n } else { '(Par défaut)' }
        New-OTHAuditRow $Id ("$Label : $disp") ('{0} ({1})' -f (Format-OTHSafeText (Format-OTHValue $key.GetValue($n, $null, 'DoNotExpandEnvironmentNames'))), $key.GetValueKind($n))
    }
}

# ---------------- Mises à jour : état détaillé (Audit-update.ps1) ----------------
function Get-OTHAuditUpdate {
    # 1) Services
    foreach ($n in 'wuauserv', 'UsoSvc', 'BITS', 'DoSvc') {
        $i = Get-OTHServiceInfo $n
        if ($i) { New-OTHAuditRow 'AUD-UPD-SVC' "Service $n" ('démarrage {0} ; état {1}' -f $i.Startup, $i.Status) }
        else { New-OTHAuditRow 'AUD-UPD-SVC' "Service $n" 'absent de cette version de Windows' '' 'Skipped' }
    }
    # 2) Mode détecté par WerbOTHarden
    $m = Get-OTHUpdateMode
    New-OTHAuditRow 'AUD-UPD-MODE' 'Mode de mise à jour détecté' ('{0}{1}' -f $m.Mode, $(if ($m.Server) { " ($($m.Server))" } else { '' })) 'Unmanaged = défaut Windows | Manual = pas d''automatique | Notify = notification, l''opérateur valide | Server = WSUS | Blocked = interdit'
    # 3) Stratégies (GPO locale ou de domaine, lues dans le registre)
    Get-OTHRegValueRows 'AUD-UPD-POL' 'Stratégie WindowsUpdate' $script:WU
    Get-OTHRegValueRows 'AUD-UPD-POL' 'Stratégie WindowsUpdate\AU' "$script:WU\AU"
    # 4) Source de mise à jour
    $wsus = Get-OTHRegState -Path $script:WU -Name 'WUServer'
    New-OTHAuditRow 'AUD-UPD-SRC' 'Source de mise à jour' $(if ($wsus.Exists -and $wsus.Value) { 'WSUS : ' + (Format-OTHSafeText ([string]$wsus.Value)) } else { 'Microsoft Update (aucun serveur WSUS configuré)' })
    foreach ($n in 'WUStatusServer', 'DoNotConnectToWindowsUpdateInternetLocations', 'DeferQualityUpdates', 'DeferFeatureUpdates') {
        $s = Get-OTHRegState -Path $script:WU -Name $n
        New-OTHAuditRow 'AUD-UPD-SRC' $n $(if ($s.Exists) { Format-OTHSafeText (Format-OTHValue $s.Value) } else { '<non défini>' })
    }
    # 5) Services enregistrés (COM) : SEULEMENT si wuauserv tourne déjà (l'instanciation peut démarrer le service : effet de bord interdit)
    $w = Get-OTHServiceInfo 'wuauserv'
    if ($w -and $w.Status -eq 'Running') {
        try {
            $sm = New-Object -ComObject Microsoft.Update.ServiceManager
            foreach ($s in @($sm.Services)) { New-OTHAuditRow 'AUD-UPD-REG' ([string]$s.Name) ('service par défaut : {0} ; géré : {1}' -f $s.IsDefaultAUService, $s.IsManaged) }
        } catch { New-OTHAuditRow 'AUD-UPD-REG' 'Services enregistrés' 'interrogation impossible' $_.Exception.Message 'Skipped' }
    } else {
        New-OTHAuditRow 'AUD-UPD-REG' 'Services enregistrés (Microsoft Update)' 'non interrogés' 'wuauserv est arrêté : l''interroger le démarrerait. Démarrez-le volontairement si vous voulez cette information.' 'Skipped'
    }
    # 6) Tâches de l'orchestrateur
    if (Test-OTHCmd 'Get-ScheduledTask') {
        $tasks = @(Get-ScheduledTask -TaskPath '\Microsoft\Windows\UpdateOrchestrator\*' -ErrorAction SilentlyContinue | Sort-Object TaskName)
        if (-not $tasks.Count) { New-OTHAuditRow 'AUD-UPD-TSK' 'Tâches UpdateOrchestrator' 'aucune tâche lisible' 'Droits administrateur requis pour lister ces tâches.' }
        foreach ($t in $tasks) { New-OTHAuditRow 'AUD-UPD-TSK' ([string]$t.TaskName) ([string]$t.State) }
    } else { New-OTHAuditRow 'AUD-UPD-TSK' 'Tâches UpdateOrchestrator' 'planificateur non disponible' 'Get-ScheduledTask absent (Windows 8 / Server 2012 requis)' 'Skipped' }
    # 7) Derniers correctifs
    $fix = @(Get-CimInstance -ClassName Win32_QuickFixEngineering -ErrorAction SilentlyContinue | Sort-Object { if ($_.InstalledOn) { [datetime]$_.InstalledOn } else { [datetime]::MinValue } } -Descending | Select-Object -First 10)
    if (-not $fix.Count) { New-OTHAuditRow 'AUD-UPD-FIX' 'Derniers correctifs' 'aucun correctif listé' }
    foreach ($f in $fix) { New-OTHAuditRow 'AUD-UPD-FIX' ([string]$f.HotFixID) ('{0} ; installé le {1}' -f (Format-OTHSafeText ([string]$f.Description)), $(if ($f.InstalledOn) { ([datetime]$f.InstalledOn).ToString('yyyy-MM-dd') } else { 'date inconnue' })) }
}

# ---------------- Démarrage automatique (check_soft_startup.ps1) ----------------
# Convertit des tâches planifiées en lignes : seules celles NON désactivées avec un déclencheur démarrage / ouverture de session
function ConvertTo-OTHStartupTaskRows($Tasks) {
    foreach ($t in @($Tasks)) {
        if ([string]$t.State -eq 'Disabled') { continue }
        $trg = @(@($t.Triggers) | Where-Object { $_ -and $_.CimClass -and $_.CimClass.CimClassName -in 'MSFT_TaskBootTrigger', 'MSFT_TaskLogonTrigger' })
        if (-not $trg.Count) { continue }
        $kinds = (($trg | ForEach-Object { $_.CimClass.CimClassName -replace 'MSFT_Task|Trigger', '' } | Select-Object -Unique) -join ', ')
        $exec = ((@($t.Actions) | ForEach-Object { ('{0} {1}' -f $_.Execute, $_.Arguments).Trim() }) -join ' | ')
        $third = ([string]$t.TaskPath -notlike '\Microsoft\*')
        New-OTHAuditRow 'AUD-STU-TSK' ('Tâche {0}{1}' -f $t.TaskPath, $t.TaskName) `
            ('déclencheur {0} ; exécute : {1} ; compte : {2} ; état {3}' -f $kinds, (Format-OTHSafeText $exec 160), $t.Principal.UserId, $t.State) `
            $(if ($third) { 'Tâche hors \Microsoft\ : à examiner (éditeur, emplacement du programme).' } else { '' })
    }
}

function Get-OTHAuditStartup {
    # 1) Tâches planifiées
    if (Test-OTHCmd 'Get-ScheduledTask') {
        $rows = @(ConvertTo-OTHStartupTaskRows (Get-ScheduledTask -ErrorAction SilentlyContinue))
        $rows = @($rows | Sort-Object { $_.Detail -eq '' }, Title)        # hors Microsoft en premier
        if (-not $rows.Count) { New-OTHAuditRow 'AUD-STU-TSK' 'Tâches au démarrage / à l''ouverture de session' 'aucune' } else { $rows }
    } else { New-OTHAuditRow 'AUD-STU-TSK' 'Tâches planifiées' 'planificateur non disponible' 'Get-ScheduledTask absent (Windows 8 / Server 2012 requis)' 'Skipped' }
    # 2) Clés Run
    $runKeys = @(
        @('HKLM Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'),
        @('HKLM RunOnce', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce'),
        @('HKLM Run (32 bits)', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'),
        @('HKCU Run (utilisateur courant)', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run')
    )
    foreach ($rk in $runKeys) {
        $key = Get-Item -LiteralPath $rk[1] -ErrorAction SilentlyContinue
        if (-not $key) { continue }
        foreach ($n in @($key.GetValueNames())) {
            if (-not $n) { continue }
            New-OTHAuditRow 'AUD-STU-RUN' ('{0} : {1}' -f $rk[0], $n) (Format-OTHSafeText (Format-OTHValue $key.GetValue($n, $null, 'DoNotExpandEnvironmentNames')) 200) 'Programme lancé à l''ouverture de session : vérifier son éditeur.'
        }
    }
    # 3) Dossiers de démarrage
    foreach ($f in @(@('Tous les utilisateurs', 'CommonStartup'), @('Utilisateur courant', 'Startup'))) {
        $d = [Environment]::GetFolderPath($f[1])
        if (-not $d -or -not (Test-Path -LiteralPath $d -PathType Container)) { continue }
        foreach ($i in @(Get-ChildItem -LiteralPath $d -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' })) {
            New-OTHAuditRow 'AUD-STU-DIR' ('Dossier de démarrage ({0}) : {1}' -f $f[0], $i.Name) (Format-OTHSafeText $i.FullName 200) 'Raccourci ou programme lancé à l''ouverture de session.'
        }
    }
}

# ---------------- Point d'entrée ----------------
function Invoke-OTHAuditTool {
    param([string]$Key)
    $tool = Get-OTHAuditTool $Key
    if (-not $tool) { throw "Outil de diagnostic inconnu : $Key" }
    $script:AuditDomain = 'Système : ' + $tool.Name
    Write-OTHLog INFO "Diagnostic système $Key"
    $res = @(
        try {
            switch ($Key) {
                'update'  { Get-OTHAuditUpdate }
                'startup' { Get-OTHAuditStartup }
                'inventory' { Get-OTHAuditInventory }
                'admins'  { Get-OTHAuditAdmins }
                'accounts' { Get-OTHAuditAccounts }
                'pwdpol'  { Get-OTHAuditPwdPolicy }
                'seclog'  { Get-OTHAuditSecLog }
                'defender' { Get-OTHAuditDefender }
                'bitlocker' { Get-OTHAuditBitLocker }
                'certs'   { Get-OTHAuditCerts }
                'tasks'   { Get-OTHAuditTasks }
                'svcauto' { Get-OTHAuditServicesAuto }
            }
        } catch {
            Write-OTHLog ERROR "Diagnostic système $Key : $($_.Exception.Message)"
            New-OTHAuditRow ('AUD-' + $Key.ToUpper()) $tool.Name '' $_.Exception.Message 'Error'
        }
    )
    $max = $(if ($Key -eq 'inventory') { 250 } else { $script:AuditMaxRows })
    if ($res.Count -gt $max) {
        $extra = $res.Count - $max
        $res = @($res | Select-Object -First $max) + (New-OTHAuditRow 'AUD-TRUNC' "$extra ligne(s) supplémentaire(s) non affichée(s)" '' "Limite d'affichage : $max lignes.")
    }
    if (-not $res.Count) { $res = @(New-OTHAuditRow ('AUD-' + $Key.ToUpper()) $tool.Name 'aucun élément') }
    $res
}

#endregion
#region AuditPoste.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Diagnostic du poste (LECTURE SEULE) : comptes et accès, protection du poste, persistance.
#  Reprise des commandes « Security » de l'ancien carnet PSbook (legacy/commands.csv), réécrites selon la charte :
#  aucune écriture, aucun effet de bord, exécutables système par chemin absolu, valeurs assainies, lignes plafonnées,
#  AUCUN secret affiché (ni clé de récupération BitLocker, ni mot de passe, ni empreinte de mot de passe).
#  Les lignes « NonCompliant » signalent un constat à examiner, jamais une modification faite.
# ============================================================

# ---------------- Comptes et accès ----------------
function Get-OTHAuditAdmins {
    $sid = New-Object System.Security.Principal.SecurityIdentifier 'S-1-5-32-544'
    $gname = $sid.Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]      # nom localisé du groupe (Administrateurs / Administrators)
    $g = [ADSI]("WinNT://$env:COMPUTERNAME/$gname,group")
    $n = 0
    foreach ($m in @($g.psbase.Invoke('Members'))) {
        $t = $m.GetType()
        $name = [string]$t.InvokeMember('Name', 'GetProperty', $null, $m, $null)
        $cls  = [string]$t.InvokeMember('Class', 'GetProperty', $null, $m, $null)
        $path = [string]$t.InvokeMember('AdsPath', 'GetProperty', $null, $m, $null)
        # chemin ADSI : WinNT://<groupe de travail>/<MACHINE>/<nom> pour un compte local, WinNT://<DOMAINE>/<nom> pour un compte de domaine
        $origin = if ($path -match ('/' + [regex]::Escape($env:COMPUTERNAME) + '/[^/]+$')) { 'compte local' } else { 'compte de domaine' }
        $n++
        New-OTHAuditRow 'AUD-ADM' ('Administrateur : ' + (Format-OTHSafeText $name 80)) ('{0} ; {1}' -f $cls, $origin) $(if ($n -gt 3) { 'Plus de trois administrateurs : vérifier que chacun est nécessaire.' } else { '' })
    }
    New-OTHAuditRow 'AUD-ADM-N' ("Membres du groupe « $gname »") ('{0} membre(s)' -f $n) 'Principe du moindre privilège : seuls les comptes d''administration nominatifs doivent figurer ici.' $(if ($n -gt 3) { 'NonCompliant' } else { 'Info' })
}

function Get-OTHAuditAccounts {
    $acc = @(Get-CimInstance -ClassName Win32_UserAccount -Filter 'LocalAccount=True' -ErrorAction Stop | Sort-Object Name)
    foreach ($a in $acc) {
        $flag = @()
        $actif = -not $a.Disabled
        if ($actif -and -not $a.PasswordRequired) { $flag += 'Compte actif SANS mot de passe requis.' }
        if ($actif -and -not $a.PasswordExpires)  { $flag += 'Le mot de passe n''expire jamais (courant en OT ; compenser par un mot de passe long et unique).' }
        if ($a.Lockout) { $flag += 'Compte verrouillé.' }
        $bad = ($actif -and -not $a.PasswordRequired)
        New-OTHAuditRow 'AUD-ACC' ('Compte local : ' + (Format-OTHSafeText ([string]$a.Name) 60)) ('{0} ; mot de passe requis : {1} ; expire : {2}' -f $(if ($actif) { 'actif' } else { 'désactivé' }), $(if ($a.PasswordRequired) { 'oui' } else { 'non' }), $(if ($a.PasswordExpires) { 'oui' } else { 'non' })) ($flag -join ' ') $(if ($bad) { 'NonCompliant' } else { 'Info' })
    }
    if (-not $acc.Count) { New-OTHAuditRow 'AUD-ACC' 'Comptes locaux' 'aucun' }
}

function Get-OTHAuditPwdPolicy {
    $lines = @(Invoke-OTHNative 'net.exe' @('accounts'))
    $n = 0
    foreach ($l in $lines) {
        $m = [regex]::Match([string]$l, '^(.*?)\s*:\s{1,}(.+)$')
        if (-not $m.Success) { continue }
        $n++
        New-OTHAuditRow 'AUD-PWD' (Format-OTHSafeText $m.Groups[1].Value.Trim() 90) (Format-OTHSafeText $m.Groups[2].Value.Trim() 90)
    }
    if (-not $n) { New-OTHAuditRow 'AUD-PWD' 'Politique de mot de passe locale' 'illisible' 'net accounts n''a rien renvoyé d''exploitable.' 'Skipped' }
}

# Événements sensibles du journal Sécurité sur 7 jours : échecs de connexion, verrouillages, comptes créés, ajouts à un groupe local, EFFACEMENT du journal
function Get-OTHAuditSecLog {
    $days = 7; $since = (Get-Date).AddDays(-$days)
    try {
        $cfg = New-Object System.Diagnostics.Eventing.Reader.EventLogConfiguration 'Security'
        New-OTHAuditRow 'AUD-SEC-CFG' 'Journal Sécurité : taille et mode' ('maximum {0} Mo ; mode {1}' -f [math]::Round($cfg.MaximumSizeInBytes / 1MB), $cfg.LogMode) 'Un journal trop petit s''écrase vite : voir les politiques WIN-LOG-001 à 003.'
    } catch { New-OTHAuditRow 'AUD-SEC-CFG' 'Journal Sécurité' 'illisible' 'Droits administrateur requis pour lire le journal Sécurité.' 'Skipped'; return }
    $ids = @(4625, 4740, 4720, 4732, 1102)
    $ev = @()
    try { $ev = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = $ids; StartTime = $since } -MaxEvents 5000 -ErrorAction Stop) }
    catch { if ($_.Exception.Message -notmatch 'No events|Aucun événement|aucun') { New-OTHAuditRow 'AUD-SEC' 'Journal Sécurité' 'illisible' (Format-OTHSafeText $_.Exception.Message 200) 'Skipped'; return } }
    $lib = @{ 4625 = 'Échecs de connexion'; 4740 = 'Comptes verrouillés'; 4720 = 'Comptes créés'; 4732 = 'Ajouts à un groupe local'; 1102 = 'JOURNAL EFFACÉ' }
    foreach ($id in $ids) {
        $e = @($ev | Where-Object { $_.Id -eq $id })
        $last = if ($e.Count) { ($e | Sort-Object TimeCreated -Descending | Select-Object -First 1).TimeCreated.ToString('yyyy-MM-dd HH:mm') } else { '' }
        $bad = ($id -eq 1102 -and $e.Count) -or ($id -eq 4625 -and $e.Count -ge 20)
        New-OTHAuditRow ('AUD-SEC-' + $id) ("{0} (événement {1}, {2} jours)" -f $lib[$id], $id, $days) ('{0} occurrence(s){1}' -f $e.Count, $(if ($last) { " ; dernière le $last" } else { '' })) `
            $(if (-not $e.Count) { '' } else { switch ($id) { 1102 { 'L''effacement du journal est un signe classique d''intrusion : à expliquer.' } 4625 { $(if ($bad) { 'Beaucoup d''échecs : mots de passe devinés ou compte de service mal configuré.' } else { '' }) } 4732 { 'Vérifier qui a été ajouté et par qui.' } 4720 { 'Vérifier que ces comptes sont attendus.' } default { '' } } }) $(if ($bad) { 'NonCompliant' } else { 'Info' })
    }
}

# ---------------- Protection du poste ----------------
function Get-OTHAuditDefender {
    if (Test-OTHCmd 'Get-MpComputerStatus') {
        try {
            $s = Get-MpComputerStatus -ErrorAction Stop
            $b = { param($v) if ($v) { 'oui' } else { 'non' } }
            New-OTHAuditRow 'AUD-DEF' 'Microsoft Defender : service et antivirus' ('service : {0} ; antivirus : {1}' -f (& $b $s.AMServiceEnabled), (& $b $s.AntivirusEnabled)) '' $(if (-not $s.AntivirusEnabled) { 'NonCompliant' } else { 'Info' })
            New-OTHAuditRow 'AUD-DEF' 'Microsoft Defender : protection en temps réel' (& $b $s.RealTimeProtectionEnabled) 'Sur une machine OT isolée, la protection temps réel peut être remplacée par un autre dispositif : à documenter.' $(if (-not $s.RealTimeProtectionEnabled) { 'NonCompliant' } else { 'Info' })
            $age = $s.AntivirusSignatureAge
            New-OTHAuditRow 'AUD-DEF' 'Microsoft Defender : signatures' ('mises à jour le {0} (il y a {1} jour(s))' -f $(if ($s.AntivirusSignatureLastUpdated) { ([datetime]$s.AntivirusSignatureLastUpdated).ToString('yyyy-MM-dd') } else { '?' }), $age) 'Machine isolée : les signatures se mettent à jour par import hors ligne ; un retard de plusieurs semaines est à planifier.'
            return
        } catch { New-OTHAuditRow 'AUD-DEF' 'Microsoft Defender' 'indisponible' (Format-OTHSafeText $_.Exception.Message 160) 'Skipped' }
    }
    try {
        $av = @(Get-CimInstance -Namespace 'root\SecurityCenter2' -ClassName AntiVirusProduct -ErrorAction Stop)
        if (-not $av.Count) { New-OTHAuditRow 'AUD-DEF' 'Antivirus' 'aucun antivirus enregistré' 'Poste sans antivirus déclaré : prévoir une protection ou une liste blanche d''applications.' 'NonCompliant' }
        foreach ($a in $av) { New-OTHAuditRow 'AUD-DEF' ('Antivirus : ' + (Format-OTHSafeText ([string]$a.displayName) 80)) ('état brut du Centre de sécurité : 0x{0:X}' -f [int]$a.productState) }
    } catch { New-OTHAuditRow 'AUD-DEF' 'Antivirus' 'non interrogeable' 'Centre de sécurité Windows absent (serveur, ou version ancienne) : vérifier le dispositif antivirus autrement.' 'Skipped' }
}

function Get-OTHAuditBitLocker {
    if (Test-OTHCmd 'Get-BitLockerVolume') {
        try {
            $vols = @(Get-BitLockerVolume -ErrorAction Stop)
            foreach ($v in $vols) {
                # JAMAIS les protecteurs de clé (clé de récupération) : seulement l'état
                New-OTHAuditRow 'AUD-BTL' ('Volume ' + $v.MountPoint) ('état {0} ; protection {1} ; méthode {2} ; verrouillage {3}' -f $v.VolumeStatus, $v.ProtectionStatus, $v.EncryptionMethod, $v.LockStatus) 'Une machine OT isolée n''est pas toujours chiffrée (démarrage sans intervention) ; le choix doit être assumé.'
            }
            if (-not $vols.Count) { New-OTHAuditRow 'AUD-BTL' 'BitLocker' 'aucun volume' }
            return
        } catch { New-OTHAuditRow 'AUD-BTL' 'BitLocker' 'illisible' (Format-OTHSafeText $_.Exception.Message 160) 'Droits administrateur requis.' 'Skipped'; return }
    }
    try {
        $vols = @(Get-CimInstance -Namespace 'root\CIMV2\Security\MicrosoftVolumeEncryption' -ClassName Win32_EncryptableVolume -ErrorAction Stop)
        foreach ($v in $vols) { New-OTHAuditRow 'AUD-BTL' ('Volume ' + $v.DriveLetter) ('protection : {0} (0 = désactivée, 1 = active, 2 = inconnue)' -f $v.ProtectionStatus) }
    } catch { New-OTHAuditRow 'AUD-BTL' 'BitLocker' 'non disponible' 'Édition ou version de Windows sans BitLocker, ou droits administrateur absents.' 'Skipped' }
}

function Get-OTHAuditCerts {
    $limit = (Get-Date).AddDays(90); $now = Get-Date; $n = 0
    foreach ($store in @('My', 'Root', 'TrustedPublisher')) {
        $path = "Cert:\LocalMachine\$store"
        if (-not (Test-Path -LiteralPath $path)) { continue }
        # Magasin personnel : tout certificat expiré ou proche de l'expiration. Racines et éditeurs : seulement ceux expirant sous 90 jours ou expirés depuis moins d'un an
        # (les vieilles racines expirées restent dans Windows sans conséquence : les lister noierait le constat)
        $floor = if ($store -eq 'My') { [datetime]::MinValue } else { $now.AddDays(-365) }
        foreach ($c in @(Get-ChildItem -LiteralPath $path -ErrorAction SilentlyContinue | Where-Object { $_.NotAfter -lt $limit -and $_.NotAfter -gt $floor } | Sort-Object NotAfter)) {
            $n++
            $left = [int][math]::Floor(($c.NotAfter - $now).TotalDays)
            $expired = ($left -lt 0)
            New-OTHAuditRow 'AUD-CRT' ('Certificat ({0}) : {1}' -f $store, (Format-OTHSafeText ([string]$c.Subject) 90)) $(if ($expired) { 'EXPIRÉ depuis {0} jour(s) (le {1})' -f (-$left), $c.NotAfter.ToString('yyyy-MM-dd') } else { 'expire dans {0} jour(s) (le {1})' -f $left, $c.NotAfter.ToString('yyyy-MM-dd') }) ('Empreinte SHA-1 ' + $c.Thumbprint + $(if ($store -eq 'Root') { '. Une racine expirée n''est plus un point de confiance.' } else { '' })) $(if ($expired -and $store -eq 'My') { 'NonCompliant' } else { 'Info' })
        }
    }
    if (-not $n) { New-OTHAuditRow 'AUD-CRT' 'Certificats de la machine' 'aucun certificat expiré ou expirant sous 90 jours' '' 'Compliant' }
}

# ---------------- Persistance ----------------
function Get-OTHAuditTasks {
    if (-not (Test-OTHCmd 'Get-ScheduledTask')) { New-OTHAuditRow 'AUD-TSK' 'Tâches planifiées' 'planificateur non disponible' 'Get-ScheduledTask absent (Windows 8 / Server 2012 requis)' 'Skipped'; return }
    $n = 0
    foreach ($t in @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { [string]$_.TaskPath -notlike '\Microsoft\*' } | Sort-Object TaskPath, TaskName)) {
        $n++
        $exec = ((@($t.Actions) | ForEach-Object { ('{0} {1}' -f $_.Execute, $_.Arguments).Trim() }) -join ' | ')
        $trg = ((@($t.Triggers) | ForEach-Object { if ($_.CimClass) { $_.CimClass.CimClassName -replace 'MSFT_Task|Trigger', '' } } | Select-Object -Unique) -join ', ')
        New-OTHAuditRow 'AUD-TSK' ('Tâche {0}{1}' -f $t.TaskPath, $t.TaskName) ('état {0} ; déclencheur : {1} ; compte : {2} ; exécute : {3}' -f $t.State, $(if ($trg) { $trg } else { '?' }), $t.Principal.UserId, (Format-OTHSafeText $exec 140)) 'Tâche hors \Microsoft\ : vérifier l''éditeur et l''emplacement du programme.'
    }
    if (-not $n) { New-OTHAuditRow 'AUD-TSK' 'Tâches planifiées hors Microsoft' 'aucune' '' 'Compliant' }
}

function Get-OTHAuditServicesAuto {
    $svc = @(Get-CimInstance -ClassName Win32_Service -Filter "StartMode='Auto' AND State<>'Running'" -ErrorAction Stop | Sort-Object Name)
    foreach ($s in $svc) {
        New-OTHAuditRow 'AUD-SVC' ('Service : ' + (Format-OTHSafeText ([string]$s.DisplayName) 70)) ('nom {0} ; état {1} ; compte {2} ; code de sortie {3}' -f $s.Name, $s.State, (Format-OTHSafeText ([string]$s.StartName) 50), $s.ExitCode) $(if ([int]$s.ExitCode -ne 0) { 'Arrêt avec un code d''erreur : service en échec.' } else { 'Les services à démarrage différé ou déclenché s''arrêtent normalement.' })
    }
    if (-not $svc.Count) { New-OTHAuditRow 'AUD-SVC' 'Services automatiques arrêtés' 'aucun' '' 'Compliant' }
}

#endregion
#region Inventaire.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Inventaire de la machine (LECTURE SEULE) : relevé complet au format JSON « schemaVersion 1.1 », lisible par l'import
#  « Inventaires de machines » de WerbExploitation. Contrat de DONNÉES uniquement : aucun lien de code entre les deux outils.
#  Équivalent natif de Get-AppInventory.ps1 (WerbExploitation), avec les règles de WerbOTHarden en plus :
#    - JAMAIS de secret : la clé de licence Windows n'est pas relevée (seuls canal, état et 5 derniers caractères sont gardés) ;
#    - pas de nom d'utilisateur dans le fichier (collectedBy absent) ;
#    - zéro trace : rien n'est écrit sans demande explicite (-InventoryPath en CLI, « Enregistrer le rapport » dans l'interface) ;
#    - exécutables système par chemin absolu ; chaque rubrique est lue indépendamment (rubrique illisible : notée dans collectionErrors).
# ============================================================

function ConvertTo-OTHInvStr($v) {
    if ($null -eq $v) { return $null }
    $s = ([string]$v).Trim()
    if ($s.Length -eq 0) { return $null }
    $s
}

function ConvertTo-OTHInvDate($v) {
    $s = ConvertTo-OTHInvStr $v
    if ($s -and $s -match '^(\d{4})(\d{2})(\d{2})$') { return ('{0}-{1}-{2}' -f $Matches[1], $Matches[2], $Matches[3]) }
    $null
}

function Get-OTHInvIso($d) { if ($null -eq $d) { return $null }; try { ([datetime]$d).ToString('yyyy-MM-ddTHH:mm:ss') } catch { $null } }

function Get-OTHInvCim([string]$Class, [string]$Filter) {
    try { if ($Filter) { return Get-CimInstance -ClassName $Class -Filter $Filter -ErrorAction Stop }; Get-CimInstance -ClassName $Class -ErrorAction Stop } catch { $null }
}

function Get-OTHInvReg([string]$Path, [string]$Name) {
    try { (Get-ItemProperty -LiteralPath ('Registry::' + $Path) -ErrorAction Stop).$Name } catch { $null }
}

function Resolve-OTHInvSid([string]$Sid) {
    try { (New-Object System.Security.Principal.SecurityIdentifier($Sid)).Translate([System.Security.Principal.NTAccount]).Value } catch { $Sid }
}

# Relevé complet : retourne le rapport (hashtable ordonnée) prêt pour ConvertTo-Json
function Get-OTHInventory {
    param([switch]$IncludeAppx, [switch]$IncludeSystemComponents, [switch]$NoNetwork, [switch]$NoAccounts, [switch]$NoHardening)
    $errs = New-Object System.Collections.ArrayList
    $addErr = { param($section, $e) [void]$errs.Add([ordered]@{ section = $section; message = ([string]$e).Trim() }) }
    $is64 = [Environment]::Is64BitOperatingSystem
    $osArch = $(if ($is64) { 'x64' } else { 'x86' })
    $isAdmin = Test-OTHAdmin

    # ---------------- applications (registre Uninstall ; Win32_Product volontairement ignoré : lent et déclenche des réparations MSI) ----------------
    $uninstall = 'Microsoft\Windows\CurrentVersion\Uninstall'
    $sources = @(@{ Path = "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\$uninstall"; Scope = 'machine'; Arch = $osArch; User = $null })
    if ($is64) { $sources += @{ Path = "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\$uninstall"; Scope = 'machine'; Arch = 'x86'; User = $null } }
    foreach ($h in @(Get-ChildItem -Path 'Registry::HKEY_USERS' -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-[\d-]+$' })) {
        $sources += @{ Path = "Registry::HKEY_USERS\$($h.PSChildName)\SOFTWARE\$uninstall"; Scope = 'user'; Arch = $null; User = (Resolve-OTHInvSid $h.PSChildName) }
    }
    $apps = New-Object System.Collections.ArrayList; $seen = @{}
    foreach ($src in $sources) {
        if (-not (Test-Path -LiteralPath $src.Path)) { continue }
        foreach ($key in @(Get-ChildItem -LiteralPath $src.Path -ErrorAction SilentlyContinue)) {
            $p = $null; try { $p = Get-ItemProperty -LiteralPath $key.PSPath -ErrorAction Stop } catch { continue }
            $name = ConvertTo-OTHInvStr $p.DisplayName
            if (-not $name) { continue }
            if (-not $IncludeSystemComponents) {
                if ($p.SystemComponent -eq 1) { continue }
                if (ConvertTo-OTHInvStr $p.ParentKeyName) { continue }
                if ($p.ReleaseType -match 'Update|Hotfix') { continue }
            }
            $version = ConvertTo-OTHInvStr $p.DisplayVersion
            $dk = '{0}|{1}|{2}|{3}|{4}' -f $name, $version, $src.Arch, $src.Scope, $src.User
            if ($seen.ContainsKey($dk)) { continue }; $seen[$dk] = $true
            [void]$apps.Add([ordered]@{ name = $name; version = $version; publisher = ConvertTo-OTHInvStr $p.Publisher; installDate = ConvertTo-OTHInvDate $p.InstallDate
                installLocation = ConvertTo-OTHInvStr $p.InstallLocation; architecture = $src.Arch; scope = $src.Scope; user = $src.User; source = 'registry' })
        }
    }
    if ($IncludeAppx) {
        try {
            foreach ($pkg in @(Get-AppxPackage -AllUsers -ErrorAction Stop | Where-Object { -not $_.IsFramework })) {
                [void]$apps.Add([ordered]@{ name = $pkg.Name; version = [string]$pkg.Version; publisher = ConvertTo-OTHInvStr $pkg.Publisher; installDate = $null
                    installLocation = ConvertTo-OTHInvStr $pkg.InstallLocation; architecture = ([string]$pkg.Architecture).ToLower(); scope = 'machine'; user = $null; source = 'appx' })
            }
        } catch { & $addErr 'applications Store (Appx)' $_.Exception.Message }
    }
    $sortedApps = @($apps | Sort-Object -Property @{ Expression = { $_.name } }, @{ Expression = { $_.version } })

    # ---------------- machine ----------------
    $os = Get-OTHInvCim 'Win32_OperatingSystem'; $cs = Get-OTHInvCim 'Win32_ComputerSystem'; $bios = Get-OTHInvCim 'Win32_BIOS'
    $network = @()
    foreach ($nic in @(Get-OTHInvCim 'Win32_NetworkAdapterConfiguration' 'IPEnabled = TRUE')) {
        if ($null -eq $nic) { continue }
        $ips = @($nic.IPAddress); $masks = @($nic.IPSubnet); $v4 = @(); $m4 = @()
        for ($i = 0; $i -lt $ips.Count; $i++) { if ($ips[$i] -match '^\d{1,3}(\.\d{1,3}){3}$') { $v4 += $ips[$i]; $m4 += $(if ($i -lt $masks.Count) { $masks[$i] } else { $null }) } }
        $network += [ordered]@{ description = ConvertTo-OTHInvStr $nic.Description; mac = ConvertTo-OTHInvStr $nic.MACAddress; ipv4 = @($v4); masks = @($m4)
            gateways = @($nic.DefaultIPGateway | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }); dns = @($nic.DNSServerSearchOrder | Where-Object { $_ }); dhcp = [bool]$nic.DHCPEnabled }
    }
    # Licence : JAMAIS la clé (secret). Canal, état d'activation et 5 derniers caractères seulement.
    $licenseStatus = @{ 0 = 'non licencie'; 1 = 'active'; 2 = 'periode de grace initiale'; 3 = 'periode de grace supplementaire'; 4 = 'periode de grace (non authentique)'; 5 = 'notification'; 6 = 'periode de grace etendue' }
    $slp = @(Get-OTHInvCim 'SoftwareLicensingProduct' "ApplicationId = '55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" | Where-Object { $_ }) | Select-Object -First 1
    $license = $null
    if ($slp) { $license = [ordered]@{ partialProductKey = ConvertTo-OTHInvStr $slp.PartialProductKey; channel = ConvertTo-OTHInvStr $slp.ProductKeyChannel; licenseStatus = $licenseStatus[[int]$slp.LicenseStatus]; name = ConvertTo-OTHInvStr $slp.Name; description = ConvertTo-OTHInvStr $slp.Description } }
    $machine = [ordered]@{
        hostname = $env:COMPUTERNAME; domain = $(if ($cs) { ConvertTo-OTHInvStr $cs.Domain }); manufacturer = $(if ($cs) { ConvertTo-OTHInvStr $cs.Manufacturer }); model = $(if ($cs) { ConvertTo-OTHInvStr $cs.Model })
        serialNumber = $(if ($bios) { ConvertTo-OTHInvStr $bios.SerialNumber })
        os = [ordered]@{ name = $(if ($os) { ConvertTo-OTHInvStr $os.Caption }); version = $(if ($os) { ConvertTo-OTHInvStr $os.Version }); build = $(if ($os) { ConvertTo-OTHInvStr $os.BuildNumber }); architecture = $osArch
            installDate = $(if ($os -and $os.InstallDate) { $os.InstallDate.ToString('yyyy-MM-dd') }) }
        network = @($network); license = $license }

    # ---------------- matériel ----------------
    $hardware = $null
    try {
        $cpus = @(Get-OTHInvCim 'Win32_Processor' | Where-Object { $_ }); $disks = @(Get-OTHInvCim 'Win32_LogicalDisk' 'DriveType = 3' | Where-Object { $_ })
        $hardware = [ordered]@{ cpu = $(if ($cpus) { ConvertTo-OTHInvStr $cpus[0].Name }); sockets = $cpus.Count
            cores = [int](($cpus | Measure-Object -Property NumberOfCores -Sum).Sum); threads = [int](($cpus | Measure-Object -Property NumberOfLogicalProcessors -Sum).Sum)
            ramGB = $(if ($cs -and $cs.TotalPhysicalMemory) { [math]::Round($cs.TotalPhysicalMemory / 1GB, 1) })
            disks = @($disks | ForEach-Object { [ordered]@{ name = $_.DeviceID; sizeGB = [math]::Round($_.Size / 1GB, 1); freeGB = [math]::Round($_.FreeSpace / 1GB, 1); fileSystem = $_.FileSystem } })
            bios = [ordered]@{ vendor = $(if ($bios) { ConvertTo-OTHInvStr $bios.Manufacturer }); version = $(if ($bios) { ConvertTo-OTHInvStr $bios.SMBIOSBIOSVersion }); date = $(if ($bios -and $bios.ReleaseDate) { $bios.ReleaseDate.ToString('yyyy-MM-dd') }) } }
    } catch { & $addErr 'materiel' $_.Exception.Message }

    # ---------------- réseau : routes et ports en écoute ----------------
    $routes = $null; $ports = $null
    if (-not $NoNetwork) {
        try {
            $routes = @(Get-NetRoute -AddressFamily IPv4 -ErrorAction Stop | Where-Object { $_.NextHop -ne '0.0.0.0' } | ForEach-Object {
                [ordered]@{ destination = $_.DestinationPrefix; nextHop = $_.NextHop; interface = $_.InterfaceAlias; metric = [int]$_.RouteMetric + [int]$_.InterfaceMetric; protocol = [string]$_.Protocol
                    persistent = ($_.Store -eq 'PersistentStore' -or [string]$_.Protocol -eq 'NetMgmt') } })
        } catch {
            try {
                $routes = @(Get-CimInstance -ClassName Win32_IP4RouteTable -ErrorAction Stop | Where-Object { $_.NextHop -ne '0.0.0.0' } | ForEach-Object {
                    [ordered]@{ destination = ('{0}/{1}' -f $_.Destination, $_.Mask); nextHop = $_.NextHop; interface = [string]$_.InterfaceIndex; metric = [int]$_.Metric1; protocol = [string]$_.Protocol; persistent = $null } })
            } catch { & $addErr 'routes' $_.Exception.Message }
        }
        try {
            $procs = @{}; Get-Process -ErrorAction SilentlyContinue | ForEach-Object { $procs[[int]$_.Id] = $_.ProcessName }
            $vus = @{}; $pl = New-Object System.Collections.ArrayList
            foreach ($c in @(Get-NetTCPConnection -State Listen -ErrorAction Stop)) {
                $k = 'tcp|' + $c.LocalAddress + '|' + $c.LocalPort; if ($vus.ContainsKey($k)) { continue }; $vus[$k] = $true
                [void]$pl.Add([ordered]@{ protocol = 'tcp'; address = $c.LocalAddress; port = [int]$c.LocalPort; process = $procs[[int]$c.OwningProcess] })
            }
            foreach ($c in @(Get-NetUDPEndpoint -ErrorAction Stop)) {
                if ([int]$c.LocalPort -ge 49152) { continue }      # ports UDP éphémères (clients) ignorés
                $k = 'udp|' + $c.LocalAddress + '|' + $c.LocalPort; if ($vus.ContainsKey($k)) { continue }; $vus[$k] = $true
                [void]$pl.Add([ordered]@{ protocol = 'udp'; address = $c.LocalAddress; port = [int]$c.LocalPort; process = $procs[[int]$c.OwningProcess] })
            }
            $ports = @($pl | Sort-Object -Property @{ Expression = { $_.protocol } }, @{ Expression = { $_.port } })
        } catch { & $addErr 'ports' $_.Exception.Message }
    }

    # ---------------- heure (client NTP) ----------------
    $time = $null
    try {
        $p = 'HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
        $svc = Get-Service -Name W32Time -ErrorAction SilentlyContinue
        $source = $null; $statusText = @()
        try {
            $o = @(Invoke-OTHNative 'w32tm.exe' @('/query', '/source'))
            if ($o.Count) { $source = ConvertTo-OTHInvStr $o[0] }
            $o = @(Invoke-OTHNative 'w32tm.exe' @('/query', '/status'))
            $statusText = @($o | Where-Object { $_ -and $_.Trim() } | Select-Object -First 15 | ForEach-Object { Format-OTHSafeText $_.Trim() 200 })
        } catch { & $addErr 'heure (w32tm illisible sans droits administrateur)' $_.Exception.Message }
        $time = [ordered]@{ service = 'W32Time'; serviceState = $(if ($svc) { [string]$svc.Status }); startType = $(if ($svc) { [string]$svc.StartType })
            type = ConvertTo-OTHInvStr (Get-OTHInvReg $p 'Type')
            servers = @((ConvertTo-OTHInvStr (Get-OTHInvReg $p 'NtpServer')) -split '\s+' | Where-Object { $_ } | ForEach-Object { ($_ -split ',')[0] })
            source = $source; synchronized = $null; statusText = $statusText; timeZone = $(try { (Get-TimeZone -ErrorAction Stop).Id } catch { $null }) }
    } catch { & $addErr 'heure' $_.Exception.Message }

    # ---------------- correctifs ----------------
    $updates = $null
    try {
        $hf = @(Get-CimInstance -ClassName Win32_QuickFixEngineering -ErrorAction Stop | ForEach-Object {
            $d = $null; try { if ($_.InstalledOn) { $d = ([datetime]$_.InstalledOn).ToString('yyyy-MM-dd') } } catch { }
            [ordered]@{ id = ConvertTo-OTHInvStr $_.HotFixID; description = ConvertTo-OTHInvStr $_.Description; installedOn = $d } })
        $last = ($hf | Where-Object { $_.installedOn } | Sort-Object -Property @{ Expression = { $_.installedOn } } | Select-Object -Last 1)
        $updates = [ordered]@{ lastInstalled = $(if ($last) { $last.installedOn }); hotfixes = @($hf | Sort-Object -Property @{ Expression = { $_.installedOn } } -Descending) }
    } catch { & $addErr 'correctifs' $_.Exception.Message }

    # ---------------- comptes locaux et administrateurs (jamais de mot de passe ni de condensat) ----------------
    $accounts = $null
    if (-not $NoAccounts) {
        try {
            $admins = @()
            try {
                $sid = New-Object System.Security.Principal.SecurityIdentifier 'S-1-5-32-544'
                $gname = $sid.Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
                $g = [ADSI]("WinNT://$env:COMPUTERNAME/$gname,group")
                foreach ($m in @($g.psbase.Invoke('Members'))) {
                    $t = $m.GetType(); $ap = [string]$t.InvokeMember('AdsPath', 'GetProperty', $null, $m, $null)
                    $admins += [ordered]@{ name = [string]$t.InvokeMember('Name', 'GetProperty', $null, $m, $null); type = [string]$t.InvokeMember('Class', 'GetProperty', $null, $m, $null)
                        source = $(if ($ap -match ('/' + [regex]::Escape($env:COMPUTERNAME) + '/[^/]+$')) { 'Local' } else { 'ActiveDirectory' }) }
                }
            } catch { & $addErr 'administrateurs' $_.Exception.Message }
            $users = @()
            if (Test-OTHCmd 'Get-LocalUser') {
                try { $users = @(Get-LocalUser -ErrorAction Stop | ForEach-Object {
                    [ordered]@{ name = $_.Name; enabled = [bool]$_.Enabled; description = ConvertTo-OTHInvStr $_.Description; lastLogon = Get-OTHInvIso $_.LastLogon; passwordLastSet = Get-OTHInvIso $_.PasswordLastSet
                        passwordNeverExpires = ($null -eq $_.PasswordExpires); passwordRequired = [bool]$_.PasswordRequired; sid = [string]$_.SID } }) } catch { $users = @() }
            }
            if (-not $users.Count) { $users = @(Get-CimInstance -ClassName Win32_UserAccount -Filter 'LocalAccount = TRUE' -ErrorAction Stop | ForEach-Object {
                [ordered]@{ name = $_.Name; enabled = -not $_.Disabled; description = ConvertTo-OTHInvStr $_.Description; lastLogon = $null; passwordLastSet = $null
                    passwordNeverExpires = -not $_.PasswordExpires; passwordRequired = [bool]$_.PasswordRequired; sid = [string]$_.SID } }) }
            $accounts = [ordered]@{ users = $users; administrators = $admins }
        } catch { & $addErr 'comptes' $_.Exception.Message }
    }

    # ---------------- certificats de la machine (magasin Personnel ; la clé privée n'est jamais lue) ----------------
    $certificates = $null
    try {
        $certificates = @(Get-ChildItem -Path Cert:\LocalMachine\My -ErrorAction Stop | ForEach-Object {
            [ordered]@{ subject = $_.Subject; issuer = $_.Issuer; friendlyName = ConvertTo-OTHInvStr $_.FriendlyName; notBefore = $_.NotBefore.ToString('yyyy-MM-dd'); notAfter = $_.NotAfter.ToString('yyyy-MM-dd')
                thumbprint = $_.Thumbprint; hasPrivateKey = [bool]$_.HasPrivateKey; selfSigned = ($_.Subject -eq $_.Issuer) } })
    } catch { & $addErr 'certificats' $_.Exception.Message }

    # ---------------- points de durcissement ----------------
    $hardening = $null
    if (-not $NoHardening) {
        $h = [ordered]@{}
        try { $h.firewall = @(Get-NetFirewallProfile -ErrorAction Stop | ForEach-Object { [ordered]@{ profile = [string]$_.Name; enabled = [bool]$_.Enabled } }) }
        catch { try { $fw = Get-OTHFwPolicy; $h.firewall = @('Domain', 'Private', 'Public' | ForEach-Object { [ordered]@{ profile = $_; enabled = [bool](Get-OTHFwProp $fw 'FirewallEnabled' $script:FwBit[$_]) } }) } catch { & $addErr 'pare-feu' $_.Exception.Message } }
        try {
            $mp = Get-MpComputerStatus -ErrorAction Stop
            $h.antivirus = [ordered]@{ product = 'Microsoft Defender'; enabled = [bool]$mp.AntivirusEnabled; realTime = [bool]$mp.RealTimeProtectionEnabled; signaturesUpdated = Get-OTHInvIso $mp.AntivirusSignatureLastUpdated }
        } catch {
            try { $av = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop); $h.antivirus = [ordered]@{ product = (($av | ForEach-Object { $_.displayName }) -join ', '); enabled = $null; realTime = $null; signaturesUpdated = $null } }
            catch { & $addErr 'antivirus' $_.Exception.Message }
        }
        try { $h.bitlocker = @(Get-BitLockerVolume -ErrorAction Stop | ForEach-Object { [ordered]@{ volume = [string]$_.MountPoint; protection = [string]$_.ProtectionStatus; status = [string]$_.VolumeStatus } }) } catch { & $addErr 'BitLocker' $_.Exception.Message }
        $smb1 = $null
        try { $smb1 = [bool](Get-SmbServerConfiguration -ErrorAction Stop).EnableSMB1Protocol } catch { $v = Get-OTHInvReg 'HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters' 'SMB1'; if ($null -ne $v) { $smb1 = ([int]$v -ne 0) } }
        $h.smb1 = $smb1
        $deny = Get-OTHInvReg 'HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Terminal Server' 'fDenyTSConnections'
        $nla = Get-OTHInvReg 'HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' 'UserAuthentication'
        $h.rdp = [ordered]@{ enabled = $(if ($null -ne $deny) { [int]$deny -eq 0 }); nla = $(if ($null -ne $nla) { [int]$nla -eq 1 }) }
        $lua = Get-OTHInvReg 'HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' 'EnableLUA'
        $h.uac = $(if ($null -ne $lua) { [int]$lua -eq 1 })
        $ar = Get-OTHInvReg 'HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' 'NoDriveTypeAutoRun'
        $h.autorunDisabled = $(if ($null -ne $ar) { ([int]$ar -band 0xFF) -eq 0xFF })
        try { $h.shares = @(Get-CimInstance -ClassName Win32_Share -ErrorAction Stop | Where-Object { $_.Type -eq 0 } | ForEach-Object { [ordered]@{ name = $_.Name; path = $_.Path } }) } catch { & $addErr 'partages' $_.Exception.Message }
        try { $h.scheduledTasks = @(Get-ScheduledTask -ErrorAction Stop | Where-Object { $_.TaskPath -notlike '\Microsoft\*' -and $_.State -ne 'Disabled' } | ForEach-Object {
            [ordered]@{ name = $_.TaskName; path = $_.TaskPath; author = ConvertTo-OTHInvStr $_.Author; state = [string]$_.State; runAs = ConvertTo-OTHInvStr $_.Principal.UserId
                actions = ((@($_.Actions) | ForEach-Object { ('{0} {1}' -f $_.Execute, $_.Arguments).Trim() }) -join ' | ') } }) } catch { & $addErr 'taches planifiees' $_.Exception.Message }
        $hardening = $h
    }

    [ordered]@{
        schemaVersion = '1.1'; generator = ('WerbOTHarden ' + $script:OTH.Version); collectedAt = (Get-Date).ToString('yyyy-MM-ddTHH:mm:sszzz')
        machine = $machine; collectedAsAdmin = $isAdmin; hardware = $hardware
        lastBoot = $(if ($os -and $os.LastBootUpTime) { Get-OTHInvIso $os.LastBootUpTime })
        routes = $routes; listeningPorts = $ports; time = $time; updates = $updates; accounts = $accounts; certificates = $certificates; hardening = $hardening
        collectionErrors = @($errs); applicationCount = $sortedApps.Count; applications = $sortedApps }
}

# Écriture du JSON (UTF-8 SANS BOM : JSON.parse refuse le BOM). Chemin : fichier .json ou dossier existant (nom <MACHINE>_<date>.json).
function Export-OTHInventoryJson {
    param($Report, [string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path.Length -gt 240 -or $Path -match '[<>"|?*\x00-\x1f]') { throw "Chemin d'inventaire invalide : $Path" }
    $file = $Path
    if (Test-Path -LiteralPath $Path -PathType Container) { $file = Join-Path $Path ('{0}_{1}.json' -f $env:COMPUTERNAME, (Get-Date).ToString('yyyyMMdd-HHmmss')) }
    elseif ($file -notmatch '\.json$') { throw "Le fichier d'inventaire doit se terminer par .json : $Path" }
    $dir = Split-Path -Parent $file
    if ($dir -and -not (Test-Path -LiteralPath $dir -PathType Container)) { throw "Dossier introuvable : $dir" }
    [System.IO.File]::WriteAllText($file, ($Report | ConvertTo-Json -Depth 8), (New-Object System.Text.UTF8Encoding($false)))
    $file
}

# ---------------- Diagnostic : synthèse lisible (le relevé complet est conservé pour l'export JSON) ----------------
function Get-OTHAuditInventory {
    $o = @{}; if ($script:OTH.InventoryOpts) { $o = $script:OTH.InventoryOpts }
    $r = Get-OTHInventory @o
    $script:OTH.LastInventory = $r
    $m = $r.machine
    New-OTHAuditRow 'INV-MACHINE' ('Machine : ' + $m.hostname) ('{0} {1} ; domaine {2} ; n° de série {3}' -f $m.manufacturer, $m.model, $m.domain, $m.serialNumber) 'Relevé en lecture seule : rien n''est modifié, rien n''est écrit tant que vous n''enregistrez pas.'
    New-OTHAuditRow 'INV-OS' 'Système' ('{0} ; version {1} (build {2}) ; {3} ; installé le {4}' -f $m.os.name, $m.os.version, $m.os.build, $m.os.architecture, $m.os.installDate)
    if ($r.hardware) { New-OTHAuditRow 'INV-HW' 'Matériel' ('{0} ; {1} cœur(s) ; RAM {2} Go ; {3} disque(s) ; BIOS {4}' -f $r.hardware.cpu, $r.hardware.cores, $r.hardware.ramGB, @($r.hardware.disks).Count, $r.hardware.bios.version) }
    foreach ($n in @($m.network)) { New-OTHAuditRow 'INV-NET' ('Carte : ' + (Format-OTHSafeText ([string]$n.description) 60)) ('IPv4 {0} ; masque {1} ; passerelle {2} ; DNS {3} ; {4}' -f (@($n.ipv4) -join ', '), (@($n.masks) -join ', '), (@($n.gateways) -join ', '), (@($n.dns) -join ', '), $(if ($n.dhcp) { 'DHCP' } else { 'statique' })) }
    if ($null -ne $r.listeningPorts) { New-OTHAuditRow 'INV-PORTS' 'Ports en écoute' ('{0} port(s) tcp / udp' -f @($r.listeningPorts).Count) }
    if ($r.updates) { New-OTHAuditRow 'INV-UPD' 'Correctifs' ('{0} correctif(s) ; dernier installé le {1}' -f @($r.updates.hotfixes).Count, $r.updates.lastInstalled) }
    if ($r.accounts) { New-OTHAuditRow 'INV-ACC' 'Comptes' ('{0} compte(s) local(aux) ; {1} administrateur(s)' -f @($r.accounts.users).Count, @($r.accounts.administrators).Count) }
    if ($null -ne $r.certificates) { New-OTHAuditRow 'INV-CRT' 'Certificats (magasin de la machine)' ('{0} certificat(s)' -f @($r.certificates).Count) }
    if ($r.hardening) {
        $h = $r.hardening
        New-OTHAuditRow 'INV-HARD' 'Points de durcissement relevés' ('SMBv1 : {0} ; RDP : {1} (NLA : {2}) ; UAC : {3} ; exécution automatique désactivée : {4} ; partages : {5} ; tâches hors Microsoft : {6}' -f $(if ($null -eq $h.smb1) { '?' } elseif ($h.smb1) { 'ACTIVÉ' } else { 'désactivé' }), $(if ($null -eq $h.rdp.enabled) { '?' } elseif ($h.rdp.enabled) { 'activé' } else { 'désactivé' }), $(if ($null -eq $h.rdp.nla) { '?' } elseif ($h.rdp.nla) { 'oui' } else { 'NON' }), $(if ($null -eq $h.uac) { '?' } elseif ($h.uac) { 'oui' } else { 'NON' }), $(if ($null -eq $h.autorunDisabled) { '?' } elseif ($h.autorunDisabled) { 'oui' } else { 'non' }), @($h.shares).Count, @($h.scheduledTasks).Count) 'Pour les évaluer : famille VOIR et politiques de durcissement.'
    }
    foreach ($e in @($r.collectionErrors)) { New-OTHAuditRow 'INV-ERR' ('Rubrique non lue : ' + $e.section) (Format-OTHSafeText ([string]$e.message) 160) 'Droits administrateur requis, ou rubrique absente de cette version de Windows.' 'Skipped' }
    New-OTHAuditRow 'INV-APPS-N' 'Applications installées' ('{0} application(s) relevée(s)' -f $r.applicationCount) 'Enregistrez le relevé (JSON) pour l''importer dans WerbExploitation (Inventaires de machines).'
    foreach ($a in @($r.applications | Select-Object -First 120)) { New-OTHAuditRow 'INV-APP' (Format-OTHSafeText ([string]$a.name) 80) ('{0} ; {1}' -f $a.version, $a.publisher) }
}

#endregion
#region Explain.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  « Comprendre » : explique l'action sélectionnée SANS l'exécuter.
#    - nature (lecture seule / trafic réseau / modification), commandes réellement utilisées,
#      commande équivalente à taper soi-même, trame envoyée (octets annotés), ce qui serait modifié.
#  LECTURE SEULE : aucune écriture, aucun trafic réseau, aucun effet de bord. Les trames sont produites par
#  les MÊMES fonctions que les tests (New-OTHModbusRequest...) : l'explication ne peut pas se désynchroniser du code.
# ============================================================

function ConvertTo-OTHHex([byte[]]$b) { (@($b | ForEach-Object { '{0:X2}' -f $_ }) -join ' ') }

# Valeur d'un paramètre pour l'affichage : assainie, ou repère si absente
function Get-OTHExplainVal($P, [string]$Name, [string]$Placeholder) {
    $v = if ($P) { [string]$P[$Name] } else { '' }
    if ([string]::IsNullOrWhiteSpace($v)) { return $Placeholder }
    Format-OTHSafeText $v.Trim() 80
}

# Table : clé de menu -> description. Cmds = ce que l'outil exécute ; Equiv = à taper soi-même ; Frame = trame annotée.
function Get-OTHExplainTable([hashtable]$P) {
    $t = Get-OTHExplainVal $P 'Target' '<CIBLE>'
    $port = Get-OTHExplainVal $P 'Port' ''
    $cnt = Get-OTHExplainVal $P 'Count' '4'
    $dns = Get-OTHExplainVal $P 'DnsServer' ''
    $ifc = Get-OTHExplainVal $P 'Iface' ''
    $exe = Get-OTHExplainVal $P 'Exe' '<PROGRAMME>'
    $exn = Get-OTHExplainVal $P 'ExeName' '<NOM_ENTREE>'
    $exa = Get-OTHExplainVal $P 'ExeArgs' ''
    $fwp = Get-OTHExplainVal $P 'FwProfile' '<PROFIL>'
    $fwn = Get-OTHExplainVal $P 'RuleName' '<NOM_REGLE>'
    $L = [ordered]@{}

    # ---------- Diagnostic réseau (local) ----------
    $L['net-ipcfg'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @("Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=TRUE'   # adresses, masques, passerelles, DHCP, DNS, MAC (WMI, local)", 'Get-CimInstance Win32_NetworkAdapter   # noms des cartes')
        Equiv = @('Get-NetIPConfiguration -Detailed', 'ipconfig /all') }
    $L['net-ifstat'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('[System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()   # état, débit', '$interface.GetIPv4Statistics()   # octets, paquets, erreurs, rejets')
        Equiv = @('Get-NetAdapterStatistics | Format-List') }
    $L['net-conn'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-NetTCPConnection -State Established', 'Get-Process   # nom du processus propriétaire', 'repli Windows 7 : IPGlobalProperties.GetActiveTcpConnections() + netstat.exe -ano -p tcp')
        Equiv = @('Get-NetTCPConnection -State Established', 'netstat -ano') }
    $L['net-listen'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-NetTCPConnection -State Listen', 'Get-Process   # nom du processus propriétaire', 'repli Windows 7 : IPGlobalProperties.GetActiveTcpListeners() + netstat.exe -ano -p tcp')
        Equiv = @('Get-NetTCPConnection -State Listen | Sort-Object LocalPort', 'netstat -ano | findstr LISTENING') }
    $L['net-arp'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-NetNeighbor -AddressFamily IPv4', 'repli : arp.exe -a'); Equiv = @('Get-NetNeighbor -AddressFamily IPv4', 'arp -a') }
    $L['net-route'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-CimInstance Win32_IP4RouteTable   # routes IPv4 (WMI, local)'); Equiv = @('Get-NetRoute -AddressFamily IPv4', 'route print') }
    $L['net-dnscache'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-DnsClientCache   # cache du client DNS (Windows 8 / Server 2012+)'); Equiv = @('Get-DnsClientCache', 'ipconfig /displaydns') }
    $L['net-proxy'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('netsh.exe winhttp show proxy   # chemin absolu System32'); Equiv = @('netsh winhttp show proxy') }
    $L['net-profile'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-NetConnectionProfile   # Public / Privé / Domaine'); Equiv = @('Get-NetConnectionProfile') }
    $L['net-time'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('w32tm.exe /query /status   # interroge le service local W32Time ; aucune requête n''est envoyée au serveur'); Equiv = @('w32tm /query /status') }

    # ---------- Tests réseau ----------
    $L['net-ping'] = @{ Nature = 'net'; Guide = '03-tests-reseau'
        Cmds = @("[System.Net.NetworkInformation.Ping]::Send('$t', 2000)   # x $cnt, délai 2 s chacun"); Equiv = @("Test-Connection -ComputerName $t -Count $cnt", "ping -n $cnt $t")
        Note = 'ICMP : quelques paquets vers la cible saisie. Aucune cible par défaut.' }
    $L['net-port'] = @{ Nature = 'net'; Guide = '03-tests-reseau'
        Cmds = @("System.Net.Sockets.TcpClient.BeginConnect('$t', $(if ($port) { $port } else { '<PORT>' }))   # délai 3 s, la connexion est fermée aussitôt"); Equiv = @("Test-NetConnection -ComputerName $t -Port $(if ($port) { $port } else { '<PORT>' })")
        Note = 'Une connexion TCP ouverte puis fermée, sans rien envoyer.' }
    $L['net-trace'] = @{ Nature = 'net'; Guide = '03-tests-reseau'
        Cmds = @("tracert.exe -d -h 30 -w 1000 $t   # chemin absolu System32, sans résolution de noms, 30 sauts maximum"); Equiv = @("tracert -d $t", "Test-NetConnection -ComputerName $t -TraceRoute")
        Note = 'Peut durer 1 à 2 minutes.' }
    $L['net-resolve'] = @{ Nature = 'net'; Guide = '03-tests-reseau'
        Cmds = @("Resolve-DnsName -Name $t $(if ($dns) { "-Server $dns " })-DnsOnly   # requête DNS uniquement (ni LLMNR ni NetBIOS)", 'repli Windows 7 : nslookup.exe'); Equiv = @("Resolve-DnsName $t $(if ($dns) { "-Server $dns" })", "nslookup $t $dns") }
    $L['net-link'] = @{ Nature = 'net'; Guide = '07-valider-une-liaison'
        Cmds = @('Lit le profil de liaisons (JSON validé par schéma : champ inconnu, doublon ou port invalide = refus du fichier entier)', 'Pour chaque liaison : un des contrôles ci-dessous (tcp, ping, modbus, s7, enip, opcua, iec104, ntp, http, tls, banner), 3 s maximum', 'Compare le constaté (ouvert / fermé / filtré / protocole non reconnu) à l''attendu : Conforme / Non conforme')
        Equiv = @('Aucune commande unique : c''est l''enchaînement des tests de port et de protocole listés dans les sections « Tests réseau » et « Protocoles ».')
        Note = 'Au plus 64 liaisons. Le fichier est une DONNÉE : il n''est jamais exécuté.' }

    # ---------- Protocoles industriels : trames lues dans les constructeurs réels ----------
    $pt = { param($d) if ($port) { $port } else { $d } }
    $L['net-modbus'] = @{ Nature = 'net'; Guide = '04-protocoles-industriels'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 502), envoi d'UNE requête, lecture de la réponse (délai 3 s)")
        Frame = @(
            ('Requête envoyée : ' + (ConvertTo-OTHHex (New-OTHModbusRequest)))
            '  00 01       identifiant de transaction (recopié dans la réponse)'
            '  00 00       identifiant de protocole : 0 = Modbus'
            '  00 05       longueur : 5 octets suivent'
            '  01          adresse de l''unité (esclave)'
            '  2B          fonction 43 (0x2B) : « Encapsulated Interface Transport »'
            '  0E          type MEI 14 : « Read Device Identification » (lire l''identité de l''équipement)'
            '  01 00       code de lecture 01 = identité de base ; objet de départ 00'
            ''
            ('Repli si l''équipement ignore la fonction 0x2B : ' + (ConvertTo-OTHHex (New-OTHModbusReadRequest)))
            '  fonction 03 = lecture de 1 registre de maintien à l''adresse 0 (LECTURE SEULE)'
            ''
            'Jamais envoyées : fonctions d''écriture 05, 06, 15 (0x0F), 16 (0x10) ni aucun changement d''état.')
        Equiv = @('Aucune commande Windows native ; avec un client Modbus : lecture de l''identité (FC 43/14) ou d''un registre (FC 03).') }
    $L['net-s7'] = @{ Nature = 'net'; Guide = '04-protocoles-industriels'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 102), envoi d'UNE demande de connexion ISO-TSAP, lecture de la réponse")
        Frame = @(
            ('Requête envoyée : ' + (ConvertTo-OTHHex (New-OTHS7Request)))
            '  03 00 00 16     en-tête TPKT : version 3, longueur totale 22 octets'
            '  11 E0 ...       COTP : longueur 17, type E0 = « Connection Request »'
            '  C1 02 01 00     paramètre : TSAP source'
            '  C2 02 01 02     paramètre : TSAP destination'
            '  C0 01 0A        paramètre : taille maximale de TPDU'
            ''
            'Réponse attendue : type D0 = « Connection Confirm » → un service S7 / ISO-TSAP répond.'
            'Aucune communication S7 n''est ouverte : aucune lecture ni écriture de données automate.') }
    $L['net-enip'] = @{ Nature = 'net'; Guide = '04-protocoles-industriels'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 44818), envoi d'UNE commande d'encapsulation, lecture de la réponse")
        Frame = @(
            ('Requête envoyée : ' + (ConvertTo-OTHHex (New-OTHEnipRequest)))
            '  63 00           commande 0x0063 : « List Identity » (demander l''identité)'
            '  00 00           longueur des données : 0'
            '  00 00 00 00     identifiant de session : 0 (aucune session ouverte)'
            '  00 00 00 00     statut'
            '  00 x 8          contexte de l''expéditeur'
            '  00 00 00 00     options'
            ''
            'La réponse donne : fabricant, type, code produit, révision, numéro de série, nom. Lecture seule.') }
    $L['net-opcua'] = @{ Nature = 'net'; Guide = '04-protocoles-industriels'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 4840), envoi d'UN message Hello, lecture de l'Acknowledge")
        Frame = @(
            ('Requête envoyée : ' + (ConvertTo-OTHHex (New-OTHOpcUaHello ('opc.tcp://{0}:{1}' -f $(if ($t -eq '<CIBLE>') { 'cible' } else { $t }), (& $pt 4840)))))
            '  48 45 4C 46     « HELF » : message Hello, fragment final'
            '  .. .. .. ..     taille totale du message (4 octets, little-endian)'
            '  00 00 00 00     version du protocole : 0'
            '  00 00 01 00 x2  tailles des tampons de réception et d''envoi : 65536'
            '  00 00 00 00 x2  taille maximale de message et nombre maximal de fragments : sans limite'
            '  ..              adresse du point de terminaison : opc.tcp://<cible>:<port>'
            ''
            'Réponse attendue : « ACKF » (Acknowledge). Aucune session ni canal sécurisé n''est ouvert.') }
    $L['net-iec104'] = @{ Nature = 'net'; Guide = '04-protocoles-industriels'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 2404), envoi d'UNE trame de test, lecture de la réponse")
        Frame = @(
            ('Requête envoyée : ' + (ConvertTo-OTHHex (New-OTHIec104Test)))
            '  68              octet de démarrage IEC 104'
            '  04              longueur : 4 octets suivent'
            '  43              trame de format U : TESTFR act (test de liaison)'
            '  00 00 00        champs de contrôle inutilisés'
            ''
            'Réponse attendue : TESTFR con (83 ...). Aucun STARTDT : aucun transfert de données n''est démarré.') }

    # ---------- Protocoles IT ----------
    $L['net-ntp'] = @{ Nature = 'net'; Guide = '05-protocoles-it'
        Cmds = @("Envoi d'UN datagramme UDP de 48 octets vers ${t}:$(& $pt 123), lecture de la réponse (délai 3 s)")
        Frame = @(
            'Requête envoyée : 1B puis 47 octets à zéro'
            '  1B = 0001 1011 : indicateur de dérive 0, version NTP 3, mode 3 (client)'
            ''
            'La réponse donne : strate, source de référence, décalage et délai par rapport à ce poste.'
            'L''horloge du poste N''EST PAS modifiée (pour la régler : Réseau > Client NTP).')
        Equiv = @("w32tm /stripchart /computer:$t /samples:1 /dataonly") }
    $L['net-http'] = @{ Nature = 'net'; Guide = '05-protocoles-it'
        Cmds = @("System.Net.HttpWebRequest : HEAD http://${t}:$(& $pt 80)/   # sans proxy, sans redirection, délai 3 s")
        Frame = @('Requête envoyée : HEAD / HTTP/1.1', '  seule la ligne d''état et les en-têtes sont lus (code, serveur, redirection) ; aucun contenu n''est demandé.')
        Equiv = @("Invoke-WebRequest -Method Head -Uri http://${t}:$(& $pt 80)/ -UseBasicParsing", "curl -I http://${t}:$(& $pt 80)/") }
    $L['net-tls'] = @{ Nature = 'net'; Guide = '05-protocoles-it'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 443), puis SslStream.AuthenticateAsClient (poignée de main TLS)", 'Lecture du certificat du serveur (la chaîne N''est PAS validée : outil de diagnostic) ; aucune donnée applicative envoyée')
        Equiv = @("openssl s_client -connect ${t}:$(& $pt 443)") }
    $L['net-banner'] = @{ Nature = 'net'; Guide = '05-protocoles-it'
        Cmds = @("Connexion TCP vers ${t}:$(& $pt 22), lecture de ce que le service annonce (2,5 s), RIEN n'est envoyé")
        Equiv = @("ncat $t $(& $pt 22)   # puis observer la première ligne") }

    # ---------- Exposition ----------
    $L['net-fwprof'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-NetFirewallProfile', 'repli : registre HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\*Profile  (EnableFirewall)'); Equiv = @('Get-NetFirewallProfile | Format-Table Name, Enabled, DefaultInboundAction') }
    $L['net-fwrules'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True'); Equiv = @('Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True | Sort-Object DisplayName') }
    $L['net-shares'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-CimInstance Win32_Share'); Equiv = @('Get-SmbShare', 'net share') }
    $L['net-smbcfg'] = @{ Nature = 'read'; Guide = '02-diagnostic-reseau'
        Cmds = @('Get-SmbServerConfiguration', 'repli : registre HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'); Equiv = @('Get-SmbServerConfiguration | Select EnableSMB1Protocol, RequireSecuritySignature') }

    # ---------- Modifiantes (réseau) ----------
    $L['net-ipset'] = @{ Nature = 'write'; Guide = '06-adresse-ip-et-rollback'
        Cmds = @('Lit la configuration actuelle de la carte (sauvegarde pour le rollback)', "WMI : EnableStatic(adresse, masque) puis SetGateways(passerelle) sur la carte $(if ($ifc) { "« $ifc »" } else { '<INTERFACE>' })")
        Equiv = @("New-NetIPAddress -InterfaceAlias '$(if ($ifc) { $ifc } else { '<INTERFACE>' })' -IPAddress <IP> -PrefixLength <PREFIXE> -DefaultGateway <PASSERELLE>", '(le DHCP doit d''abord être désactivé : Set-NetIPInterface -Dhcp Disabled)')
        Note = 'COUPE la session si vous êtes connecté à distance par cette carte. Réversible : « Annuler la dernière session ».' }
    $L['net-dnsflush'] = @{ Nature = 'write'; Guide = '02-diagnostic-reseau'
        Cmds = @('ipconfig.exe /flushdns   # chemin absolu System32'); Equiv = @('Clear-DnsClientCache', 'ipconfig /flushdns')
        Note = 'Non réversible mais sans effet durable (le cache se reconstitue).' }

    # ---------- Programmes au démarrage ----------
    $q = [string][char]34
    $runKey = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
    $runPs = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
    $exv = $q + $exe + $q + $(if ($exa) { ' ' + $exa } else { '' })
    $L['net-bootadd'] = @{ Nature = 'write'; Guide = '12-programmes-au-demarrage'
        Cmds = @('Contrôle le chemin (complet, disque local fixe, .exe / .com / .bat / .cmd, hors dossiers temporaires, téléchargements et public), calcule le SHA-256 et lit la signature Authenticode : lecture seule', 'Sauvegarde la valeur actuelle de l''entrée (pour le rollback)', ('Écrit dans ' + $runKey + ' : « ' + $exn + ' » = ' + $exv))
        Equiv = @(('Set-ItemProperty -Path ''' + $runPs + ''' -Name ''' + $exn + ''' -Value ''' + $exv + ''''), ('reg add ' + $runKey + ' /v ' + $exn + ' /t REG_SZ /d ...'))
        Note = 'Une entrée de démarrage est un mécanisme de PERSISTANCE : le programme sera lancé à chaque ouverture de session de tous les utilisateurs. Vérifiez son origine. Réversible : « Annuler la dernière session » ou « Retirer une entrée de démarrage ».' }
    $L['net-bootdel'] = @{ Nature = 'write'; Guide = '12-programmes-au-demarrage'
        Cmds = @('Sauvegarde la valeur actuelle de l''entrée (pour le rollback)', ('Supprime la valeur « ' + $exn + ' » de ' + $runKey + ' (le programme lui-même n''est pas supprimé)'))
        Equiv = @(('Remove-ItemProperty -Path ''' + $runPs + ''' -Name ''' + $exn + ''''))
        Note = 'Réversible : « Annuler la dernière session ». Ne retire que la clé Run de la machine, pas celle des utilisateurs, ni les tâches planifiées ni les dossiers de démarrage (voir Diagnostic système > Démarrage automatique).' }

    # ---------- Pare-feu Windows ----------
    $L['net-fwset'] = @{ Nature = 'write'; Guide = '14-pare-feu-windows'
        Cmds = @('Lit l''état actuel du profil (objet COM HNetCfg.FwPolicy2 : FirewallEnabled, DefaultInboundAction, DefaultOutboundAction)', 'Sauvegarde cet état (pour le rollback)', 'Écrit les valeurs demandées sur le profil (inchangé si le champ est vide)')
        Equiv = @(('Set-NetFirewallProfile -Profile ' + $fwp + ' -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow'), 'netsh advfirewall set domainprofile state on firewallpolicy blockinbound,allowoutbound', 'Get-NetFirewallProfile | Format-Table Name, Enabled, DefaultInboundAction, DefaultOutboundAction')
        Note = 'Bloquer l''entrant COUPE les sessions à distance (RDP, WinRM, VNC) qu''aucune règle n''autorise : gardez un accès local et testez sur une machine de test. Réversible : « Annuler la dernière session ».' }
    $L['net-fwadd'] = @{ Nature = 'write'; Guide = '14-pare-feu-windows'
        Cmds = @('Valide chaque champ par liste blanche (nom, sens, action, protocole, ports 1-65535, adresses IPv4 ou mots-clés ; « Any » refusé pour autoriser en entrée)', 'Crée la règle (objet COM HNetCfg.FWRule) dans le groupe WerbOTHarden, nommée « WerbOTH - <nom> », activée', 'Sauvegarde l''opération (pour le rollback : la règle est retirée)')
        Equiv = @(('New-NetFirewallRule -DisplayName ''WerbOTH - ' + $fwn + ''' -Group WerbOTHarden -Direction Inbound -Action Allow -Protocol TCP -LocalPort 502 -RemoteAddress 10.0.0.0/24'), 'netsh advfirewall firewall add rule name="WerbOTH - ..." dir=in action=allow protocol=TCP localport=502 remoteip=10.0.0.0/24')
        Note = 'Une règle qui autorise ouvre un flux : ports et adresses précis exigés. Retirer avec « Règle de pare-feu : retirer ».' }
    $L['net-fwdel'] = @{ Nature = 'write'; Guide = '14-pare-feu-windows'
        Cmds = @('Cherche la règle « WerbOTH - <nom> » ; refuse de supprimer une règle qui n''est pas dans le groupe WerbOTHarden', 'Sauvegarde toutes ses propriétés (pour la recréer au rollback), puis la supprime')
        Equiv = @(('Remove-NetFirewallRule -DisplayName ''WerbOTH - ' + $fwn + ''''), 'netsh advfirewall firewall delete rule name="WerbOTH - ..."')
        Note = 'Ne supprime jamais une règle de Windows ou d''un autre produit : pour celles-là, utilisez « activer / désactiver ».' }
    $L['net-fwstate'] = @{ Nature = 'write'; Guide = '14-pare-feu-windows'
        Cmds = @('Cherche la règle par son nom EXACT (règle introuvable : « Ignoré »)', 'Sauvegarde son état actuel, puis l''active ou la désactive')
        Equiv = @(('Disable-NetFirewallRule -DisplayName ''' + $fwn + ''''), ('Enable-NetFirewallRule -DisplayName ''' + $fwn + ''''), 'netsh advfirewall firewall set rule name="..." new enable=no')
        Note = 'Désactiver une règle de Windows peut couper un service (partage de fichiers, découverte, mises à jour). L''état précédent est restauré par « Annuler la dernière session ».' }

    # ---------- Diagnostic système ----------
    $L['sys-update'] = @{ Nature = 'read'; Guide = '11-diagnostic-systeme'
        Cmds = @('Services wuauserv, UsoSvc, BITS, DoSvc : état et démarrage (registre HKLM:\SYSTEM\CurrentControlSet\Services\<nom>\Start)', 'Stratégies : HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate et \AU (toutes les valeurs)', 'Source : WUServer, WUStatusServer, DoNotConnectToWindowsUpdateInternetLocations, DeferQualityUpdates, DeferFeatureUpdates', 'Services enregistrés : COM Microsoft.Update.ServiceManager, SEULEMENT si wuauserv tourne déjà (sinon l''interroger le démarrerait)', 'Get-ScheduledTask -TaskPath ''\Microsoft\Windows\UpdateOrchestrator\*''', 'Get-CimInstance Win32_QuickFixEngineering   # 10 derniers correctifs')
        Equiv = @('Get-Service wuauserv, UsoSvc, BITS, DoSvc', 'Get-ItemProperty HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU', 'Get-HotFix | Sort-Object InstalledOn -Descending | Select -First 10') }
    $L['sys-inventory'] = @{ Nature = 'read'; Guide = '15-inventaire-de-la-machine'
        Cmds = @('Registre Uninstall (64 bits, 32 bits, profils utilisateurs chargés) : applications installées ; Win32_Product n''est volontairement pas utilisé (lent, déclenche des réparations MSI)', 'WMI : système, matériel, BIOS, cartes réseau, correctifs, comptes locaux, partages, licence (canal et état seulement)', 'Get-NetRoute, Get-NetTCPConnection -State Listen, Get-NetUDPEndpoint : routes et ports en écoute', 'w32tm.exe /query /source /status (chemin absolu System32) : source de temps', 'Magasin Cert:\LocalMachine\My (jamais la clé privée) ; pare-feu, Defender, BitLocker, SMBv1, RDP, UAC : points de durcissement', 'Aucune écriture : le JSON n''est créé que si vous enregistrez le rapport (ou avec -InventoryPath)')
        Equiv = @('Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Select DisplayName, DisplayVersion, Publisher', 'Get-CimInstance Win32_OperatingSystem, Win32_ComputerSystem, Win32_BIOS', 'Get-NetTCPConnection -State Listen', '.\WerbOTHarden.ps1 -Mode Sys -SysTool inventory -InventoryPath E:\inventaire')
        Note = 'Aucune clé de licence Windows ni nom d''utilisateur dans le fichier (contrairement au script de WerbExploitation, qui relève la clé de licence par défaut). Format : schemaVersion 1.1, lu par « Inventaires de machines » de WerbExploitation.' }
    $L['sys-admins'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('SID S-1-5-32-544 traduit en nom de groupe local (Administrateurs / Administrators selon la langue)', 'ADSI WinNT : membres du groupe (nom, classe, chemin : compte local ou de domaine)')
        Equiv = @('Get-LocalGroupMember -SID S-1-5-32-544', 'net localgroup Administrateurs') }
    $L['sys-accounts'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('Get-CimInstance Win32_UserAccount -Filter ''LocalAccount=True''   # Disabled, PasswordRequired, PasswordExpires, Lockout')
        Equiv = @('Get-LocalUser | Format-Table Name, Enabled, PasswordRequired, PasswordExpires', 'net user') }
    $L['sys-pwdpol'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('net.exe accounts   # chemin absolu System32 ; politique de mot de passe et de verrouillage LOCALE')
        Equiv = @('net accounts') }
    $L['sys-seclog'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('EventLogConfiguration(''Security'')   # taille maximale et mode du journal', 'Get-WinEvent -FilterHashtable @{ LogName = ''Security''; Id = 4625, 4740, 4720, 4732, 1102; StartTime = <il y a 7 jours> } -MaxEvents 5000   # comptage par événement')
        Equiv = @('Get-WinEvent -FilterHashtable @{ LogName = ''Security''; Id = 1102 } -MaxEvents 5', 'wevtutil qe Security /q:"*[System[(EventID=4625)]]" /c:10 /f:text')
        Note = 'Droits administrateur requis pour lire le journal Sécurité. Seuls des comptages et des dates sont affichés : aucun nom d''utilisateur ni adresse.' }
    $L['sys-defender'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('Get-MpComputerStatus   # service, antivirus, temps réel, ancienneté des signatures', 'repli : Get-CimInstance root\SecurityCenter2 AntiVirusProduct (postes de travail)')
        Equiv = @('Get-MpComputerStatus | Select AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated') }
    $L['sys-bitlocker'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('Get-BitLockerVolume   # état, protection, méthode, verrouillage : JAMAIS les protecteurs de clé', 'repli : WMI Win32_EncryptableVolume (root\CIMV2\Security\MicrosoftVolumeEncryption)')
        Equiv = @('Get-BitLockerVolume | Format-Table MountPoint, VolumeStatus, ProtectionStatus, EncryptionMethod', 'manage-bde -status')
        Note = 'Aucune clé de récupération n''est lue ni affichée.' }
    $L['sys-certs'] = @{ Nature = 'read'; Guide = '13-comptes-et-protection-du-poste'
        Cmds = @('Get-ChildItem Cert:\LocalMachine\My, \Root, \TrustedPublisher   # NotAfter < aujourd''hui + 90 jours')
        Equiv = @('Get-ChildItem Cert:\LocalMachine\My | Where-Object { $_.NotAfter -lt (Get-Date).AddDays(90) } | Sort NotAfter') }
    $L['sys-tasks'] = @{ Nature = 'read'; Guide = '11-diagnostic-systeme'
        Cmds = @('Get-ScheduledTask   # tâches hors du dossier \Microsoft\ : déclencheur, compte, programme')
        Equiv = @('Get-ScheduledTask | Where-Object { $_.TaskPath -notlike ''\Microsoft\*'' } | Format-Table TaskPath, TaskName, State', 'schtasks /query /fo LIST /v') }
    $L['sys-svcauto'] = @{ Nature = 'read'; Guide = '11-diagnostic-systeme'
        Cmds = @('Get-CimInstance Win32_Service -Filter "StartMode=''Auto'' AND State<>''Running''"   # nom, état, compte, code de sortie')
        Equiv = @('Get-CimInstance Win32_Service | Where-Object { $_.StartMode -eq ''Auto'' -and $_.State -ne ''Running'' }', 'sc query state= inactive') }
    $L['sys-startup'] = @{ Nature = 'read'; Guide = '11-diagnostic-systeme'
        Cmds = @('Get-ScheduledTask : tâches non désactivées avec un déclencheur Démarrage ou Ouverture de session (MSFT_TaskBootTrigger / MSFT_TaskLogonTrigger)', 'Registre : clés Run et RunOnce (HKLM, HKLM 32 bits, HKCU)', 'Dossiers de démarrage : « Tous les utilisateurs » et « Utilisateur courant »')
        Equiv = @('Get-ScheduledTask | Where-Object { $_.State -ne ''Disabled'' }', 'Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run') }

    # ---------- Maintenance ----------
    $L['rollback'] = @{ Nature = 'write'; Guide = '06-adresse-ip-et-rollback'
        Cmds = @('Lit le fichier d''état de la dernière session : %ProgramData%\OTHarden\state\<session>.json', 'Restaure chaque élément sauvegardé, en ordre inverse (registre, service, DNS, adresse IP)')
        Equiv = @('(aucune : c''est l''annulation des modifications faites par WerbOTHarden)'); Note = 'Réalisable seulement tant que les traces locales n''ont pas été effacées.' }
    $L['purge'] = @{ Nature = 'write'; Guide = '01-premiers-pas'
        Cmds = @('Supprime, dans %ProgramData%\OTHarden : journaux otharden-*.log, états de rollback <session>.json, rapports otharden-* (uniquement les fichiers reconnus)')
        Equiv = @('Remove-Item %ProgramData%\OTHarden\logs\otharden-*.log'); Note = 'Après cela, le rollback n''est plus possible.' }
    $L['tests'] = @{ Nature = 'read'; Guide = '01-premiers-pas'
        Cmds = @('Auto-tests internes : validations, schémas, chiffrement de test, dialogues en boucle locale (127.0.0.1) avec de faux serveurs', 'Clé de registre de test HKCU:\Software\OTHardenSelfTest, supprimée à la fin ; dossier temporaire supprimé')
        Equiv = @('.\WerbOTHarden.ps1 -Mode SelfTest'); Note = 'Aucune modification de la configuration du système.' }
    $L
}

function Format-OTHItemExplain($Item) {
    $t = $Item.Target
    $cur = ''
    try { if ($Item.Type -ne 'unsupported') { $r = Test-OTHItem $Item; $cur = if ($r.NotApplicable) { '   [actuel : service absent -> sera ignoré]' } elseif ($r.Compliant) { '   [actuel : DÉJÀ CONFORME]' } else { "   [actuel : $($r.Current)]" } } } catch { $cur = '   [actuel : illisible]' }
    $line = switch ($Item.Type) {
        'registry' {
            $p = [string]$t.Path
            if ($t.Ensure -eq 'absent') { "  - {0} : supprimer la valeur « {1} » de {2}{3}`r`n      équivalent : Remove-ItemProperty -Path '{2}' -Name '{1}'" -f $Item.Id, $t.Name, $p, $cur }
            else { "  - {0} : {1} = {2} ({3}) dans {4}{5}`r`n      équivalent : Set-ItemProperty -Path '{4}' -Name '{1}' -Value {2} -Type {3}" -f $Item.Id, $t.Name, (Format-OTHValue $t.Value), $t.Kind, $p, $cur }
        }
        'service' {
            $eq = @(); if ($t.Startup) { $eq += "Set-Service -Name $($t.Name) -StartupType $($t.Startup)" }; if ($t.State -eq 'Stopped') { $eq += "Stop-Service -Name $($t.Name) -Force" } elseif ($t.State -eq 'Running') { $eq += "Start-Service -Name $($t.Name)" }
            "  - {0} : service {1} : démarrage {2}{3}{4}`r`n      équivalent : {5}" -f $Item.Id, $t.Name, $t.Startup, $(if ($t.State) { ", état $($t.State)" } else { '' }), $cur, ($eq -join ' ; ')
        }
        'dns' { "  - {0} : serveurs DNS de la carte {1} = {2}{3}`r`n      équivalent : Set-DnsClientServerAddress -InterfaceIndex {1} -ServerAddresses {2}" -f $Item.Id, $t.Index, (@($t.Servers) -join ','), $cur }
        'ip'  { "  - {0} : adresse IPv4 statique {1}/{2} (carte {3}){4}`r`n      équivalent : New-NetIPAddress -InterfaceIndex {3} -IPAddress {1} -PrefixLength {2}" -f $Item.Id, $t.Address, $t.Prefix, $t.Index, $cur }
        'unsupported' { "  - {0} : IGNORÉ : {1}" -f $Item.Id, $t.Reason }
        default { "  - $($Item.Id) : $($Item.Type)" }
    }
    $impact = if ($Item.Impact -in 'medium', 'high') { "`r`n      impact OT : $($Item.Impact)" } else { '' }
    $line + $impact
}

# Plan de configuration de l'action (mêmes fonctions que l'application réelle)
function Get-OTHExplainPlan($Cfg) {
    $plan = @(); $notes = @()
    try {
        if ($Cfg.Dns)        { $plan += Get-OTHDnsPlan @($Cfg.Dns) }
        if ($Cfg.NtpServers) { $plan += Get-OTHNtpPlan @($Cfg.NtpServers) }
        if ($Cfg.UpdateMode) { $plan += Get-OTHUpdatePlan -Mode $Cfg.UpdateMode -Server $Cfg.UpdateServer }
        if ($Cfg.PolicyProfile) {
            $dir = Resolve-OTHPolicyDir $Cfg.PolicyPath
            if ($dir) { $lib = Import-OTHPolicies -Dir $dir -PolicyProfile $Cfg.PolicyProfile; $plan += $lib.Items; foreach ($e in $lib.Errors) { $notes += "Politique rejetée : $e" } }
            else { $notes += 'Dossier de politiques introuvable.' }
        }
    } catch { $notes += "Plan impossible : $($_.Exception.Message)" }
    @{ Items = $plan; Notes = $notes }
}

# $Act : { Key; Name; Desc; Apply; Domains } (étiquette d'un nœud du menu) ; $Cfg : configuration de l'action ; $Params : paramètres des outils
function Get-OTHActionExplain {
    param($Act, [hashtable]$Cfg = @{}, [hashtable]$Params = @{})
    $sb = New-Object System.Text.StringBuilder
    $nl = "`r`n"
    [void]$sb.Append("=== COMPRENDRE : $($Act.Name) ===$nl$($Act.Desc)$nl$nl")
    $planKeys = 'dns', 'ntp', 'update', 'policy', 'audit'
    if ($planKeys -contains $Act.Key) {
        $plan = Get-OTHExplainPlan $Cfg
        $apply = [bool]$Act.Apply
        [void]$sb.Append($(if ($apply) { "NATURE : MODIFIE LA MACHINE. Chaque modification est sauvegardée avant d'être faite (réversible : « Annuler la dernière session »). La case Simulation montre ce qui serait fait sans rien écrire.$nl" } else { "NATURE : LECTURE SEULE. Rien n'est modifié ; les valeurs renseignées servent de cible de conformité.$nl" }))
        [void]$sb.Append("PORTÉE : cette machine uniquement, aucun trafic réseau.$nl$nl")
        if (-not $plan.Items.Count) {
            [void]$sb.Append("CE QUE FAIT L'ACTION :$nl  - aucune valeur cible n'est renseignée : l'audit lit simplement l'état actuel (DNS des cartes, client NTP / W32Time, mode Windows Update) et l'affiche.$nl")
            [void]$sb.Append("  - lecture : Win32_NetworkAdapterConfiguration, HKLM:\SYSTEM\CurrentControlSet\Services\W32Time, HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate$nl")
        } else {
            $shown = @($plan.Items | Select-Object -First 60)
            [void]$sb.Append("CE QUI SERAIT $(if ($apply) { 'FAIT' } else { 'VÉRIFIÉ' }) ($($plan.Items.Count) élément(s)) - commandes équivalentes à titre pédagogique, NON exécutées :$nl")
            foreach ($i in $shown) { [void]$sb.Append((Format-OTHItemExplain $i) + $nl) }
            if ($plan.Items.Count -gt 60) { [void]$sb.Append("  ... (+$($plan.Items.Count - 60) autre(s))$nl") }
        }
        foreach ($n in $plan.Notes) { [void]$sb.Append("! $n$nl") }
        if ($Act.Key -eq 'ntp') { [void]$sb.Append("${nl}Après modification du client NTP : W32Time est redémarré et une resynchronisation est demandée (w32tm /config /update ; w32tm /resync /nowait).$nl") }
        if ($Act.Key -eq 'update') { [void]$sb.Append("${nl}Après modification de Windows Update : wuauserv est redémarré s'il tourne et si aucune installation n'est en cours (Restart-Service wuauserv).$nl") }
        return $sb.ToString()
    }
    $tbl = Get-OTHExplainTable $Params
    $e = $tbl[[string]$Act.Key]
    if (-not $e) { return $sb.ToString() + "Aucune explication détaillée n'est disponible pour cette action." }
    $nature = switch ($e.Nature) {
        'read'  { "LECTURE SEULE : rien n'est modifié et aucun paquet n'est envoyé vers le réseau." }
        'net'   { "ÉMET DU TRAFIC RÉSEAU vers la cible saisie, uniquement au clic sur Exécuter. Aucune cible par défaut." }
        'write' { "MODIFIE LA MACHINE. Simulation cochée = prévisualisation sans écriture." }
    }
    [void]$sb.Append("NATURE : $nature$nl")
    if ($e.Note) { [void]$sb.Append("À SAVOIR : $($e.Note)$nl") }
    [void]$sb.Append("${nl}CE QUE FAIT L'OUTIL (commandes réellement utilisées) :$nl")
    $k = 1; foreach ($c in @($e.Cmds)) { [void]$sb.Append("  $k. $c$nl"); $k++ }
    if ($e.Frame) { [void]$sb.Append("${nl}TRAME ENVOYÉE (en hexadécimal, produite par le code réel de l'outil) :$nl"); foreach ($f in @($e.Frame)) { [void]$sb.Append("  $f$nl") } }
    if ($e.Equiv) { [void]$sb.Append("${nl}COMMANDE ÉQUIVALENTE À TAPER SOI-MÊME (pour comprendre, non exécutée ici) :$nl"); foreach ($q in @($e.Equiv)) { [void]$sb.Append($(if ($q -match '^(Aucune|\()') { "  $q$nl" } else { "  PS> $q$nl" })) } }
    if ($e.Guide) { [void]$sb.Append("${nl}Pour aller plus loin : bouton « ? Guide » (guide $($e.Guide)).$nl") }
    $sb.ToString()
}

# ------------------------------------------------------------
#  Coloration de l'explication : commandes, commentaires, octets, avertissements
#  Le classeur découpe chaque ligne en segments {Text; Kind} SANS perte (la concaténation redonne la ligne).
#  Kinds : normal | header | command | comment | bytes | ok | warn
# ------------------------------------------------------------
$script:CmdLikeRx = '^((Get|Set|New|Remove|Restart|Start|Stop|Test|Resolve|Clear|Invoke|Import|Export|Add|Copy)-[A-Za-z]+|\[System\.|System\.[A-Za-z]|[A-Za-z0-9_]+\.exe\b|(netsh|ipconfig|tracert|w32tm|netstat|arp|route|nslookup|ncat|openssl|curl|ping|net|findstr) |(HKLM|HKCU):|\.\\WerbOTHarden\.ps1)'

function Split-OTHCommandText([string]$Text) {
    # commande | commentaire « # ... » | explication « : ... »
    if ($Text -match '^(.*?)(\s+#\s.*)$') { return @(@{ Text = $Matches[1]; Kind = 'command' }, @{ Text = $Matches[2]; Kind = 'comment' }) }
    if ($Text -cmatch '^((?:Get|Set|New|Remove|Restart|Start|Stop|Test|Resolve|Clear|Invoke)-[A-Za-z]+)(\s:\s.*)$') { return @(@{ Text = $Matches[1]; Kind = 'command' }, @{ Text = $Matches[2]; Kind = 'normal' }) }
    @(@{ Text = $Text; Kind = 'command' })
}

function Get-OTHExplainRuns([string]$Line) {
    if ($Line -cmatch '^(===|NATURE :|PORTÉE :|CE QUE FAIT|CE QUI SERAIT|TRAME ENVOYÉE|COMMANDE ÉQUIVALENTE|Pour aller plus loin|Actions de cette section)') { return @(@{ Text = $Line; Kind = 'header' }) }
    if ($Line -cmatch '^(À SAVOIR :|! |Après modification)') { return @(@{ Text = $Line; Kind = 'warn' }) }
    $m = [regex]::Match($Line, '^(\s*PS> )(.*)$')
    if (-not $m.Success) { $m = [regex]::Match($Line, '^(\s*équivalent : )(.*)$') }
    if (-not $m.Success) { $n = [regex]::Match($Line, '^(\s*\d+\. )(.*)$'); if ($n.Success -and ($n.Groups[2].Value -cmatch $script:CmdLikeRx)) { $m = $n } }
    if ($m.Success) { return @(@{ Text = $m.Groups[1].Value; Kind = 'normal' }) + @(Split-OTHCommandText $m.Groups[2].Value) }
    # trame : « Requête envoyée : 00 01 ... » / « Repli ... : 00 02 ... »
    $h = [regex]::Match($Line, '^(\s*(?:Requête envoyée|Repli[^:]*) : )((?:[0-9A-F]{2} ?)+)(.*)$', 'None')
    if ($h.Success) { return @(@{ Text = $h.Groups[1].Value; Kind = 'normal' }, @{ Text = $h.Groups[2].Value; Kind = 'bytes' }, @{ Text = $h.Groups[3].Value; Kind = 'normal' }) }
    # annotation d'octets : « 2B          fonction 43 ... »
    $b = [regex]::Match($Line, '^(\s{2,})((?:[0-9A-F]{2}|\.\.)(?: (?:[0-9A-F]{2}|\.\.|x ?[0-9]+))*)(\s{2,}.*)$', 'None')
    if ($b.Success) { return @(@{ Text = $b.Groups[1].Value; Kind = 'normal' }, @{ Text = $b.Groups[2].Value; Kind = 'bytes' }, @{ Text = $b.Groups[3].Value; Kind = 'normal' }) }
    # état actuel d'un élément de plan : [actuel : ...]
    $a = [regex]::Match($Line, '^(.*?)(\[actuel : [^\]]*\])(.*)$')
    if ($a.Success) {
        $k = if ($a.Groups[2].Value -like '*DÉJÀ CONFORME*') { 'ok' } else { 'warn' }
        return @(@{ Text = $a.Groups[1].Value; Kind = 'normal' }, @{ Text = $a.Groups[2].Value; Kind = $k }, @{ Text = $a.Groups[3].Value; Kind = 'normal' })
    }
    @(@{ Text = $Line; Kind = 'normal' })
}

# Console : mêmes couleurs que la fenêtre (-Explain)
function Write-OTHExplainConsole([string]$Text) {
    $colors = @{ header = 'White'; command = 'Cyan'; comment = 'DarkGray'; bytes = 'Yellow'; ok = 'Green'; warn = 'DarkYellow' }
    foreach ($line in ($Text -split "`r?`n")) {
        foreach ($r in @(Get-OTHExplainRuns $line)) {
            if ($colors.ContainsKey($r.Kind)) { Write-Host $r.Text -NoNewline -ForegroundColor $colors[$r.Kind] } else { Write-Host $r.Text -NoNewline }
        }
        Write-Host ''
    }
}

# ------------------------------------------------------------
#  Fenêtre « Comprendre » (popup NON BLOQUANTE) : l'explication s'affiche à part, en couleurs.
#  Une seule fenêtre est réutilisée : un nouveau clic sur « Comprendre » met son contenu à jour.
# ------------------------------------------------------------
function Add-OTHColoredText {
    param($Rtb, [string]$Text, $Font, [switch]$Guide)
    $pal = @{ normal = [System.Drawing.Color]::LightGreen; header = [System.Drawing.Color]::White; command = [System.Drawing.Color]::Cyan; comment = [System.Drawing.Color]::Gray
              bytes = [System.Drawing.Color]::Gold; ok = [System.Drawing.Color]::LimeGreen; warn = [System.Drawing.Color]::Orange }
    $boldF = New-Object System.Drawing.Font($Font, [System.Drawing.FontStyle]::Bold)
    $put = { param($s, $kind)
        $Rtb.SelectionStart = $Rtb.TextLength; $Rtb.SelectionLength = 0
        $Rtb.SelectionColor = $pal[$kind]; $Rtb.SelectionFont = $(if ($kind -eq 'header') { $boldF } else { $Font })
        $Rtb.AppendText($s) }
    $inCode = $false
    foreach ($line in ($Text -split "`r?`n")) {
        if ($Guide) {   # guide Markdown : titres en gras blanc, blocs de code en cyan, avertissements « > » en orange ; le texte n'est jamais exécuté
            if ($line -match '^\s*```') { $inCode = -not $inCode; continue }
            if (-not $inCode -and $line -match '^\s*\|[\s:\-|]+\|\s*$') { continue }
            $clean = $line -replace '\*\*', '' -replace '`', ''
            if ($inCode) { & $put $line 'command' }
            elseif ($line -match '^#{1,6}\s') { & $put (($line -replace '^#{1,6}\s+', '').ToUpper()) 'header' }
            elseif ($line -match '^\s*>') { & $put (($clean -replace '^\s*>\s?', '')) 'warn' }
            else { & $put $clean 'normal' }
            & $put "`n" 'normal'
            continue
        }
        foreach ($r in @(Get-OTHExplainRuns $line)) { & $put $r.Text $r.Kind }
        & $put "`n" 'normal'
    }
    $Rtb.SelectionColor = $pal['normal']; $Rtb.SelectionFont = $Font
}

# Crée la fenêtre (sans l'afficher) : retourne @{ Form; Box }
function New-OTHExplainForm {
    param([string]$Legend = '  Cyan : commande   Gris : commentaire   Jaune : octets   Orange : à noter / à corriger   -   rien n''est exécuté ici.')
    Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
    $mono = New-Object System.Drawing.Font('Consolas', 10)
    $f = New-Object System.Windows.Forms.Form
    $f.Size = New-Object System.Drawing.Size(960, 740); $f.MinimumSize = New-Object System.Drawing.Size(640, 420)
    $f.StartPosition = 'CenterParent'; $f.ShowInTaskbar = $false; $f.KeyPreview = $true
    $box = New-Object System.Windows.Forms.RichTextBox
    $box.Dock = 'Fill'; $box.ReadOnly = $true; $box.DetectUrls = $false; $box.WordWrap = $true; $box.ScrollBars = 'Vertical'; $box.Font = $mono
    $box.BackColor = [System.Drawing.Color]::Black; $box.ForeColor = [System.Drawing.Color]::LightGreen; $box.BorderStyle = 'None'
    $bar = New-Object System.Windows.Forms.Panel; $bar.Dock = 'Bottom'; $bar.Height = 46
    $info = New-Object System.Windows.Forms.Label; $info.Dock = 'Fill'; $info.TextAlign = 'MiddleLeft'
    $info.Text = $Legend
    $btnClose = New-Object System.Windows.Forms.Button; $btnClose.Text = 'Fermer'; $btnClose.Dock = 'Right'; $btnClose.Width = 110
    $btnCopy = New-Object System.Windows.Forms.Button; $btnCopy.Text = 'Copier le texte'; $btnCopy.Dock = 'Right'; $btnCopy.Width = 140
    $bar.Controls.Add($info); $bar.Controls.Add($btnCopy); $bar.Controls.Add($btnClose)
    $f.Controls.Add($box); $f.Controls.Add($bar)
    # La fenêtre est NON bloquante : la fonction qui la construit est terminée quand on clique. Les gestionnaires
    # n'utilisent donc AUCUNE variable locale : ils retrouvent la fenêtre par l'expéditeur de l'événement.
    $btnClose.Add_Click({ param($s, $e) $s.FindForm().Hide() })
    $btnCopy.Add_Click({ param($s, $e) try { [System.Windows.Forms.Clipboard]::SetText([string]$s.FindForm().Tag) } catch { } })
    $f.Add_KeyDown({ param($s, $e) if ($e.KeyCode -eq 'Escape') { $s.Hide() } })
    $f.Add_FormClosing({ param($s, $e) if ($e.CloseReason -eq 'UserClosing') { $e.Cancel = $true; $s.Hide() } })   # réutilisée : masquée, pas détruite
    @{ Form = $f; Box = $box; Font = $mono }
}

function Set-OTHExplainContent {
    param($Win, [string]$Title, [string]$Text, [string]$Prefix = 'Comprendre', [switch]$Guide)
    $Win.Form.Text = "${Prefix} : $Title"
    $Win.Form.Tag = ($Text -replace "`r?`n", "`r`n")          # texte brut pour « Copier »
    $Win.Box.Clear()
    Add-OTHColoredText -Rtb $Win.Box -Text $Text -Font $Win.Font -Guide:$Guide
    $Win.Box.SelectionStart = 0; $Win.Box.SelectionLength = 0; $Win.Box.ScrollToCaret()
}

# Guide du novice : popup à part (une seule fenêtre réutilisée), distincte de « Comprendre » ; Markdown affiché en lecture seule
function Show-OTHGuideWindow {
    param($Owner, [string]$Title, [string]$Text)
    if (-not $script:guideWin -or $script:guideWin.Form.IsDisposed) { $script:guideWin = New-OTHExplainForm -Legend '  Blanc : titre   Cyan : commande à taper   Orange : à noter   -   guide en lecture seule, rien n''est exécuté ici.' }
    Set-OTHExplainContent $script:guideWin $Title $Text -Prefix 'Guide' -Guide
    $f = $script:guideWin.Form
    if (-not $f.Visible) { if ($Owner) { $f.Show($Owner) } else { $f.Show() } }
    $f.WindowState = 'Normal'; $f.BringToFront(); $f.Activate()
}

function Show-OTHExplainWindow {
    param($Owner, [string]$Title, [string]$Text)
    if (-not $script:explainWin -or $script:explainWin.Form.IsDisposed) { $script:explainWin = New-OTHExplainForm }
    Set-OTHExplainContent $script:explainWin $Title $Text
    $f = $script:explainWin.Form
    if (-not $f.Visible) { if ($Owner) { $f.Show($Owner) } else { $f.Show() } }
    $f.WindowState = 'Normal'; $f.BringToFront(); $f.Activate()
}

#endregion
#region Guides.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Guides du novice : fichiers Markdown (docs/guides, livrés dans guides/) affichés en LECTURE SEULE.
#  ZERO TRACE : rien n'est écrit ; le contenu n'est jamais exécuté, seulement affiché comme texte.
# ============================================================

function Resolve-OTHGuideDir {
    foreach ($c in @((Join-Path $script:OTH.Root 'guides'), (Join-Path $script:OTH.Root '..\..\docs\guides'))) {
        if (Test-Path -LiteralPath $c -PathType Container) { return (Resolve-Path -LiteralPath $c).Path }
    }
    $null
}

function Get-OTHGuideList {
    $d = Resolve-OTHGuideDir
    if (-not $d) { return @() }
    foreach ($f in @(Get-ChildItem -LiteralPath $d -Filter '*.md' -File | Where-Object { $_.Name -match '^[0-9]{2}-' } | Sort-Object Name)) {
        $first = Get-Content -LiteralPath $f.FullName -TotalCount 1 -Encoding UTF8
        [pscustomobject]@{ Name = $f.BaseName; Title = ([string]$first -replace '^#+\s*', '') }
    }
}

function Get-OTHGuideText([string]$Name) {
    if ($Name -notmatch '^[A-Za-z0-9][A-Za-z0-9\-]{0,60}$') { throw "Nom de guide invalide : $Name" }
    $d = Resolve-OTHGuideDir
    if (-not $d) { return "Guides introuvables (dossier 'guides' absent du paquet)." }
    $f = Join-Path $d ($Name + '.md')
    if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { return "Guide introuvable : $Name (voir -Mode Guide pour la liste)." }
    (Get-Content -LiteralPath $f -Raw -Encoding UTF8)
}

#endregion
#region Signature.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Signature et confiance : certificat auto-signé, signature de scripts (Authenticode) et de
#  bibliothèques de politiques (CMS détaché sur manifest.json), vérification, certificats de confiance.
#
#  Principes (docs/SECURITE.md) :
#   - la VÉRIFICATION est disponible partout ; la SIGNATURE se fait sur un poste d'ingénierie
#     (jamais sur une machine OT de production) ;
#   - aucune clé privée ni mot de passe n'est stocké, journalisé ni écrit : la clé vit dans un PFX
#     protégé par mot de passe, chargé en mémoire (clé éphémère) ; rien n'est ajouté au magasin Windows ;
#   - hors-ligne : pas d'horodatage (sans horodatage, une signature cesse d'être valide à l'expiration
#     du certificat : c'est affiché) ;
#   - zéro trace : seuls les fichiers demandés explicitement sont écrits.
# ============================================================

$script:SigX = 'System.Security.Cryptography.X509Certificates'
$script:SigSessionTrust = @{}      # empreinte SHA-256 -> infos (confiance valable pour la session seulement)
# Empreintes SHA-256 des certificats de confiance ÉPINGLÉES par le build dans le script signé : un .cer ajouté ensuite
# dans trust/ n'est pas pris en compte. Vide en développement (alors le dossier trust/ fait foi).
$script:OTHPinnedTrust = @('6AB8F9D3310E833FD5FC94277DF58D1CC4FC3C8212B14E64644A48623B419567')   # BUILD-PINNED-TRUST

$script:SigParamLabel = [ordered]@{ Path = 'CHEMIN_SIGNATURE'; Thumbprint = 'EMPREINTE'; Pfx = 'FICHIER_PFX'; Name = 'NOM_CERTIFICAT'; Purpose = 'USAGE_CERT'; Algo = 'ALGO_CLE'; Hash = 'HACHAGE'; Padding = 'MODE_RSA'; Days = 'JOURS'; Org = 'ORGANISATION'; Country = 'PAYS'; San = 'NOMS_ALTERNATIFS' }
$script:SigParamHelp = @{
    Path = 'Fichier .ps1/.psm1/.psd1 ou dossier de bibliothèque de politiques'
    Thumbprint = 'Empreinte (40 hex) d''un certificat du magasin Windows (alternative au PFX)'
    Pfx = 'Fichier .pfx : certificat + clé privée (mot de passe demandé, jamais conservé)'
    Name = 'Nom du nouveau certificat (ex. Site Usine-3)'
    Purpose = 'Usage : codesign, tlsserver, tlsclient, email, ca'
    Algo = 'Algorithme : rsa2048, rsa3072, rsa4096, p256, p384, p521'
    Hash = 'Hachage : sha256, sha384, sha512'
    Padding = 'Mode RSA : pkcs1 ou pss (RSA seulement)'
    Days = 'Validité en jours (1 à 3650)'
    Org = 'Organisation (facultatif)'
    Country = 'Pays, 2 lettres (facultatif)'
    San = 'Noms DNS et adresses IP du serveur, séparés par des virgules'
}

function Get-OTHSigTools {
    @(
        @{ Key = 'verify';    Name = 'Vérifier une signature';        Req = @('Path'); Opt = @();  Desc = 'Contrôle la signature d''un script ou d''une bibliothèque : signé et de confiance, émetteur inconnu, non signé, altéré ou expiré. Lecture seule, utilisable sur toute machine.' }
        @{ Key = 'certinfo';  Name = 'Informations du certificat';    Req = @(); Opt = @('Pfx', 'Thumbprint'); NeedsSecret = $true; Desc = 'Affiche sujet, émetteur, empreinte, validité, taille de clé et usage d''un certificat (fichier PFX ou magasin). Lecture seule.' }
        @{ Key = 'trustlist'; Name = 'Certificats de confiance';      Req = @(); Opt = @();  Desc = 'Liste les certificats de confiance (dossier trust/ du paquet et confiance de session). Lecture seule.' }
        @{ Key = 'newcert';   Name = 'Créer un certificat auto-signé'; Req = @('Pfx', 'Name'); Opt = @('Days'); Mutating = $true; NeedsSecret = $true
           Desc = 'Crée un certificat de signature de code auto-signé (RSA 3072 ; validité réglable, 730 jours par défaut) : écrit le .pfx (protégé par mot de passe) et le .cer public à l''emplacement choisi. Rien n''est ajouté au magasin Windows. À faire sur un poste d''ingénierie.' }
        @{ Key = 'gencert';   Name = 'Générer un certificat auto-signé (choix libre)'; Req = @('Pfx', 'Name'); Opt = @('Purpose', 'Algo', 'Hash', 'Padding', 'Days', 'Org', 'Country', 'San'); Mutating = $true; NeedsSecret = $true
           Desc = 'Crée un certificat auto-signé pour un autre besoin que la signature des livrables : serveur TLS, client TLS, courriel, autorité locale ou signature de code, avec l''algorithme (RSA ou ECDSA), le hachage et le mode de signature au choix. Écrit le .pfx (protégé par mot de passe), le .cer et le .pem publics. Rien n''est ajouté au magasin Windows.' }
        @{ Key = 'sign';      Name = 'Signer un script ou une bibliothèque'; Req = @('Path'); Opt = @('Pfx', 'Thumbprint'); Mutating = $true; NeedsSecret = $true
           Desc = 'Script : ajoute la signature Authenticode au fichier. Dossier : génère manifest.json et sa signature manifest.json.p7s. À faire sur un poste d''ingénierie, jamais sur une machine OT.' }
    )
}
function Get-OTHSigTool([string]$Key) { foreach ($t in (Get-OTHSigTools)) { if ($t.Key -eq $Key) { return $t } }; $null }


# ------------------------------------------------------------
#  Confiance : empreintes SHA-256 de certificats publics (.cer) du dossier trust/ + confiance de session
# ------------------------------------------------------------
function Get-OTHCertFingerprint($Cert) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { ([BitConverter]::ToString($sha.ComputeHash($Cert.RawData)) -replace '-', '') } finally { $sha.Dispose() }
}

function Get-OTHTrustDir {
    foreach ($c in @((Join-Path $script:OTH.Root 'trust'), (Join-Path $script:OTH.Root '..\..\trust'))) {
        if (Test-Path -LiteralPath $c -PathType Container) { return (Resolve-Path -LiteralPath $c).Path }
    }
    $null
}

function Get-OTHTrustedCerts([string]$TrustDir) {
    if (-not $TrustDir) { $TrustDir = Get-OTHTrustDir }
    $h = @{}
    $pinned = @($script:OTHPinnedTrust | Where-Object { $_ })
    if ($TrustDir -and (Test-Path -LiteralPath $TrustDir -PathType Container)) {
        foreach ($f in @(Get-ChildItem -LiteralPath $TrustDir -File | Where-Object { $_.Extension -in '.cer', '.crt' -and $_.Length -le 16384 } | Select-Object -First 50)) {
            try {
                $c = New-Object "$script:SigX.X509Certificate2" $f.FullName
                $fp = Get-OTHCertFingerprint $c
                if ($pinned.Count -and ($pinned -notcontains $fp)) { continue }      # non épinglé : ignoré
                $h[$fp] = @{ Subject = $c.Subject; Thumbprint = $c.Thumbprint; NotAfter = $c.NotAfter; Source = 'trust\' + $f.Name }
            } catch { }
        }
    }
    foreach ($fp in $pinned) { if (-not $h.ContainsKey($fp)) { $h[$fp] = @{ Subject = '(certificat épinglé dans le script signé)'; Thumbprint = ''; NotAfter = [datetime]::MaxValue; Source = 'script signé' } } }
    foreach ($k in $script:SigSessionTrust.Keys) { $h[$k] = $script:SigSessionTrust[$k] }
    $h
}

# Confiance pour la session seulement (rien n'est écrit)
function Add-OTHSessionTrust([string]$CerPath) {
    if ($CerPath -notmatch '\.(cer|crt)$' -or -not (Test-Path -LiteralPath $CerPath -PathType Leaf)) { throw "Certificat public introuvable ou extension invalide (.cer/.crt) : $CerPath" }
    if ((Get-Item -LiteralPath $CerPath).Length -gt 16384) { throw 'Fichier de certificat trop volumineux.' }
    $c = New-Object "$script:SigX.X509Certificate2" (Resolve-Path -LiteralPath $CerPath).Path
    if ($c.HasPrivateKey) { throw 'Ce fichier contient une clé privée : fournissez uniquement le certificat public (.cer).' }
    $script:SigSessionTrust[(Get-OTHCertFingerprint $c)] = @{ Subject = $c.Subject; Thumbprint = $c.Thumbprint; NotAfter = $c.NotAfter; Source = 'session' }
    $c
}

function Test-OTHCertTrusted($Cert, [string]$TrustDir) {
    (Get-OTHTrustedCerts $TrustDir).ContainsKey((Get-OTHCertFingerprint $Cert))
}

# Décision selon le mode de confiance : soft (confirmation) | strict (refus). Une signature ALTÉRÉE est toujours refusée à l'application.
function Get-OTHTrustDecision {
    param([string]$State, [string]$Mode = 'soft', [bool]$Live)
    if ($State -eq 'Trusted') { return @{ Allowed = $true; Confirm = $false; Message = 'Signature de confiance.' } }
    if (-not $Live)           { return @{ Allowed = $true; Confirm = $false; Message = 'Lecture seule : aucune restriction.' } }
    if ($State -eq 'Tampered') { return @{ Allowed = $false; Confirm = $false; Message = 'Signature ou contenu ALTÉRÉ : application refusée.' } }
    if ($Mode -eq 'strict')    { return @{ Allowed = $false; Confirm = $false; Message = "Mode strict : application refusée (état : $State)." } }
    @{ Allowed = $true; Confirm = $true; Message = "Non signé par un certificat de confiance (état : $State) : confirmation requise." }
}

# ------------------------------------------------------------
#  Certificat auto-signé (en mémoire, exporté seulement à la demande)
# ------------------------------------------------------------
function New-OTHSigningCertificate {
    param([string]$Name, [int]$Years = 2, [datetime]$ValidFrom, [datetime]$ValidTo, [int]$Days = 0)
    if ($Name -notmatch '^[\p{L}\p{N} ._\-]{1,60}$') { throw 'Nom de certificat invalide (lettres, chiffres, espace, . _ - ; 60 caractères maximum).' }
    if ($Years -lt 1 -or $Years -gt 10) { throw 'Durée de validité : 1 à 10 ans.' }
    if ($Days -lt 0 -or $Days -gt 3650) { throw 'Durée de validité : 1 à 3650 jours.' }
    if (-not ('System.Security.Cryptography.X509Certificates.CertificateRequest' -as [type])) { throw 'Création de certificat impossible : .NET Framework 4.7.2 minimum requis (Windows 10 / Server 2016 ou ultérieur). Créez le certificat sur un poste d''ingénierie récent.' }
    $from = if ($ValidFrom) { [DateTimeOffset]$ValidFrom.ToUniversalTime() } else { [DateTimeOffset]::UtcNow.AddMinutes(-5) }
    $to = if ($ValidTo) { [DateTimeOffset]$ValidTo.ToUniversalTime() } elseif ($Days -gt 0) { [DateTimeOffset]::UtcNow.AddDays($Days) } else { [DateTimeOffset]::UtcNow.AddYears($Years) }
    $rsa = [System.Security.Cryptography.RSA]::Create(3072)
    $req = New-Object "$script:SigX.CertificateRequest" ("CN=WerbOTHarden - $Name"), $rsa, ([System.Security.Cryptography.HashAlgorithmName]::SHA256), ([System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
    $req.CertificateExtensions.Add((New-Object "$script:SigX.X509BasicConstraintsExtension" $false, $false, 0, $true))
    $req.CertificateExtensions.Add((New-Object "$script:SigX.X509KeyUsageExtension" ([System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::DigitalSignature), $true))
    $oids = New-Object System.Security.Cryptography.OidCollection
    [void]$oids.Add((New-Object System.Security.Cryptography.Oid '1.3.6.1.5.5.7.3.3'))
    $req.CertificateExtensions.Add((New-Object "$script:SigX.X509EnhancedKeyUsageExtension" $oids, $true))
    $req.CreateSelfSigned($from, $to)
}

# Écrit le .pfx (mot de passe >= 12 caractères) et le .cer public. Refuse d'écraser un fichier existant.
function Export-OTHSigningCertificate {
    param($Cert, [string]$PfxPath, [securestring]$Password)
    if ($PfxPath -notmatch '\.pfx$') { throw 'Le fichier de sortie doit se terminer par .pfx' }
    $cer = $PfxPath -replace '\.pfx$', '.cer'
    $dir = Split-Path -Parent $PfxPath; if (-not $dir) { $dir = (Get-Location).Path }
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { throw "Dossier de destination introuvable : $dir" }
    foreach ($f in $PfxPath, $cer) { if (Test-Path -LiteralPath $f) { throw "Fichier déjà existant (écrasement refusé) : $f" } }
    if (-not $Password -or $Password.Length -lt 12) { throw 'Mot de passe du PFX : 12 caractères minimum.' }
    [IO.File]::WriteAllBytes($PfxPath, $Cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Pfx, $Password))
    [IO.File]::WriteAllBytes($cer, $Cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert))
    @{ Pfx = $PfxPath; Cer = $cer }
}

# Charge un PFX en mémoire (clé éphémère : rien n'est écrit dans le profil ni le magasin quand le système le permet)
function Import-OTHPfx([string]$Path, [securestring]$Password) {
    if ($Path -notmatch '\.pfx$' -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Fichier PFX introuvable : $Path" }
    if ((Get-Item -LiteralPath $Path).Length -gt 1MB) { throw 'Fichier PFX trop volumineux.' }
    $full = (Resolve-Path -LiteralPath $Path).Path
    try {
        $flags = [System.Security.Cryptography.X509Certificates.X509KeyStorageFlags]'EphemeralKeySet'
    } catch { $flags = $null }
    try {
        if ($flags) { return (New-Object "$script:SigX.X509Certificate2" $full, $Password, $flags) }
        Write-Warning 'Clé éphémère indisponible sur ce système : la clé peut transiter par le profil utilisateur.'
        New-Object "$script:SigX.X509Certificate2" $full, $Password
    } catch { throw 'PFX illisible ou mot de passe incorrect.' }
}

function Get-OTHStoreCert([string]$Thumbprint) {
    if ($Thumbprint -notmatch '^[0-9A-Fa-f]{40}$') { throw 'Empreinte invalide (40 caractères hexadécimaux).' }
    foreach ($loc in 'CurrentUser', 'LocalMachine') {
        $c = Get-ChildItem -LiteralPath "Cert:\$loc\My" -ErrorAction SilentlyContinue | Where-Object { $_.Thumbprint -eq $Thumbprint.ToUpper() } | Select-Object -First 1
        if ($c) { if (-not $c.HasPrivateKey) { throw 'Ce certificat du magasin n''a pas de clé privée accessible.' }; return $c }
    }
    throw "Certificat introuvable dans le magasin Windows : $Thumbprint"
}

function Test-OTHCertUsable($Cert) {
    if (-not $Cert.HasPrivateKey) { throw 'Le certificat n''a pas de clé privée : signature impossible.' }
    $now = Get-Date
    if ($Cert.NotAfter -lt $now) { throw "Certificat expiré depuis le $($Cert.NotAfter.ToString('yyyy-MM-dd')) : signature refusée." }
    if ($Cert.NotBefore -gt $now) { throw 'Certificat pas encore valide.' }
    foreach ($e in $Cert.Extensions) {
        if ($e -is [System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension]) {
            if (-not (@($e.EnhancedKeyUsages | Where-Object { $_.Value -eq '1.3.6.1.5.5.7.3.3' }).Count)) { throw 'Ce certificat n''a pas l''usage « signature de code ».' }
        }
    }
}

function Get-OTHCertReport($Cert) {
    $dom = 'Signature'
    $size = 0; try { $size = [int]$Cert.PublicKey.Key.KeySize } catch { }
    $codeSign = $true; $hasEku = $false
    foreach ($e in $Cert.Extensions) { if ($e -is [System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension]) { $hasEku = $true; $codeSign = [bool](@($e.EnhancedKeyUsages | Where-Object { $_.Value -eq '1.3.6.1.5.5.7.3.3' }).Count) } }
    $now = Get-Date; $days = [int]($Cert.NotAfter - $now).TotalDays
    $valSt = 'Compliant'; $valD = ''
    if ($Cert.NotAfter -lt $now) { $valSt = 'NonCompliant'; $valD = 'Certificat EXPIRÉ.' } elseif ($Cert.NotBefore -gt $now) { $valSt = 'NonCompliant'; $valD = 'Pas encore valide.' } elseif ($days -lt 30) { $valSt = 'NonCompliant'; $valD = "Expire dans $days jour(s) : à renouveler." }
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Sujet' -Status 'Info' -Current ([string]$Cert.Subject)
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Émetteur' -Status 'Info' -Current ([string]$Cert.Issuer) -Detail $(if ($Cert.Subject -eq $Cert.Issuer) { 'Auto-signé : à distribuer comme certificat de confiance (dossier trust/).' } else { '' })
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Empreintes' -Status 'Info' -Current ("SHA-1 {0} ; SHA-256 {1}" -f $Cert.Thumbprint, (Get-OTHCertFingerprint $Cert))
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Validité' -Status $valSt -Current ('du {0:yyyy-MM-dd} au {1:yyyy-MM-dd}' -f $Cert.NotBefore, $Cert.NotAfter) -Detail ($valD + ' Sans horodatage, les signatures cessent d''être valides à l''expiration.')
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Clé publique' -Status $(if ($size -ge 2048 -or $size -eq 0) { 'Info' } else { 'NonCompliant' }) -Current ("{0} {1} bits" -f $Cert.PublicKey.Oid.FriendlyName, $size) -Detail $(if ($size -gt 0 -and $size -lt 2048) { 'Clé trop courte (2048 bits minimum, 3072 recommandé).' } else { '' })
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Usage' -Status $(if ($codeSign) { 'Info' } else { 'NonCompliant' }) -Current $(if ($codeSign) { 'signature de code' } else { 'sans usage « signature de code »' }) -Detail $(if (-not $hasEku) { 'Aucune restriction d''usage (EKU) : accepté mais déconseillé.' } else { '' })
    New-OTHResult -Domain $dom -Id 'SIG-CERT' -Title 'Clé privée' -Status 'Info' -Current $(if ($Cert.HasPrivateKey) { 'présente (signature possible)' } else { 'absente (vérification seulement)' })
}

# ------------------------------------------------------------
#  Bibliothèque de politiques : manifest.json + signature détachée manifest.json.p7s (CMS)
# ------------------------------------------------------------
function New-OTHManifestFile {
    param([string]$Dir, [string]$Version = '')
    $root = (Resolve-Path -LiteralPath $Dir).Path.TrimEnd('\')
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Name -notin 'manifest.json', 'manifest.json.p7s' })
    if (-not $files.Count) { throw 'Dossier vide : rien à signer.' }
    if ($files.Count -gt 200) { throw 'Trop de fichiers (200 maximum) pour une bibliothèque.' }
    if (-not @($files | Where-Object Extension -eq '.json').Count) { throw 'Aucun fichier .json de politiques dans ce dossier.' }
    if (-not $Version) { $Version = (Get-Date).ToUniversalTime().ToString('yyyy.MM.dd.HHmm') }
    $entries = foreach ($f in $files) { [ordered]@{ path = $f.FullName.Substring($root.Length + 1).Replace('\', '/'); sha256 = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash } }
    $json = [ordered]@{ version = $Version; built_utc = (Get-Date).ToUniversalTime().ToString('o'); files = @($entries) } | ConvertTo-Json -Depth 4
    [IO.File]::WriteAllText((Join-Path $root 'manifest.json'), $json, (New-Object System.Text.UTF8Encoding($true)))
    @{ Count = $files.Count; Version = $Version }
}

function New-OTHCms([byte[]]$Data, $Cert) {
    Add-Type -AssemblyName System.Security
    $ci = New-Object System.Security.Cryptography.Pkcs.ContentInfo (, $Data)
    $cms = New-Object System.Security.Cryptography.Pkcs.SignedCms $ci, $true
    $signer = New-Object System.Security.Cryptography.Pkcs.CmsSigner $Cert
    $signer.IncludeOption = [System.Security.Cryptography.X509Certificates.X509IncludeOption]::EndCertOnly
    $signer.DigestAlgorithm = New-Object System.Security.Cryptography.Oid '2.16.840.1.101.3.4.2.1'    # SHA-256
    $cms.ComputeSignature($signer)
    $cms
}

function Set-OTHManifestSignature {
    param([string]$Dir, $Cert)
    Test-OTHCertUsable $Cert
    $mf = Join-Path $Dir 'manifest.json'
    if (-not (Test-Path -LiteralPath $mf)) { throw 'manifest.json absent : générez-le avant de signer.' }
    $cms = New-OTHCms ([IO.File]::ReadAllBytes($mf)) $Cert
    [IO.File]::WriteAllBytes(($mf + '.p7s'), $cms.Encode())
}

# États : Trusted | Untrusted | Unsigned | Tampered | Expired
function Get-OTHLibrarySignature {
    param([string]$Dir, [string]$TrustDir)
    $mf = Join-Path $Dir 'manifest.json'; $sf = $mf + '.p7s'
    if (-not (Test-Path -LiteralPath $sf)) { return @{ State = 'Unsigned'; Reason = 'aucune signature (manifest.json.p7s absent)' } }
    if (-not (Test-Path -LiteralPath $mf)) { return @{ State = 'Tampered'; Reason = 'manifest.json absent alors qu''une signature existe' } }
    Add-Type -AssemblyName System.Security
    try {
        $data = [IO.File]::ReadAllBytes($mf)
        $v = New-Object System.Security.Cryptography.Pkcs.SignedCms (New-Object System.Security.Cryptography.Pkcs.ContentInfo (, $data)), $true
        $v.Decode([IO.File]::ReadAllBytes($sf))
        $v.CheckSignature($true)
    } catch { return @{ State = 'Tampered'; Reason = 'signature invalide : le manifeste a été modifié' } }
    $m = Test-OTHManifest $Dir
    if (-not $m.Valid) { return @{ State = 'Tampered'; Reason = "contenu différent du manifeste signé : $($m.Reason)" } }
    $c = $v.SignerInfos[0].Certificate
    $info = @{ Signer = [string]$c.Subject; Thumbprint = [string]$c.Thumbprint; NotAfter = $c.NotAfter }
    $now = Get-Date
    if ($c.NotAfter -lt $now -or $c.NotBefore -gt $now) { return $info + @{ State = 'Expired'; Reason = ('certificat du signataire hors validité ({0:yyyy-MM-dd} - {1:yyyy-MM-dd}) ; signature sans horodatage' -f $c.NotBefore, $c.NotAfter) } }
    if (Test-OTHCertTrusted $c $TrustDir) { return $info + @{ State = 'Trusted'; Reason = 'signature valide, signataire de confiance' } }
    $info + @{ State = 'Untrusted'; Reason = 'signature valide mais signataire absent des certificats de confiance (dossier trust/)' }
}

# ------------------------------------------------------------
#  Script : signature Authenticode (sans horodatage externe)
# ------------------------------------------------------------
function Set-OTHScriptSignature {
    param([string]$Path, $Cert)
    if ($Path -notmatch '\.(ps1|psm1|psd1)$' -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Script introuvable ou extension non signable (.ps1 .psm1 .psd1) : $Path" }
    Test-OTHCertUsable $Cert
    $b = [IO.File]::ReadAllBytes($Path)
    $hasBom = ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)
    if (-not $hasBom -and @($b | Where-Object { $_ -gt 127 } | Select-Object -First 1).Count) { throw 'Fichier UTF-8 sans BOM contenant des accents : ajoutez le BOM (charte) avant de signer, sinon la signature serait corrompue.' }
    $r = Set-AuthenticodeSignature -LiteralPath $Path -Certificate $Cert -HashAlgorithm SHA256
    if (-not ([IO.File]::ReadAllText($Path) -match '# SIG # Begin signature block')) { throw "Signature non écrite : $($r.StatusMessage)" }
    $r
}

function Get-OTHScriptSignature {
    param([string]$Path, [string]$TrustDir)
    $s = Get-AuthenticodeSignature -LiteralPath $Path
    $raw = [IO.File]::ReadAllText($Path)
    if ($s.Status -eq 'NotSigned') {
        if ($raw -match '# SIG # Begin signature block') { return @{ State = 'Tampered'; Reason = 'bloc de signature présent mais fichier modifié après signature' } }
        return @{ State = 'Unsigned'; Reason = 'aucune signature Authenticode' }
    }
    if ($s.Status -eq 'HashMismatch') { return @{ State = 'Tampered'; Reason = 'le fichier a été modifié après sa signature' } }
    if ($s.Status -eq 'NotSupportedFileFormat') { throw 'Format de fichier non pris en charge.' }
    $c = $s.SignerCertificate
    if (-not $c) { return @{ State = 'Tampered'; Reason = 'signature illisible' } }
    $info = @{ Signer = [string]$c.Subject; Thumbprint = [string]$c.Thumbprint; NotAfter = $c.NotAfter }
    $now = Get-Date
    if ($c.NotAfter -lt $now -or $c.NotBefore -gt $now) { return $info + @{ State = 'Expired'; Reason = ('certificat du signataire hors validité ({0:yyyy-MM-dd} - {1:yyyy-MM-dd}) ; signature sans horodatage' -f $c.NotBefore, $c.NotAfter) } }
    if ($s.Status -eq 'Valid') { return $info + @{ State = 'Trusted'; Reason = 'signature valide, chaîne approuvée par Windows' } }
    if (Test-OTHCertTrusted $c $TrustDir) { return $info + @{ State = 'Trusted'; Reason = 'signature valide, signataire de confiance (liste trust/)' } }
    $info + @{ State = 'Untrusted'; Reason = 'signature valide mais signataire absent des certificats de confiance (dossier trust/)' }
}

# ------------------------------------------------------------
#  Saisie d'un secret (jamais journalisé, jamais conservé)
# ------------------------------------------------------------
function Read-OTHSecret {
    param([string]$Prompt, [switch]$Confirm)
    if (-not $script:OTH.GuiMode) {
        $a = Read-Host $Prompt -AsSecureString
        if ($Confirm) { $b = Read-Host 'Confirmez' -AsSecureString; if ((Get-OTHPlain $a) -ne (Get-OTHPlain $b)) { throw 'Les deux saisies diffèrent.' } }
        return $a
    }
    Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
    $f = New-Object System.Windows.Forms.Form; $f.Text = 'WerbOTHarden - mot de passe'; $f.FormBorderStyle = 'FixedDialog'; $f.StartPosition = 'CenterParent'
    $f.MinimizeBox = $false; $f.MaximizeBox = $false; $f.ClientSize = New-Object System.Drawing.Size(380, $(if ($Confirm) { 150 } else { 110 }))
    $l = New-Object System.Windows.Forms.Label; $l.Text = $Prompt; $l.Left = 12; $l.Top = 10; $l.Width = 356; $l.Height = 20
    $t1 = New-Object System.Windows.Forms.TextBox; $t1.UseSystemPasswordChar = $true; $t1.Left = 12; $t1.Top = 34; $t1.Width = 356
    $f.Controls.AddRange(@($l, $t1)); $top = 40
    $t2 = $null
    if ($Confirm) { $t2 = New-Object System.Windows.Forms.TextBox; $t2.UseSystemPasswordChar = $true; $t2.Left = 12; $t2.Top = 62; $t2.Width = 356; $f.Controls.Add($t2); $top = 92 }
    $ok = New-Object System.Windows.Forms.Button; $ok.Text = 'OK'; $ok.Left = 212; $ok.Top = $top + 4; $ok.DialogResult = 'OK'
    $ca = New-Object System.Windows.Forms.Button; $ca.Text = 'Annuler'; $ca.Left = 293; $ca.Top = $top + 4; $ca.DialogResult = 'Cancel'
    $f.Controls.AddRange(@($ok, $ca)); $f.AcceptButton = $ok; $f.CancelButton = $ca
    try {
        if ($f.ShowDialog() -ne 'OK' -or -not $t1.Text) { return $null }
        if ($Confirm -and $t1.Text -ne $t2.Text) { throw 'Les deux saisies diffèrent.' }
        $ss = New-Object System.Security.SecureString
        foreach ($ch in $t1.Text.ToCharArray()) { $ss.AppendChar($ch) }
        $ss.MakeReadOnly()
        $ss
    } finally { $t1.Text = ''; if ($t2) { $t2.Text = '' }; $f.Dispose() }
}
function Get-OTHPlain([securestring]$s) {
    $b = [IntPtr]::Zero
    try { $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s); [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { if ($b -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) } }
}

# ------------------------------------------------------------
#  Outil (GUI / CLI) : validation, puis exécution
# ------------------------------------------------------------
function Test-OTHSignParams {
    param([string]$Key, [hashtable]$P)
    $tool = Get-OTHSigTool $Key
    if (-not $tool) { throw "Outil de signature inconnu : $Key" }
    $o = @{}
    foreach ($n in @($tool.Req)) { if ([string]::IsNullOrWhiteSpace([string]$P[$n])) { throw "Paramètre requis : $($script:SigParamLabel[$n])" } }
    foreach ($n in (@($tool.Req) + @($tool.Opt))) {
        $v = ([string]$P[$n]).Trim()
        if ($v -eq '') { continue }
        switch ($n) {
            'Path'       { if ($v.Length -gt 260 -or $v -match '[*?<>|"]') { throw "Chemin invalide : $v" }; $o.Path = $v }
            'Pfx'        { if ($v.Length -gt 260 -or $v -notmatch '\.pfx$' -or $v -match '[*?<>|"]') { throw "Fichier PFX invalide (extension .pfx attendue) : $v" }; $o.Pfx = $v }
            'Thumbprint' { if ($v -notmatch '^[0-9A-Fa-f]{40}$') { throw 'Empreinte invalide (40 caractères hexadécimaux).' }; $o.Thumbprint = $v.ToUpper() }
            { $_ -in 'Purpose', 'Algo', 'Hash', 'Padding', 'Days', 'Org', 'Country', 'San' } { if ($v.Length -gt 400 -or $v -notmatch '^[\p{L}\p{N} ._,;:\-]*$') { throw "Valeur invalide pour $($script:SigParamLabel[$n])" }; $o[$n] = $v }
            'Name'       { if ($v -notmatch '^[\p{L}\p{N} ._\-]{1,60}$') { throw 'Nom de certificat invalide (lettres, chiffres, espace, . _ - ; 60 maximum).' }; $o.Name = $v }
        }
    }
    if ($tool.Opt -contains 'Pfx' -and $tool.Opt -contains 'Thumbprint' -and -not $o.Pfx -and -not $o.Thumbprint) { throw 'Indiquez FICHIER_PFX ou EMPREINTE (certificat du magasin).' }
    if ($o.Pfx -and $o.Thumbprint) { throw 'Indiquez FICHIER_PFX ou EMPREINTE, pas les deux.' }
    $o
}

function New-OTHSigResult($Id, $Title, $Status, $Current = '', $Detail = '', $Expected = '', $Severity = 'low') {
    New-OTHResult -Domain 'Signature' -Id $Id -Title $Title -Status $Status -Current $Current -Expected $Expected -Detail $Detail -Severity $Severity
}

function Get-OTHSigStateRows($Path, $Sig, $What) {
    $names = @{ Trusted = 'SIGNÉ ET DE CONFIANCE'; Untrusted = 'signé, émetteur inconnu'; Unsigned = 'NON SIGNÉ'; Tampered = 'ALTÉRÉ'; Expired = 'signature expirée' }
    $st = if ($Sig.State -eq 'Trusted') { 'Compliant' } else { 'NonCompliant' }
    $sev = if ($Sig.State -eq 'Tampered') { 'high' } elseif ($Sig.State -eq 'Trusted') { 'low' } else { 'medium' }
    $cur = $names[$Sig.State]; if ($Sig.Signer) { $cur += ' ; signataire : ' + $Sig.Signer }
    New-OTHSigResult 'SIG-STATE' ("$What : " + (Split-Path -Leaf $Path)) $st $cur $Sig.Reason 'signé et de confiance' $sev
}

function Invoke-OTHSignTool {
    param([string]$Key, [hashtable]$Params = @{}, [securestring]$Password, [switch]$Apply)
    $p = Test-OTHSignParams $Key $Params
    $out = @()
    switch ($Key) {
        'trustlist' {
            $t = Get-OTHTrustedCerts
            if (-not $t.Count) { return (New-OTHSigResult 'SIG-TRUST' 'Certificats de confiance' 'Info' 'aucun' ('Déposez le certificat public (.cer) du signataire dans le dossier trust/ du paquet. Dossier : ' + $(if (Get-OTHTrustDir) { Get-OTHTrustDir } else { 'introuvable' }))) }
            foreach ($k in ($t.Keys | Sort-Object)) { New-OTHSigResult 'SIG-TRUST' ([string]$t[$k].Subject) 'Info' ('SHA-256 {0} ; expire {1:yyyy-MM-dd} ; source {2}' -f $k, $t[$k].NotAfter, $t[$k].Source) }
            return
        }
        'verify' {
            $path = $p.Path
            if (-not (Test-Path -LiteralPath $path)) { throw "Introuvable : $path" }
            $full = (Resolve-Path -LiteralPath $path).Path
            if (Test-Path -LiteralPath $full -PathType Container) {
                $m = Test-OTHManifest $full
                New-OTHSigResult 'SIG-MANIFEST' ('Manifeste : ' + (Split-Path -Leaf $full)) $(if ($m.Valid) { 'Compliant' } else { 'NonCompliant' }) $(if ($m.Valid) { "valide (v$($m.Version))" } else { $m.Reason }) '' 'manifeste valide' 'medium'
                Get-OTHSigStateRows $full (Get-OTHLibrarySignature $full) 'Bibliothèque'
            } else {
                Get-OTHSigStateRows $full (Get-OTHScriptSignature $full) 'Script'
            }
            return
        }
        'certinfo' {
            $cert = if ($p.Thumbprint) { Get-OTHStoreCert $p.Thumbprint } else { if (-not $Password) { throw 'Mot de passe du PFX requis.' }; Import-OTHPfx $p.Pfx $Password }
            Get-OTHCertReport $cert
            return
        }
        'newcert' {
            if (Test-Path -LiteralPath $p.Pfx) { throw "Fichier déjà existant (écrasement refusé) : $($p.Pfx)" }
            $cerPath = $p.Pfx -replace '\.pfx$', '.cer'
            if (-not $Apply) { return (New-OTHSigResult 'SIG-NEWCERT' 'Création du certificat' 'Info' 'non exécuté (audit)' "Écrirait $($p.Pfx) et $cerPath (aucun ajout au magasin Windows).") }
            if ($script:OTH.DryRun) { return (New-OTHSigResult 'SIG-NEWCERT' 'Création du certificat' 'WouldApply' "$($p.Pfx) + $cerPath" 'Simulation : aucun fichier écrit.') }
            if (-not $Password) { throw 'Mot de passe du PFX requis (12 caractères minimum).' }
            $dd = 730; if ($p.Days) { if (-not [int]::TryParse([string]$p.Days, [ref]$dd) -or $dd -lt 1 -or $dd -gt 3650) { throw 'Validité : nombre de jours entier de 1 à 3650.' } }
            $cert = New-OTHSigningCertificate -Name $p.Name -Days $dd
            $files = Export-OTHSigningCertificate -Cert $cert -PfxPath $p.Pfx -Password $Password
            New-OTHSigResult 'SIG-NEWCERT' 'Certificat créé' 'Applied' ("clé privée : {0} ; certificat public : {1}" -f $files.Pfx, $files.Cer) 'CONSERVEZ le .pfx hors des machines OT et sauvegardez-le : sans lui, plus de signature possible. Distribuez le .cer dans le dossier trust/ des paquets.'
            Get-OTHCertReport $cert
            return
        }
        'gencert' {
            if (Test-Path -LiteralPath $p.Pfx) { throw "Fichier déjà existant (écrasement refusé) : $($p.Pfx)" }
            $spec = @{ Name = $p.Name; Purpose = $p.Purpose; Algo = $p.Algo; Hash = $p.Hash; Padding = $p.Padding; Days = $p.Days; Org = $p.Org; Country = $p.Country; San = $p.San }
            $cs = Test-OTHCertSpec $spec
            $base = $p.Pfx -replace '\.pfx$', ''
            if (-not $Apply) { return (New-OTHSigResult 'CERT-GEN' 'Génération du certificat' 'Info' 'non exécuté (audit)' "Écrirait $($p.Pfx), $base.cer et $base.pem. Demande valide : $($script:CertPurposes[$cs.Purpose]) ; $($script:CertAlgos[$cs.Algo])") }
            if ($script:OTH.DryRun) { return (New-OTHSigResult 'CERT-GEN' 'Génération du certificat' 'WouldApply' "$($p.Pfx) + .cer + .pem" ("Simulation : aucun fichier écrit. Demande valide : " + $script:CertPurposes[$cs.Purpose] + ' ; ' + $script:CertAlgos[$cs.Algo])) }
            if (-not $Password) { throw 'Mot de passe du PFX requis (12 caractères minimum).' }
            $cert = New-OTHCertificate -Spec $spec
            $files = Export-OTHCertificateFiles -Cert $cert -PfxPath $p.Pfx -Password $Password
            New-OTHSigResult 'CERT-GEN' 'Certificat généré' 'Applied' ("clé privée : {0} ; publics : {1} et {2}" -f $files.Pfx, $files.Cer, $files.Pem) 'CONSERVEZ le .pfx hors des machines OT et sauvegardez-le : il contient la clé privée. Distribuez seulement le .cer ou le .pem.'
            Get-OTHGeneratedCertReport $cert $cs
            return
        }
        'sign' {
            $full = (Resolve-Path -LiteralPath $p.Path -ErrorAction Stop).Path
            $isDir = Test-Path -LiteralPath $full -PathType Container
            $what = if ($isDir) { 'bibliothèque (manifest.json + manifest.json.p7s)' } else { 'script (signature Authenticode)' }
            if (-not $Apply) { return (New-OTHSigResult 'SIG-SIGN' ('Signature : ' + (Split-Path -Leaf $full)) 'Info' 'non exécuté (audit)' "Signerait : $what") }
            if ($script:OTH.DryRun) { return (New-OTHSigResult 'SIG-SIGN' ('Signature : ' + (Split-Path -Leaf $full)) 'WouldApply' $what 'Simulation : aucun fichier modifié.') }
            $cert = if ($p.Thumbprint) { Get-OTHStoreCert $p.Thumbprint } else { if (-not $Password) { throw 'Mot de passe du PFX requis.' }; Import-OTHPfx $p.Pfx $Password }
            Test-OTHCertUsable $cert
            if ($isDir) {
                $r = New-OTHManifestFile -Dir $full
                Set-OTHManifestSignature -Dir $full -Cert $cert
                New-OTHSigResult 'SIG-SIGN' ('Bibliothèque signée : ' + (Split-Path -Leaf $full)) 'Applied' ("{0} fichier(s) ; manifeste v{1} ; signataire {2}" -f $r.Count, $r.Version, $cert.Subject)
                Get-OTHSigStateRows $full (Get-OTHLibrarySignature $full) 'Contrôle après signature'
            } else {
                [void](Set-OTHScriptSignature -Path $full -Cert $cert)
                New-OTHSigResult 'SIG-SIGN' ('Script signé : ' + (Split-Path -Leaf $full)) 'Applied' ("signataire {0}" -f $cert.Subject)
                Get-OTHSigStateRows $full (Get-OTHScriptSignature $full) 'Contrôle après signature'
            }
            return
        }
    }
}

#endregion
#region Certificats.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Générateur de certificats AUTO-SIGNÉS à usage choisi (serveur TLS, client TLS, signature de code,
#  courriel, autorité locale), avec choix de l'algorithme de clé, du hachage et du mode de signature.
#  Poste d'ingénierie : la clé privée est écrite dans un .pfx protégé par mot de passe (jamais conservé).
#  ZERO TRACE : aucune clé n'est ajoutée au magasin Windows ; rien n'est écrit sans action explicite.
# ============================================================

$script:CertPurposes = [ordered]@{
    codesign  = 'Signature de code (scripts, exécutables)'
    tlsserver = 'Serveur TLS / HTTPS (nécessite un nom DNS ou une adresse IP)'
    tlsclient = 'Client TLS (authentification d''un poste ou d''un utilisateur)'
    email     = 'Courriel signé / chiffré (S/MIME)'
    ca        = 'Autorité de certification locale (signe d''autres certificats)'
}
$script:CertAlgos = [ordered]@{
    rsa2048 = 'RSA 2048 bits (compatible partout, minimum acceptable)'
    rsa3072 = 'RSA 3072 bits (recommandé pour RSA)'
    rsa4096 = 'RSA 4096 bits (plus lent à générer et à utiliser)'
    p256    = 'ECDSA P-256 (courbe nistP256, rapide, clé courte)'
    p384    = 'ECDSA P-384 (courbe nistP384)'
    p521    = 'ECDSA P-521 (courbe nistP521)'
}
$script:CertHashes = [ordered]@{ sha256 = 'SHA-256 (usage courant)'; sha384 = 'SHA-384'; sha512 = 'SHA-512' }
$script:CertPaddings = [ordered]@{ pkcs1 = 'PKCS#1 v1.5 (classique, compatible partout)'; pss = 'PSS (RSA seulement, plus moderne, moins compatible)' }

function Get-OTHCertOptions { @{ Purposes = $script:CertPurposes; Algos = $script:CertAlgos; Hashes = $script:CertHashes; Paddings = $script:CertPaddings } }

# Valide et normalise une demande de certificat (liste blanche stricte) ; lève une erreur claire sinon
function Test-OTHCertSpec {
    param([hashtable]$S)
    $o = @{}
    $o.Purpose = $(if ($S.Purpose) { ([string]$S.Purpose).ToLower() } else { 'codesign' })
    $o.Algo = $(if ($S.Algo) { ([string]$S.Algo).ToLower() } else { 'rsa3072' })
    $o.Hash = $(if ($S.Hash) { ([string]$S.Hash).ToLower() } else { 'sha256' })
    $o.Padding = $(if ($S.Padding) { ([string]$S.Padding).ToLower() } else { 'pkcs1' })
    if (-not $script:CertPurposes.Contains($o.Purpose)) { throw "Usage inconnu : $($o.Purpose) (valeurs : $($script:CertPurposes.Keys -join ', '))" }
    if (-not $script:CertAlgos.Contains($o.Algo)) { throw "Algorithme inconnu : $($o.Algo) (valeurs : $($script:CertAlgos.Keys -join ', '))" }
    if (-not $script:CertHashes.Contains($o.Hash)) { throw "Hachage inconnu : $($o.Hash) (SHA-1 et MD5 sont refusés ; valeurs : $($script:CertHashes.Keys -join ', '))" }
    if (-not $script:CertPaddings.Contains($o.Padding)) { throw "Mode de signature inconnu : $($o.Padding) (valeurs : pkcs1, pss)" }
    $isRsa = $o.Algo -like 'rsa*'
    if ($o.Padding -eq 'pss' -and -not $isRsa) { throw 'Le mode PSS ne concerne que RSA : avec ECDSA il n''y a pas de mode à choisir.' }
    if ($o.Padding -eq 'pss' -and $o.Purpose -eq 'codesign') { throw 'Signature de code : le mode PSS n''est pas reconnu par Windows (Authenticode). Choisissez PKCS#1 v1.5.' }
    $days = 730
    if ($null -ne $S.Days -and [string]$S.Days -ne '') { if (-not [int]::TryParse([string]$S.Days, [ref]$days)) { throw 'Validité : nombre de jours entier attendu.' } }
    if ($days -lt 1 -or $days -gt 3650) { throw 'Validité : 1 à 3650 jours.' }
    $o.Days = $days
    $cn = ([string]$S.Name).Trim()
    if ($cn -notmatch '^[\p{L}\p{N} ._\-]{1,64}$') { throw 'Nom (CN) invalide : lettres, chiffres, espace, . _ - ; 64 caractères maximum.' }
    $o.Name = $cn
    $org = ([string]$S.Org).Trim()
    if ($org -ne '' -and $org -notmatch '^[\p{L}\p{N} ._\-]{1,64}$') { throw 'Organisation invalide : lettres, chiffres, espace, . _ - ; 64 caractères maximum.' }
    $o.Org = $org
    $cc = ([string]$S.Country).Trim().ToUpper()
    if ($cc -ne '' -and $cc -notmatch '^[A-Z]{2}$') { throw 'Pays : code à 2 lettres (ex. FR).' }
    $o.Country = $cc
    $dns = @(); $ips = @()
    foreach ($item in @(([string]$S.San) -split '[,; ]+' | Where-Object { $_ })) {
        $ip = $null
        if ([System.Net.IPAddress]::TryParse($item, [ref]$ip)) { $ips += $ip.ToString() }
        elseif ($item -match '^[A-Za-z0-9]([A-Za-z0-9\-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9\-]{0,61}[A-Za-z0-9])?)*$' -and $item.Length -le 253) { $dns += $item.ToLower() }
        else { throw "Nom alternatif invalide : $item (nom DNS ou adresse IP ; séparés par virgule)." }
    }
    if (($dns.Count + $ips.Count) -gt 20) { throw 'Noms alternatifs : 20 maximum.' }
    if ($o.Purpose -eq 'tlsserver' -and -not ($dns.Count + $ips.Count)) {
        if ($cn -match '^[A-Za-z0-9]([A-Za-z0-9\-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9\-]{0,61}[A-Za-z0-9])?)*$') { $dns += $cn.ToLower() }
        else { throw 'Serveur TLS : indiquez au moins un nom DNS ou une adresse IP (les navigateurs ignorent le CN seul).' }
    }
    if (($dns.Count + $ips.Count) -and $o.Purpose -in @('codesign', 'ca')) { throw 'Les noms alternatifs (DNS / IP) ne servent que pour un serveur ou un client TLS.' }
    $o.Dns = $dns; $o.Ips = $ips
    $o
}

function Get-OTHCertDn($O) {
    $parts = @("CN=$($O.Name)")
    if ($O.Org) { $parts += "O=$($O.Org)" }
    if ($O.Country) { $parts += "C=$($O.Country)" }
    $parts -join ', '
}

# Génère le certificat auto-signé EN MÉMOIRE (aucun magasin Windows, aucun fichier)
function New-OTHCertificate {
    param([hashtable]$Spec)
    $o = Test-OTHCertSpec $Spec
    if (-not ('System.Security.Cryptography.X509Certificates.CertificateRequest' -as [type])) { throw 'Création de certificat impossible : .NET Framework 4.7.2 minimum requis (Windows 10 / Server 2016 ou ultérieur).' }
    $x = 'System.Security.Cryptography.X509Certificates'
    $hn = (New-Object System.Security.Cryptography.HashAlgorithmName ($o.Hash.ToUpper()))
    $isRsa = $o.Algo -like 'rsa*'
    if ($isRsa) {
        $key = [System.Security.Cryptography.RSA]::Create([int]($o.Algo -replace '\D', ''))
        $pad = $(if ($o.Padding -eq 'pss') { [System.Security.Cryptography.RSASignaturePadding]::Pss } else { [System.Security.Cryptography.RSASignaturePadding]::Pkcs1 })
        $req = New-Object "$x.CertificateRequest" (Get-OTHCertDn $o), $key, $hn, $pad
    } else {
        $curve = [System.Security.Cryptography.ECCurve]::CreateFromFriendlyName(@{ p256 = 'nistP256'; p384 = 'nistP384'; p521 = 'nistP521' }[$o.Algo])
        $key = [System.Security.Cryptography.ECDsa]::Create($curve)
        $req = New-Object "$x.CertificateRequest" (Get-OTHCertDn $o), $key, $hn
    }
    $ku = [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]
    $eku = $null; $flags = $null; $isCa = $false
    switch ($o.Purpose) {
        'codesign'  { $flags = $ku::DigitalSignature; $eku = '1.3.6.1.5.5.7.3.3' }
        'tlsserver' { $flags = $(if ($isRsa) { $ku::DigitalSignature -bor $ku::KeyEncipherment } else { $ku::DigitalSignature }); $eku = '1.3.6.1.5.5.7.3.1' }
        'tlsclient' { $flags = $ku::DigitalSignature; $eku = '1.3.6.1.5.5.7.3.2' }
        'email'     { $flags = $(if ($isRsa) { $ku::DigitalSignature -bor $ku::NonRepudiation -bor $ku::KeyEncipherment } else { $ku::DigitalSignature -bor $ku::NonRepudiation }); $eku = '1.3.6.1.5.5.7.3.4' }
        'ca'        { $flags = $ku::KeyCertSign -bor $ku::CrlSign; $isCa = $true }
    }
    if ($isCa) { $req.CertificateExtensions.Add((New-Object "$x.X509BasicConstraintsExtension" $true, $true, 0, $true)) }
    else { $req.CertificateExtensions.Add((New-Object "$x.X509BasicConstraintsExtension" $false, $false, 0, $true)) }
    $req.CertificateExtensions.Add((New-Object "$x.X509KeyUsageExtension" $flags, $true))
    if ($eku) {
        $oids = New-Object System.Security.Cryptography.OidCollection
        [void]$oids.Add((New-Object System.Security.Cryptography.Oid $eku))
        $req.CertificateExtensions.Add((New-Object "$x.X509EnhancedKeyUsageExtension" $oids, $false))
    }
    $req.CertificateExtensions.Add((New-Object "$x.X509SubjectKeyIdentifierExtension" $req.PublicKey, $false))
    if ($o.Dns.Count -or $o.Ips.Count) {
        $sb = New-Object "$x.SubjectAlternativeNameBuilder"
        foreach ($d in $o.Dns) { $sb.AddDnsName($d) }
        foreach ($i in $o.Ips) { $sb.AddIpAddress([System.Net.IPAddress]::Parse($i)) }
        $req.CertificateExtensions.Add($sb.Build($false))
    }
    $from = [DateTimeOffset]::UtcNow.AddMinutes(-5)
    $to = [DateTimeOffset]::UtcNow.AddDays($o.Days)
    $req.CreateSelfSigned($from, $to)
}

# .pfx (clé privée, mot de passe >= 12 caractères) + .cer (DER) + .pem (texte) ; refuse d'écraser
function Export-OTHCertificateFiles {
    param($Cert, [string]$PfxPath, [securestring]$Password)
    $r = Export-OTHSigningCertificate -Cert $Cert -PfxPath $PfxPath -Password $Password
    $pem = $PfxPath -replace '\.pfx$', '.pem'
    if (Test-Path -LiteralPath $pem) { throw "Fichier déjà existant (écrasement refusé) : $pem" }
    $b64 = [Convert]::ToBase64String($Cert.RawData)
    $lines = for ($i = 0; $i -lt $b64.Length; $i += 64) { $b64.Substring($i, [Math]::Min(64, $b64.Length - $i)) }
    [IO.File]::WriteAllText($pem, ("-----BEGIN CERTIFICATE-----`n" + ($lines -join "`n") + "`n-----END CERTIFICATE-----`n"), (New-Object System.Text.UTF8Encoding($false)))
    @{ Pfx = $r.Pfx; Cer = $r.Cer; Pem = $pem }
}

function Get-OTHGeneratedCertReport($Cert, $O) {
    $x = 'System.Security.Cryptography.X509Certificates'
    $keyDesc = $(if ($O.Algo -like 'rsa*') { 'RSA {0} bits, signature {1}' -f ($O.Algo -replace '\D', ''), $(if ($O.Padding -eq 'pss') { 'PSS' } else { 'PKCS#1 v1.5' }) } else { 'ECDSA ' + $O.Algo.ToUpper().Replace('P', 'P-') })
    $san = @($O.Dns) + @($O.Ips)
    New-OTHSigResult 'CERT-GEN' 'Sujet' 'Info' ([string]$Cert.Subject)
    New-OTHSigResult 'CERT-GEN' 'Usage' 'Info' $script:CertPurposes[$O.Purpose] $(if ($O.Purpose -eq 'ca') { 'Autorité locale : protégez sa clé comme un secret majeur ; elle peut signer des certificats acceptés par tous ceux qui lui font confiance.' } else { '' })
    New-OTHSigResult 'CERT-GEN' 'Clé et signature' 'Info' ("{0} ; hachage {1}" -f $keyDesc, $O.Hash.ToUpper().Replace('SHA', 'SHA-'))
    if ($san.Count) { New-OTHSigResult 'CERT-GEN' 'Noms alternatifs' 'Info' ($san -join ', ') }
    New-OTHSigResult 'CERT-GEN' 'Validité' 'Info' ('du {0:yyyy-MM-dd} au {1:yyyy-MM-dd} ({2} jours)' -f $Cert.NotBefore, $Cert.NotAfter, $O.Days)
    New-OTHSigResult 'CERT-GEN' 'Empreintes' 'Info' ("SHA-1 {0} ; SHA-256 {1}" -f $Cert.Thumbprint, (Get-OTHCertFingerprint $Cert))
}

#endregion
#region Settings.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Fenêtre « Paramètres » : réglages globaux de la SESSION, séparés du menu d'actions.
#    - Bibliothèque de politiques : profil, dossier, mode de confiance, acceptation du non signé
#    - Signature et confiance : certificat, vérification, signature (voir Signature.ps1)
#  ZERO TRACE : les réglages vivent en mémoire pour la durée de la session ; rien n'est enregistré
#  automatiquement (aucun fichier de configuration, aucun historique de fichiers récents).
# ============================================================

function Get-OTHDefaultSettings {
    @{ Profile = 'standard'; LibPath = ''; Unsigned = $false; Trust = 'soft' }
}

# Réglages de la session (créés par Start-OTHGui, consultés par les actions)
$script:settings = Get-OTHDefaultSettings

function Get-OTHSettingsSummary {
    $s = $script:settings
    'Paramètres actifs : profil {0} · bibliothèque {1} · confiance {2}{3}' -f $s.Profile, $(if ($s.LibPath) { $s.LibPath } else { '(fournie avec l''outil)' }), $(if ($s.Trust -eq 'strict') { 'stricte' } else { 'souple' }), $(if ($s.Unsigned) { ' · non signé accepté' } else { '' })
}

function Show-OTHSettings {
    param($Owner)
    Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
    $mono = New-Object System.Drawing.Font('Consolas', 10)
    $bold = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    $st = $script:settings

    function New-Lbl($parent, [string]$text, [int]$x, [int]$y, [int]$w = 780, [int]$h = 20, [bool]$isBold = $false) {
        $l = New-Object System.Windows.Forms.Label; $l.Text = $text; $l.Left = $x; $l.Top = $y; $l.Width = $w; $l.Height = $h
        if ($isBold) { $l.Font = $bold }
        $parent.Controls.Add($l); $l
    }
    function New-Tb($parent, [int]$x, [int]$y, [int]$w) {
        $t = New-Object System.Windows.Forms.TextBox; $t.Left = $x; $t.Top = $y; $t.Width = $w
        $parent.Controls.Add($t); $t
    }
    function New-Btn($parent, [string]$text, [int]$x, [int]$y, [int]$w = 110) {
        $b = New-Object System.Windows.Forms.Button; $b.Text = $text; $b.Left = $x; $b.Top = $y; $b.Width = $w; $b.Height = 28
        $parent.Controls.Add($b); $b
    }
    function New-Out($parent, [int]$h = 290) {
        $t = New-Object System.Windows.Forms.TextBox; $t.Multiline = $true; $t.ReadOnly = $true; $t.Font = $mono; $t.ScrollBars = 'Both'; $t.WordWrap = $false
        $t.BackColor = [System.Drawing.Color]::Black; $t.ForeColor = [System.Drawing.Color]::LightGreen
        $t.Dock = 'Bottom'; $t.Height = $h
        $parent.Controls.Add($t); $t
    }

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Paramètres - $($script:OTH.Product)"; $dlg.Size = New-Object System.Drawing.Size(860, 780); $dlg.MinimumSize = New-Object System.Drawing.Size(800, 780)
    $dlg.StartPosition = 'CenterParent'; $dlg.ShowInTaskbar = $false
    $tabs = New-Object System.Windows.Forms.TabControl; $tabs.Dock = 'Fill'
    $bottom = New-Object System.Windows.Forms.Panel; $bottom.Dock = 'Bottom'; $bottom.Height = 44
    $btnClose = New-Object System.Windows.Forms.Button; $btnClose.Text = 'Appliquer et fermer'; $btnClose.Dock = 'Right'; $btnClose.Width = 170
    $btnClose.DialogResult = 'OK'
    $note = New-Object System.Windows.Forms.Label; $note.Dock = 'Fill'; $note.TextAlign = 'MiddleLeft'; $note.Text = '  Réglages valables pour cette session : rien n''est enregistré sur le disque.'
    $bottom.Controls.Add($note); $bottom.Controls.Add($btnClose); $dlg.AcceptButton = $btnClose
    $dlg.Controls.Add($tabs); $dlg.Controls.Add($bottom)

    # ====================== Onglet 1 : bibliothèque de politiques ======================
    $t1 = New-Object System.Windows.Forms.TabPage 'Bibliothèque de politiques'
    [void](New-Lbl $t1 'Profil de durcissement' 14 14 300 20 $true)
    $cbProf = New-Object System.Windows.Forms.ComboBox; $cbProf.DropDownStyle = 'DropDownList'; $cbProf.Left = 14; $cbProf.Top = 36; $cbProf.Width = 180
    [void]$cbProf.Items.AddRange(@('safe', 'standard', 'strict')); $cbProf.SelectedItem = $st.Profile; if (-not $cbProf.SelectedItem) { $cbProf.SelectedItem = 'standard' }
    $t1.Controls.Add($cbProf)
    [void](New-Lbl $t1 'safe : changements minimaux  ·  standard : recommandé  ·  strict : maximal, impact OT plus élevé' 210 40 600)

    [void](New-Lbl $t1 'Dossier de la bibliothèque de politiques (vide = bibliothèque fournie avec l''outil)' 14 76 700 20 $true)
    $tbLib = New-Tb $t1 14 98 590; $tbLib.Text = $st.LibPath
    $btnLib = New-Btn $t1 'Parcourir…' 616 96 110

    [void](New-Lbl $t1 'Mode de confiance' 14 138 300 20 $true)
    $cbTrust = New-Object System.Windows.Forms.ComboBox; $cbTrust.DropDownStyle = 'DropDownList'; $cbTrust.Left = 14; $cbTrust.Top = 160; $cbTrust.Width = 180
    [void]$cbTrust.Items.AddRange(@('souple', 'strict')); $cbTrust.SelectedItem = $(if ($st.Trust -eq 'strict') { 'strict' } else { 'souple' })
    $t1.Controls.Add($cbTrust)
    [void](New-Lbl $t1 'souple : un fichier non signé reste utilisable après confirmation  ·  strict : refuse tout ce qui n''est pas signé de confiance' 210 164 620)

    $chkUns = New-Object System.Windows.Forms.CheckBox; $chkUns.Left = 14; $chkUns.Top = 198; $chkUns.Width = 800; $chkUns.Checked = [bool]$st.Unsigned
    $chkUns.Text = 'Bibliothèque non signée : j''accepte de l''appliquer (confirmation explicite, mention dans le rapport)'
    $t1.Controls.Add($chkUns)

    $btnVerLib = New-Btn $t1 'Vérifier la signature de cette bibliothèque' 14 232 330
    [void](New-Lbl $t1 'Lecture seule. Voir le guide « Signature et confiance » (onglet suivant, bouton ? Guide).' 356 238 460)
    $out1 = New-Out $t1 120

    # Bibliothèques disponibles dans le dossier choisi (lecture seule)
    $lblList = New-Lbl $t1 'Bibliothèques disponibles' 14 272 450 20 $true
    $lblList.AutoEllipsis = $true
    $btnEdit = New-Btn $t1 'Modifier…' 470 266 82
    $btnNew = New-Btn $t1 'Nouveau…' 556 266 82
    $btnOpen = New-Btn $t1 'Ouvrir…' 642 266 72
    $btnRefresh = New-Btn $t1 'Actualiser' 718 266 96
    $lv = New-Object System.Windows.Forms.ListView
    $lv.View = 'Details'; $lv.FullRowSelect = $true; $lv.GridLines = $true; $lv.MultiSelect = $false; $lv.HideSelection = $false
    $lv.Left = 14; $lv.Top = 296; $lv.Width = 800; $lv.Height = 190
    foreach ($c in @(@('Fichier', 190), @('Bibliothèque', 140), @('Version', 60), @('Politiques', 70), @('OS', 70), @('État', 250))) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $t1.Controls.Add($lv)
    $script:libItems = @()
    $tabs.TabPages.Add($t1)

    # ====================== Onglet 2 : signature et confiance ======================
    $t2 = New-Object System.Windows.Forms.TabPage 'Signature et confiance'
    $warn = New-Lbl $t2 'La signature et la création de certificat se font sur un POSTE D''INGÉNIERIE, jamais sur une machine OT. La vérification est possible partout.' 14 8 800 36 $true
    $warn.ForeColor = [System.Drawing.Color]::DarkRed

    [void](New-Lbl $t2 'Fichier PFX = un NOM DE FICHIER (ex. C:\cles\usine.pfx). Créer : tapez un nouveau nom. Signer / Infos : choisissez le fichier existant.' 14 50 800 20)
    $tbPfx = New-Tb $t2 14 70 590; $btnPfx = New-Btn $t2 'Parcourir…' 616 68 110
    [void](New-Lbl $t2 'ou empreinte (40 caractères hex) d''un certificat déjà installé dans Windows (à la place du PFX ; facultatif)' 14 104 800 20)
    $tbThumb = New-Tb $t2 14 124 590
    [void](New-Lbl $t2 'Nom du certificat = un texte (ex. Site Usine-3)' 14 158 390 20)
    $tbName = New-Tb $t2 14 178 380
    [void](New-Lbl $t2 'Validité (jours ; 730 = 2 ans ; 1 à 3650)' 420 158 380 20)
    $tbDaysSig = New-Tb $t2 420 178 100; $tbDaysSig.Text = '730'
    [void](New-Lbl $t2 'À vérifier ou signer : un FICHIER script (bouton Fichier…) ou un DOSSIER de bibliothèque (bouton Dossier…), jamais un .json seul' 14 212 800 20)
    $tbPath = New-Tb $t2 14 232 470; $btnFile = New-Btn $t2 'Fichier…' 496 230 100; $btnDir = New-Btn $t2 'Dossier…' 604 230 100

    $chkSim = New-Object System.Windows.Forms.CheckBox; $chkSim.Left = 14; $chkSim.Top = 266; $chkSim.Width = 500; $chkSim.Checked = $true; $chkSim.Text = 'Simulation (rien n''est écrit : coche = prévisualisation)'
    $t2.Controls.Add($chkSim)
    $bV = New-Btn $t2 'Vérifier' 14 296 100; $bI = New-Btn $t2 'Infos certificat' 120 296 120; $bT = New-Btn $t2 'Confiance' 246 296 100
    $bN = New-Btn $t2 'Créer un certificat' 352 296 140; $bS = New-Btn $t2 'Signer' 498 296 90; $bG = New-Btn $t2 '? Guide' 594 296 90
    $out2 = New-Out $t2
    $tabs.TabPages.Add($t2)

    # ====================== Onglet 3 : certificats auto-signés (usage libre) ======================
    $t3 = New-Object System.Windows.Forms.TabPage 'Certificats auto-signés'
    $w3 = New-Lbl $t3 'Génère un certificat auto-signé pour un AUTRE besoin que les livrables (serveur HTTPS, client, courriel, autorité locale). Poste d''ingénierie uniquement : la clé privée est écrite dans un .pfx protégé par mot de passe. Aucune clé n''est ajoutée à Windows.' 14 8 800 36 $true
    $w3.ForeColor = [System.Drawing.Color]::DarkRed
    $co = Get-OTHCertOptions
    function New-Cb($parent, $items, [int]$x, [int]$y, [int]$w, [string]$sel, [bool]$desc = $false) {
        $c = New-Object System.Windows.Forms.ComboBox; $c.DropDownStyle = 'DropDownList'; $c.Left = $x; $c.Top = $y; $c.Width = $w
        foreach ($k in $items.Keys) { [void]$c.Items.Add($(if ($desc) { "$k  -  $($items[$k])" } else { $k })) }
        $c.SelectedIndex = [Array]::IndexOf(@($items.Keys), $sel); $parent.Controls.Add($c); $c
    }
    function Get-CbKey($c) { ([string]$c.SelectedItem -split '  -  ')[0] }
    [void](New-Lbl $t3 'À quoi servira le certificat ?' 14 48 380 20)
    $cbPurp = New-Cb $t3 $co.Purposes 14 68 746 'tlsserver' $true
    $lblPurp = New-Lbl $t3 '' 14 94 800 18
    [void](New-Lbl $t3 'Algorithme de clé' 14 118 380 20)
    $cbAlgo = New-Cb $t3 $co.Algos 14 138 380 'rsa3072' $true
    [void](New-Lbl $t3 'Hachage de la signature' 420 118 200 20)
    $cbHash = New-Cb $t3 $co.Hashes 420 138 160 'sha256'
    [void](New-Lbl $t3 'Mode RSA' 600 118 200 20)
    $cbPad = New-Cb $t3 $co.Paddings 600 138 160 'pkcs1'
    $lblAlgo = New-Lbl $t3 '' 14 164 800 18
    [void](New-Lbl $t3 'Nom (CN) : texte libre, ex. srv-supervision' 14 188 380 20)
    $tbCn = New-Tb $t3 14 208 380
    [void](New-Lbl $t3 'Validité (jours, 1 à 3650)' 420 188 200 20)
    $tbDays = New-Tb $t3 420 208 100; $tbDays.Text = '730'
    [void](New-Lbl $t3 'Organisation (facultatif)' 14 236 380 20)
    $tbOrg = New-Tb $t3 14 256 380
    [void](New-Lbl $t3 'Pays (2 lettres, facultatif)' 420 236 200 20)
    $tbCc = New-Tb $t3 420 256 100
    [void](New-Lbl $t3 'Noms du serveur : DNS ou adresses IP, séparés par des virgules (serveur / client TLS), ex. srv.local, 10.0.0.5' 14 284 800 20)
    $tbSan = New-Tb $t3 14 304 746
    [void](New-Lbl $t3 'Fichier PFX à créer = un NOUVEAU nom de fichier (le .cer et le .pem sont créés à côté, même nom)' 14 332 800 20)
    $tbOut = New-Tb $t3 14 352 640; $btnOut = New-Btn $t3 'Parcourir…' 664 350 100
    $chkSim3 = New-Object System.Windows.Forms.CheckBox; $chkSim3.Left = 14; $chkSim3.Top = 382; $chkSim3.Width = 500; $chkSim3.Checked = $true; $chkSim3.Text = 'Simulation (rien n''est écrit : coche = prévisualisation)'
    $t3.Controls.Add($chkSim3)
    $bGen = New-Btn $t3 'Générer le certificat' 14 410 170; $bG3 = New-Btn $t3 '? Guide' 192 410 90
    $out3 = New-Out $t3 130
    $tabs.TabPages.Add($t3)

    # ---------------- Comportements ----------------
    function Out-S($box, [string]$text) { $box.AppendText("[$(Get-Date -Format 'HH:mm:ss')] $text`r`n`r`n") }

    # Liste des bibliothèques du dossier choisi (lecture seule : rien n'est écrit, rien n'est appliqué)
    function Update-LibList {
        $lv.Items.Clear(); $script:libItems = @(); $out1.Clear()
        $dir = $tbLib.Text.Trim(); $isDefault = $false
        if (-not $dir) { $dir = Resolve-OTHPolicyDir $null; $isDefault = $true }
        $script:libDirCur = $dir
        if (-not $dir) { $lblList.Text = 'Bibliothèques disponibles : aucun dossier de politiques trouvé'; return }
        try {
            $items = @(Get-OTHLibraryList $dir)
            $sig = Get-OTHLibrarySignature $dir
            $sigNames = @{ Trusted = 'signée et de confiance'; Untrusted = 'signée, émetteur inconnu'; Unsigned = 'non signée'; Tampered = 'ALTÉRÉE'; Expired = 'signature expirée' }
            $lblList.Text = ('Bibliothèques disponibles : {0} fichier(s) · {1} · {2}' -f $items.Count, $(if ($isDefault) { 'dossier fourni avec l''outil' } else { $dir }), $sigNames[$sig.State])
        } catch { $lblList.Text = 'Bibliothèques disponibles : ' + $_.Exception.Message; return }
        $script:libItems = $items
        foreach ($i in $items) {
            $li = New-Object System.Windows.Forms.ListViewItem([string]$i.File)
            foreach ($v in @($i.Library, $i.Version, [string]$i.Count, $i.Os, $i.State)) { [void]$li.SubItems.Add([string]$v) }
            if (-not $i.Valid) { $li.ForeColor = [System.Drawing.Color]::DarkRed }
            $li.Tag = $i
            [void]$lv.Items.Add($li)
        }
        if (-not $items.Count) { Out-S $out1 'Aucun fichier .json de politiques dans ce dossier.' }
    }
    $lv.Add_SelectedIndexChanged({
        if ($lv.SelectedItems.Count -ne 1) { return }
        $i = $lv.SelectedItems[0].Tag
        $t = "Fichier : $($i.File)`r`nBibliothèque : $($i.Library) $(if ($i.Version) { 'v' + $i.Version })`r`n$($i.Description)`r`nPolitiques : $($i.Count)  ($($i.Profiles))`r`nÉtat : $($i.State)"
        foreach ($e in @($i.Errors | Select-Object -First 15)) { $t += "`r`n  - $e" }
        if (@($i.Errors).Count -gt 15) { $t += "`r`n  ... (+$(@($i.Errors).Count - 15) autre(s))" }
        $out1.Text = $t
    })
    $btnRefresh.Add_Click({ Update-LibList })
    # Éditeur de fichiers par formulaires (Editor.ps1) : modifier le fichier sélectionné, en créer un, ouvrir un fichier .json
    function Start-LibEditor([string]$Path, [string]$Kind) {
        try { Show-OTHEditor -Owner $dlg -Path $Path -Kind $Kind }
        catch { [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Éditeur', 'OK', 'Warning') }
        Update-LibList
    }
    $btnEdit.Add_Click({
        if ($lv.SelectedItems.Count -ne 1) { [void][System.Windows.Forms.MessageBox]::Show('Sélectionnez d''abord un fichier dans la liste.', 'Éditeur', 'OK', 'Information'); return }
        Start-LibEditor (Join-Path $script:libDirCur ([string]$lv.SelectedItems[0].Tag.File)) ''
    })
    $menuNew = New-Object System.Windows.Forms.ContextMenuStrip
    $miPol = $menuNew.Items.Add('Nouvelle bibliothèque de politiques'); $miLnk = $menuNew.Items.Add('Nouveau jeu de liaisons (test de liaison)')
    $miPol.Add_Click({ Start-LibEditor '' 'policies' }); $miLnk.Add_Click({ Start-LibEditor '' 'links' })
    $btnNew.Add_Click({ $menuNew.Show($btnNew, 0, $btnNew.Height) })
    $btnOpen.Add_Click({
        $d = New-Object System.Windows.Forms.OpenFileDialog; $d.Filter = 'Fichier JSON (*.json)|*.json'; $d.Title = 'Ouvrir une bibliothèque de politiques ou un jeu de liaisons'
        if ($d.ShowDialog() -eq 'OK') { Start-LibEditor $d.FileName '' }
    })
    $tbLib.Add_Leave({ Update-LibList })
    $btnLib.Add_Click({
        $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = 'Dossier de la bibliothèque de politiques'
        if ($tbLib.Text -and (Test-Path -LiteralPath $tbLib.Text -PathType Container)) { $d.SelectedPath = $tbLib.Text }
        if ($d.ShowDialog() -eq 'OK') { $tbLib.Text = $d.SelectedPath; Update-LibList }
    })
    $btnPfx.Add_Click({
        $d = New-Object System.Windows.Forms.OpenFileDialog; $d.Filter = 'Certificat PFX (*.pfx)|*.pfx'; $d.CheckFileExists = $false; $d.Title = 'Fichier PFX (existant, ou nouveau nom pour « Créer un certificat »)'
        if ($d.ShowDialog() -eq 'OK') { $tbPfx.Text = $d.FileName }
    })
    $btnFile.Add_Click({
        $d = New-Object System.Windows.Forms.OpenFileDialog; $d.Filter = 'Scripts PowerShell (*.ps1;*.psm1;*.psd1)|*.ps1;*.psm1;*.psd1'
        if ($d.ShowDialog() -eq 'OK') { $tbPath.Text = $d.FileName }
    })
    $btnDir.Add_Click({
        $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = 'Dossier de bibliothèque de politiques'
        if ($d.ShowDialog() -eq 'OK') { $tbPath.Text = $d.SelectedPath }
    })

    # Vérification de la bibliothèque choisie (lecture seule)
    $btnVerLib.Add_Click({
        try {
            $dir = $tbLib.Text.Trim(); if (-not $dir) { $dir = Resolve-OTHPolicyDir $null }
            if (-not $dir) { throw 'Aucune bibliothèque trouvée.' }
            Out-S $out1 ("Signature de : $dir`r`n" + (Format-OTHResultsText @(Invoke-OTHSignTool -Key 'verify' -Params @{ Path = $dir })))
        } catch { Out-S $out1 "ERREUR : $($_.Exception.Message)" }
    })

    # Actions de signature : validation AVANT toute saisie de mot de passe ou écriture
    function Invoke-SigAction([string]$key, [hashtable]$spOver = $null, $outBox = $null, $simBox = $null) {
        if (-not $outBox) { $outBox = $out2 }; if (-not $simBox) { $simBox = $chkSim }
        $dlg.Cursor = 'WaitCursor'
        $prevDry = $script:OTH.DryRun
        try {
            $tool = Get-OTHSigTool $key
            $sp = @{ Path = $tbPath.Text; Thumbprint = $tbThumb.Text; Pfx = $tbPfx.Text; Name = $tbName.Text; Days = $tbDaysSig.Text }
            if ($spOver) { $sp = $spOver }
            $so = Test-OTHSignParams $key $sp
            $script:OTH.DryRun = $simBox.Checked
            $live = [bool]$tool.Mutating -and -not $script:OTH.DryRun
            $pw = $null
            if ($tool.NeedsSecret -and $so.Pfx -and -not $script:OTH.DryRun -and ($key -eq 'certinfo' -or $live)) {
                $pw = Read-OTHSecret $(if ($key -in 'newcert', 'gencert') { 'Choisissez le mot de passe du PFX (12 caractères minimum)' } else { 'Mot de passe du PFX' }) -Confirm:($key -in 'newcert', 'gencert')
                if (-not $pw) { return }
            }
            if ($live -and [System.Windows.Forms.MessageBox]::Show("$($tool.Name) : des fichiers vont être écrits ou modifiés.`nÀ faire sur un poste d'ingénierie, pas sur une machine OT.`n`nContinuer ?", 'Confirmation', 'YesNo', 'Warning') -ne 'Yes') { return }
            $res = @(Invoke-OTHSignTool -Key $key -Params $sp -Password $pw -Apply:([bool]$tool.Mutating))
            Out-S $outBox ("$($tool.Name)`r`n" + (Format-OTHResultsText $res))
        } catch { Out-S $outBox "ERREUR : $($_.Exception.Message)" }
        finally { $script:OTH.DryRun = $prevDry; $dlg.Cursor = 'Default' }
    }
    $bV.Add_Click({ Invoke-SigAction 'verify' })
    $bI.Add_Click({ Invoke-SigAction 'certinfo' })
    $bT.Add_Click({ Invoke-SigAction 'trustlist' })
    $bN.Add_Click({ Invoke-SigAction 'newcert' })
    $bS.Add_Click({ Invoke-SigAction 'sign' })
    $bG.Add_Click({ Show-OTHGuideWindow -Owner $dlg -Title 'Signature et confiance' -Text ((Get-OTHGuideText '09-signature-et-confiance') -replace "`r?`n", "`n") })


    # Onglet 3 : aide contextuelle selon le choix
    $purpHelp = @{
        codesign = 'Pour signer des scripts ou exécutables. Mode RSA : PKCS#1 uniquement (Windows ne lit pas PSS). Pas de noms de serveur.'
        tlsserver = 'Pour un serveur HTTPS ou un service TLS. Les navigateurs exigent un nom DNS ou une IP ci-dessous (le CN seul est ignoré).'
        tlsclient = 'Pour authentifier un poste ou un utilisateur auprès d''un serveur (TLS mutuel).'
        email = 'Pour signer ou chiffrer des courriels (S/MIME).'
        ca = 'Autorité locale : signe d''autres certificats. Sa clé est un secret majeur ; ne la mettez jamais sur une machine OT.'
    }
    function Update-Cert3Help {
        $lblPurp.Text = $purpHelp[(Get-CbKey $cbPurp)]
        $isRsa = ((Get-CbKey $cbAlgo)) -like 'rsa*'
        $cbPad.Enabled = $isRsa -and ((Get-CbKey $cbPurp) -ne 'codesign')
        if (-not $cbPad.Enabled) { $cbPad.SelectedIndex = 0 }
        $lblAlgo.Text = $(if ($isRsa) { 'RSA : choisissez la taille ; le mode PKCS#1 est le plus compatible.' } else { 'ECDSA : la courbe fixe la taille ; aucun mode RSA à choisir. Clés courtes, mais certains vieux équipements ne les gèrent pas.' })
    }
    $cbPurp.Add_SelectedIndexChanged({ Update-Cert3Help }); $cbAlgo.Add_SelectedIndexChanged({ Update-Cert3Help })
    Update-Cert3Help
    $btnOut.Add_Click({
        $d = New-Object System.Windows.Forms.SaveFileDialog; $d.Filter = 'Certificat PFX (*.pfx)|*.pfx'; $d.Title = 'Nouveau fichier PFX (le .cer et le .pem seront créés à côté)'; $d.OverwritePrompt = $false
        if ($d.ShowDialog() -eq 'OK') { $tbOut.Text = $d.FileName }
    })
    $bGen.Add_Click({
        $sp3 = @{ Pfx = $tbOut.Text; Name = $tbCn.Text; Purpose = (Get-CbKey $cbPurp); Algo = (Get-CbKey $cbAlgo); Hash = (Get-CbKey $cbHash)
                  Padding = $(if ($cbPad.Enabled) { (Get-CbKey $cbPad) } else { '' }); Days = $tbDays.Text; Org = $tbOrg.Text; Country = $tbCc.Text; San = $tbSan.Text }
        Invoke-SigAction 'gencert' $sp3 $out3 $chkSim3
    })
    $bG3.Add_Click({ Show-OTHGuideWindow -Owner $dlg -Title 'Certificats auto-signés' -Text ((Get-OTHGuideText '16-certificats-auto-signes') -replace "`r?`n", "`n") })

    # Appliquer à la fermeture (croix comprise) ; refuser un dossier inexistant
    $dlg.Add_FormClosing({
        param($sender, $e)
        $lp = $tbLib.Text.Trim()
        if ($lp -and -not (Test-Path -LiteralPath $lp -PathType Container)) {
            [void][System.Windows.Forms.MessageBox]::Show("Dossier de bibliothèque introuvable :`n$lp", 'Paramètres', 'OK', 'Warning')
            $e.Cancel = $true; return
        }
        $script:settings.Profile = [string]$cbProf.SelectedItem
        $script:settings.LibPath = $lp
        $script:settings.Trust = $(if ([string]$cbTrust.SelectedItem -eq 'strict') { 'strict' } else { 'soft' })
        $script:settings.Unsigned = [bool]$chkUns.Checked
    })

    Update-LibList
    [void]$dlg.ShowDialog($Owner)
    $dlg.Dispose()
}

#endregion
#region Editor.ps1
# ============================================================
#  WerbOTHarden - Développé par @WerbHat
#  Éditeur de fichiers JSON (bibliothèques de politiques, jeux de liaisons) par FORMULAIRES.
#
#  Principes (docs/SECURITE.md) :
#   - un fichier est une DONNÉE : l'éditeur ne produit ni n'exécute jamais de commande ; les types de cibles
#     (registre, service) sont en nombre fini et connus du code ;
#   - validation en direct par les MÊMES validateurs que le chargeur (Test-OTHPolicyDef, Test-OTHLinkSet) ;
#   - ZERO TRACE : rien n'est écrit sans clic sur « Enregistrer » (chemin choisi par l'utilisateur) ; pas de fichier
#     temporaire, pas d'historique ; un fichier invalide n'est jamais enregistré ;
#   - modifier un fichier d'une bibliothèque signée invalide sa signature : l'utilisateur en est averti.
# ============================================================

$script:EdMaxItems = 500
$script:EdMaxBytes = 1MB
$script:EdPolicyOrder = 'id', 'title', 'description', 'os', 'severity', 'ot_impact', 'profiles', 'reboot_required', 'applies_to', 'type', 'target', 'references'
$script:EdLinkOrder = 'id', 'title', 'check', 'port', 'expect', 'severity'
$script:EdRefRx = '^(ANSSI-PA-108 R[0-9]+[+-]? \(C[1-4]\)|ANSSI hygiène M[0-9]{1,2}|IEC 62443-[0-9]-[0-9] SR [0-9]\.[0-9]{1,2}( RE ?[0-9])?|IEC TR 62443-2-3)$'

# ------------------------------------------------------------
#  Sérialisation JSON stable (même style que les fichiers fournis ; Unicode conservé, pas de ')
# ------------------------------------------------------------
function ConvertTo-OTHJsonString([string]$s) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('"')
    foreach ($ch in $s.ToCharArray()) {
        $c = [int]$ch
        if ($c -eq 34) { [void]$sb.Append('\"') }
        elseif ($c -eq 92) { [void]$sb.Append('\\') }
        elseif ($c -eq 10) { [void]$sb.Append('\n') }
        elseif ($c -eq 13) { [void]$sb.Append('\r') }
        elseif ($c -eq 9) { [void]$sb.Append('\t') }
        elseif ($c -lt 32) { [void]$sb.Append(('\u{0:x4}' -f $c)) }
        else { [void]$sb.Append($ch) }
    }
    [void]$sb.Append('"')
    $sb.ToString()
}

function Test-OTHJsonScalar($v) { ($null -eq $v) -or ($v -is [string]) -or ($v -is [bool]) -or ($v -is [ValueType]) }

function ConvertTo-OTHJson {
    param($Value, [int]$Level = 0)
    $ind = '  ' * $Level; $ind1 = '  ' * ($Level + 1)
    if ($null -eq $Value) { return 'null' }
    if ($Value -is [bool]) { return $(if ($Value) { 'true' } else { 'false' }) }
    if ($Value -is [string]) { return (ConvertTo-OTHJsonString $Value) }
    if ($Value -is [double] -or $Value -is [single] -or $Value -is [decimal]) { return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture) }
    if ($Value -is [ValueType]) { return [string]$Value }
    $pairs = $null
    if ($Value -is [System.Collections.IDictionary]) { $pairs = @(foreach ($k in $Value.Keys) { @{ K = [string]$k; V = $Value[$k] } }) }
    elseif ($Value -is [System.Management.Automation.PSCustomObject]) { $pairs = @(foreach ($p in $Value.PSObject.Properties) { @{ K = $p.Name; V = $p.Value } }) }
    if ($null -ne $pairs) {
        if (-not $pairs.Count) { return '{}' }
        $scalar = -not @($pairs | Where-Object { -not (Test-OTHJsonScalar $_.V) }).Count
        if ($scalar -and $pairs.Count -le 3) {
            $inline = '{ ' + ((@($pairs | ForEach-Object { (ConvertTo-OTHJsonString $_.K) + ': ' + (ConvertTo-OTHJson $_.V ($Level + 1)) })) -join ', ') + ' }'
            if ($inline.Length -le 70) { return $inline }
        }
        return "{`n" + ((@($pairs | ForEach-Object { $ind1 + (ConvertTo-OTHJsonString $_.K) + ': ' + (ConvertTo-OTHJson $_.V ($Level + 1)) })) -join ",`n") + "`n$ind}"
    }
    $items = @($Value)
    if (-not $items.Count) { return '[]' }
    if (-not @($items | Where-Object { -not (Test-OTHJsonScalar $_) }).Count) {
        $inline = '[' + ((@($items | ForEach-Object { ConvertTo-OTHJson $_ ($Level + 1) })) -join ', ') + ']'
        if ($inline.Length -le 100) { return $inline }
    }
    "[`n" + ((@($items | ForEach-Object { $ind1 + (ConvertTo-OTHJson $_ ($Level + 1)) })) -join ",`n") + "`n$ind]"
}

# ------------------------------------------------------------
#  Modèle : lecture, création, éléments, validation, enregistrement
# ------------------------------------------------------------
function Set-OTHProp($Obj, [string]$Name, $Value) {
    if ($Obj.PSObject.Properties[$Name]) { $Obj.$Name = $Value } else { $Obj | Add-Member -NotePropertyName $Name -NotePropertyValue $Value }
}
function Remove-OTHProp($Obj, [string]$Name) { if ($Obj.PSObject.Properties[$Name]) { [void]$Obj.PSObject.Properties.Remove($Name) } }

function Get-OTHOrdered($Obj, [string[]]$Order) {
    $o = [ordered]@{}
    foreach ($k in $Order) { if ($Obj.PSObject.Properties[$k]) { $o[$k] = $Obj.$k } }
    foreach ($p in $Obj.PSObject.Properties) { if (-not $o.Contains($p.Name)) { $o[$p.Name] = $p.Value } }
    $o
}

# Retourne @{ Kind = 'policies' | 'links'; Doc = <objet> }
function Read-OTHEditorDoc([string]$Path) {
    if ($Path -notmatch '\.json$' -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Fichier .json introuvable : $Path" }
    if ((Get-Item -LiteralPath $Path).Length -gt $script:EdMaxBytes) { throw 'Fichier trop volumineux (> 1 Mo).' }
    try { $doc = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json } catch { throw 'JSON invalide : le fichier ne peut pas être ouvert dans l''éditeur (corrigez-le d''abord dans un éditeur de texte).' }
    if ($null -ne $doc.policies) { return @{ Kind = 'policies'; Doc = $doc } }
    if ($null -ne $doc.links) { return @{ Kind = 'links'; Doc = $doc } }
    throw 'Ce fichier n''est ni une bibliothèque de politiques (« policies ») ni un jeu de liaisons (« links »).'
}

function New-OTHEditorDoc([string]$Kind) {
    if ($Kind -eq 'policies') { [pscustomobject]@{ schema_version = 1; library = 'nouvelle-bibliotheque'; version = '0.1.0'; description = ''; policies = @() } }
    else { [pscustomobject]@{ schema_version = 1; name = 'nouveau-jeu'; description = ''; links = @() } }
}

function Get-OTHEditorItems($Doc, [string]$Kind) { if ($Kind -eq 'policies') { @($Doc.policies) } else { @($Doc.links) } }

# Prochain identifiant libre : WIN-<DOMAINE>-NNN (politiques) ou LNK-NNN (liaisons)
function Get-OTHNextId($Doc, [string]$Kind, [string]$Domain = 'SYS') {
    $items = @(Get-OTHEditorItems $Doc $Kind)
    $max = 0
    $rx = if ($Kind -eq 'policies') { "^WIN-$Domain-([0-9]{3})$" } else { '^LNK-([0-9]{3})$' }
    foreach ($i in $items) { if ([string]$i.id -match $rx) { $n = [int]$Matches[1]; if ($n -gt $max) { $max = $n } } }
    if ($Kind -eq 'policies') { 'WIN-{0}-{1:000}' -f $Domain, ($max + 1) } else { 'LNK-{0:000}' -f ($max + 1) }
}

function New-OTHEditorItem($Doc, [string]$Kind) {
    if ($Kind -eq 'policies') {
        [pscustomobject]@{ id = (Get-OTHNextId $Doc 'policies' 'SYS'); title = 'Nouvelle politique'; description = ''; os = 'windows'; severity = 'low'; ot_impact = 'none'
            profiles = @('strict'); reboot_required = $false; type = 'registry'
            target = [pscustomobject]@{ hive = 'HKLM'; path = 'SOFTWARE\Vendor'; name = 'Valeur'; kind = 'DWord'; value = 0 }; references = @() }
    } else {
        [pscustomobject]@{ id = (Get-OTHNextId $Doc 'links'); title = 'Nouvelle liaison'; check = 'tcp'; port = 80; expect = 'open' }
    }
}

# Copie profonde (aller-retour JSON) avec un nouvel identifiant libre
function Copy-OTHEditorItem($Item, $Doc, [string]$Kind) {
    $c = (ConvertTo-OTHJson (Get-OTHOrdered $Item $(if ($Kind -eq 'policies') { $script:EdPolicyOrder } else { $script:EdLinkOrder }))) | ConvertFrom-Json
    $dom = 'SYS'; if ($Kind -eq 'policies' -and [string]$Item.id -match '^(?:WIN|LNX)-([A-Z]{2,8})-[0-9]{3}$') { $dom = $Matches[1] }
    $c.id = Get-OTHNextId $Doc $Kind $dom
    $c.title = ([string]$c.title + ' (copie)')
    $c
}

# Validation : mêmes règles que le chargeur. Retourne @{ Errors; Items (index -> erreurs); Warnings (index -> avertissements) }
function Test-OTHEditorDoc($Doc, [string]$Kind) {
    $res = @{ Errors = @(); Items = @{}; Warnings = @{} }
    $items = @(Get-OTHEditorItems $Doc $Kind)
    if ($items.Count -gt $script:EdMaxItems) { $res.Errors += "Trop d'éléments ($($items.Count) > $script:EdMaxItems)"; return $res }
    if ($Kind -eq 'policies') {
        if ([string]$Doc.library -notmatch '^[A-Za-z0-9][A-Za-z0-9 _\-\.]{0,60}$') { $res.Errors += 'Nom de bibliothèque invalide (lettres, chiffres, espace, _ - . ; 60 caractères maximum)' }
        if ([string]::IsNullOrWhiteSpace([string]$Doc.version)) { $res.Errors += 'Version manquante' }
        if (-not $items.Count) { $res.Errors += 'Au moins une politique est requise' }
        $seen = @{}
        for ($i = 0; $i -lt $items.Count; $i++) {
            $p = $items[$i]; $e = @(Test-OTHPolicyDef $p); $id = [string]$p.id
            if ($id) { if ($seen.ContainsKey($id)) { $e += 'id en double dans ce fichier' }; $seen[$id] = $true }
            $res.Items[$i] = $e
            $w = @(); foreach ($r in @($p.references)) { if ($r -and [string]$r -notmatch $script:EdRefRx) { $w += "référence non normalisée : $r" } }
            if (-not @($p.references).Count) { $w += 'aucune référence (ANSSI / IEC 62443)' }
            if ([string]::IsNullOrWhiteSpace([string]$p.description)) { $w += 'description vide' }
            $res.Warnings[$i] = $w
        }
    } else {
        $idx = @{}; for ($i = 0; $i -lt $items.Count; $i++) { $idx[[string]$items[$i].id] = $i; $res.Items[$i] = @(); $res.Warnings[$i] = @() }
        foreach ($m in @(Test-OTHLinkSet $Doc)) {
            if ($m -match '^(\S+) : (.*)$' -and $idx.ContainsKey($Matches[1])) { $res.Items[$idx[$Matches[1]]] += $Matches[2] } else { $res.Errors += $m }
        }
    }
    $res
}

# Enregistrement GARDÉ : fichier valide, nom autorisé, UTF-8 sans BOM, aucun fichier intermédiaire
function Save-OTHEditorDoc {
    param($Doc, [string]$Kind, [string]$Path)
    $v = Test-OTHEditorDoc $Doc $Kind
    $all = @($v.Errors)
    foreach ($k in ($v.Items.Keys | Sort-Object)) { foreach ($m in @($v.Items[$k])) { $all += ('élément {0} : {1}' -f ([int]$k + 1), $m) } }
    if ($all.Count) { throw ("Enregistrement refusé : {0} erreur(s) : {1}" -f $all.Count, (($all | Select-Object -First 8) -join ' ; ')) }
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path.Length -gt 260 -or $Path -match '[*?<>|"]') { throw 'Chemin de fichier invalide.' }
    $leaf = Split-Path -Leaf $Path
    if ($leaf -notmatch '\.json$' -or $leaf -in 'manifest.json' -or $leaf -like '*.schema.json') { throw "Nom de fichier non autorisé : $leaf (extension .json requise ; manifest.json et *.schema.json sont réservés)." }
    $dir = Split-Path -Parent $Path
    if (-not $dir) { $dir = (Get-Location).Path }
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { throw "Dossier de destination introuvable : $dir" }
    $out = if ($Kind -eq 'policies') {
        $o = Get-OTHOrdered $Doc 'schema_version', 'library', 'version', 'description', 'policies'
        $o['policies'] = @(Get-OTHEditorItems $Doc 'policies' | ForEach-Object { Get-OTHOrdered $_ $script:EdPolicyOrder })
        $o
    } else {
        $o = Get-OTHOrdered $Doc 'schema_version', 'name', 'description', 'links'
        $o['links'] = @(Get-OTHEditorItems $Doc 'links' | ForEach-Object { Get-OTHOrdered $_ $script:EdLinkOrder })
        $o
    }
    $json = (ConvertTo-OTHJson $out) + "`n"
    try { $null = $json | ConvertFrom-Json } catch { throw 'Sérialisation invalide (interne) : fichier non écrit.' }
    if ($json.Length -gt $script:EdMaxBytes) { throw 'Fichier trop volumineux (> 1 Mo).' }
    [IO.File]::WriteAllText($Path, $json, (New-Object System.Text.UTF8Encoding($false)))
    @{ Path = $Path; Chars = $json.Length }
}

# ------------------------------------------------------------
#  Spécifications des champs (l'interface est GÉNÉRÉE à partir d'elles)
#  N = nom, L = libellé, T = text | memo | combo | checks | check, I = valeurs, G = groupe de visibilité
# ------------------------------------------------------------
function Get-OTHEditorSpecs([string]$Kind) {
    if ($Kind -eq 'policies') {
        @(
            @{ N = 'id'; L = 'Identifiant (WIN-DOMAINE-NNN, unique : ex. WIN-USB-001)'; T = 'text'; G = 'all' }
            @{ N = 'title'; L = 'Titre'; T = 'text'; G = 'all' }
            @{ N = 'description'; L = 'Description : ce que fait la politique et son impact pour la production'; T = 'memo'; G = 'all' }
            @{ N = 'severity'; L = 'Sévérité du risque corrigé'; T = 'combo'; I = @('low', 'medium', 'high', 'critical'); G = 'all' }
            @{ N = 'ot_impact'; L = 'Impact sur la production (OT)'; T = 'combo'; I = @('none', 'low', 'medium', 'high'); G = 'all' }
            @{ N = 'profiles'; L = 'Profils où elle s''applique'; T = 'checks'; I = @('safe', 'standard', 'strict'); G = 'all' }
            @{ N = 'reboot_required'; L = 'Redémarrage nécessaire'; T = 'check'; G = 'all' }
            @{ N = 'type'; L = 'Type de cible'; T = 'combo'; I = @('registry', 'service'); G = 'all' }
            @{ N = 'reg_path'; L = 'Clé de registre (HKLM) : SOFTWARE\... ou SYSTEM\...'; T = 'text'; G = 'registry' }
            @{ N = 'reg_name'; L = 'Nom de la valeur'; T = 'text'; G = 'registry' }
            @{ N = 'reg_kind'; L = 'Type de la valeur'; T = 'combo'; I = @('DWord', 'QWord', 'String', 'ExpandString', 'MultiString'); G = 'registry' }
            @{ N = 'reg_value'; L = 'Valeur attendue'; T = 'text'; G = 'registry' }
            @{ N = 'reg_ensure'; L = 'Présence de la valeur'; T = 'combo'; I = @('present', 'absent'); G = 'registry' }
            @{ N = 'svc_name'; L = 'Nom du service (ex. RemoteRegistry)'; T = 'text'; G = 'service' }
            @{ N = 'svc_startup'; L = 'Démarrage attendu'; T = 'combo'; I = @('(inchangé)', 'Automatic', 'Manual', 'Disabled'); G = 'service' }
            @{ N = 'svc_state'; L = 'État attendu'; T = 'combo'; I = @('(inchangé)', 'Running', 'Stopped'); G = 'service' }
            @{ N = 'min_build'; L = 'Version de Windows : build minimal (facultatif, ex. 10240 = Windows 10)'; T = 'text'; G = 'all' }
            @{ N = 'max_build'; L = 'Version de Windows : build maximal (facultatif)'; T = 'text'; G = 'all' }
            @{ N = 'product_types'; L = 'Types de système concernés (aucun coché = tous)'; T = 'checks'; I = @('workstation', 'server'); G = 'all' }
            @{ N = 'references'; L = 'Références, une par ligne (ex. ANSSI-PA-108 R178 (C2) ; IEC 62443-3-3 SR 2.3)'; T = 'memo'; G = 'all' }
        )
    } else {
        @(
            @{ N = 'id'; L = 'Identifiant (unique : ex. L3-MODBUS)'; T = 'text'; G = 'all' }
            @{ N = 'title'; L = 'Titre'; T = 'text'; G = 'all' }
            @{ N = 'check'; L = 'Contrôle (tcp = simple connexion ; sinon le protocole est vérifié)'; T = 'combo'; I = @($script:LinkChecks); G = 'all' }
            @{ N = 'port'; L = 'Port (vide = port par défaut du protocole ; obligatoire pour tcp ; interdit pour ping)'; T = 'text'; G = 'all' }
            @{ N = 'expect'; L = 'Résultat attendu'; T = 'combo'; I = @($script:LinkExpects); G = 'all' }
            @{ N = 'severity'; L = 'Sévérité si non conforme'; T = 'combo'; I = @('(par défaut : medium)', 'low', 'medium', 'high'); G = 'all' }
        )
    }
}

# ------------------------------------------------------------
#  Interface : lecture/écriture des champs (fonctions testables, sans fenêtre affichée)
# ------------------------------------------------------------
function Get-OTHEditorCurrent($ed) {
    $items = @(Get-OTHEditorItems $ed.Doc $ed.Kind)
    if ($ed.Sel -ge 0 -and $ed.Sel -lt $items.Count) { return $items[$ed.Sel] }
    $null
}

function Update-OTHEditorGroups($ed) {
    if ($ed.Kind -ne 'policies') { return }
    $type = [string]$ed.Ctl['type'].Ctl.SelectedItem
    foreach ($n in $ed.Ctl.Keys) {
        $g = $ed.Ctl[$n].Group
        if ($g -eq 'registry') { $ed.Ctl[$n].Panel.Visible = ($type -eq 'registry') }
        elseif ($g -eq 'service') { $ed.Ctl[$n].Panel.Visible = ($type -eq 'service') }
    }
}

function Set-OTHEditorField($ed, [string]$Name, $Value) {
    $c = $ed.Ctl[$Name]; if (-not $c) { return }
    switch ($c.Kind) {
        'text'  { $c.Ctl.Text = [string]$Value }
        'memo'  { $c.Ctl.Text = (@($Value) -join "`r`n") }
        'combo' { $s = [string]$Value; if (-not $s) { $s = $c.Ctl.Items[0] }; if ($c.Ctl.Items.IndexOf($s) -lt 0) { [void]$c.Ctl.Items.Add($s) }; $c.Ctl.SelectedItem = $s }
        'check' { $c.Ctl.Checked = [bool]$Value }
        'checks' { $vals = @($Value | ForEach-Object { [string]$_ }); foreach ($cb in $c.Ctl.Controls) { $cb.Checked = ($vals -contains $cb.Text) } }
    }
}

function Get-OTHEditorFieldValue($ed, [string]$Name) {
    $c = $ed.Ctl[$Name]
    switch ($c.Kind) {
        'text'  { $c.Ctl.Text.Trim() }
        'memo'  { @($c.Ctl.Text -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
        'combo' { [string]$c.Ctl.SelectedItem }
        'check' { [bool]$c.Ctl.Checked }
        'checks' { @($c.Ctl.Controls | Where-Object { $_.Checked } | ForEach-Object { $_.Text }) }
    }
}

# Charge l'élément sélectionné dans les champs (sans déclencher d'écriture)
function Update-OTHEditorFields($ed) {
    $ed.Loading = $true
    try {
        $it = Get-OTHEditorCurrent $ed
        $ed.Panel.Enabled = [bool]$it
        if (-not $it) { return }
        if ($ed.Kind -eq 'policies') {
            foreach ($n in 'id', 'title', 'description', 'severity', 'ot_impact', 'type') { Set-OTHEditorField $ed $n $it.$n }
            Set-OTHEditorField $ed 'profiles' $it.profiles
            Set-OTHEditorField $ed 'reboot_required' ([bool]$it.reboot_required)
            $t = $it.target
            if ([string]$it.type -eq 'registry') {
                Set-OTHEditorField $ed 'reg_path' $t.path; Set-OTHEditorField $ed 'reg_name' $t.name; Set-OTHEditorField $ed 'reg_kind' $t.kind
                Set-OTHEditorField $ed 'reg_value' $(if ($t.ensure -eq 'absent') { '' } else { Format-OTHValue $t.value }); Set-OTHEditorField $ed 'reg_ensure' $(if ($t.ensure) { $t.ensure } else { 'present' })
            } elseif ([string]$it.type -eq 'service') {
                Set-OTHEditorField $ed 'svc_name' $t.name; Set-OTHEditorField $ed 'svc_startup' $(if ($t.startup) { $t.startup } else { '(inchangé)' }); Set-OTHEditorField $ed 'svc_state' $(if ($t.state) { $t.state } else { '(inchangé)' })
            }
            $ap = $it.applies_to
            Set-OTHEditorField $ed 'min_build' $(if ($ap -and $null -ne $ap.min_build) { $ap.min_build } else { '' })
            Set-OTHEditorField $ed 'max_build' $(if ($ap -and $null -ne $ap.max_build) { $ap.max_build } else { '' })
            Set-OTHEditorField $ed 'product_types' $(if ($ap) { $ap.product_types } else { @() })
            Set-OTHEditorField $ed 'references' @($it.references)
            Update-OTHEditorGroups $ed
            $ed.Note.Visible = ([string]$it.type -notin 'registry', 'service')
            $ed.Note.Text = "Type « $($it.type) » : la cible de ce type n'est pas modifiable dans cet éditeur (elle est conservée telle quelle)."
        } else {
            foreach ($n in 'id', 'title', 'check', 'expect') { Set-OTHEditorField $ed $n $it.$n }
            Set-OTHEditorField $ed 'port' $(if ($null -ne $it.port) { $it.port } else { '' })
            Set-OTHEditorField $ed 'severity' $(if ($it.severity) { $it.severity } else { '(par défaut : medium)' })
        }
    } finally { $ed.Loading = $false }
}

# Écrit les champs dans l'élément sélectionné, puis revalide
function Update-OTHEditorFromFields($ed) {
    if ($ed.Loading) { return }
    $it = Get-OTHEditorCurrent $ed
    if (-not $it) { return }
    $v = { param($n) Get-OTHEditorFieldValue $ed $n }
    if ($ed.Kind -eq 'policies') {
        foreach ($n in 'id', 'title', 'description', 'severity', 'ot_impact', 'type') { Set-OTHProp $it $n (& $v $n) }
        Set-OTHProp $it 'profiles' @(& $v 'profiles')
        Set-OTHProp $it 'reboot_required' (& $v 'reboot_required')
        $type = & $v 'type'
        if ($type -eq 'registry') {
            $kind = & $v 'reg_kind'; $raw = & $v 'reg_value'; $ensure = & $v 'reg_ensure'
            $val = $raw
            if ($kind -in 'DWord', 'QWord') { $n64 = 0L; if ([int64]::TryParse([string]$raw, [ref]$n64)) { $val = $n64 } }
            $tg = [ordered]@{ hive = 'HKLM'; path = (& $v 'reg_path'); name = (& $v 'reg_name'); kind = $kind }
            if ($ensure -ne 'absent') { $tg['value'] = $val } else { $tg['ensure'] = 'absent' }
            Set-OTHProp $it 'target' ([pscustomobject]$tg)
        } elseif ($type -eq 'service') {
            $tg = [ordered]@{ name = (& $v 'svc_name') }
            $su = & $v 'svc_startup'; if ($su -ne '(inchangé)') { $tg['startup'] = $su }
            $ss = & $v 'svc_state'; if ($ss -ne '(inchangé)') { $tg['state'] = $ss }
            Set-OTHProp $it 'target' ([pscustomobject]$tg)
        }
        $ap = [ordered]@{}
        foreach ($b in 'min_build', 'max_build') { $s = & $v $b; if ($s -ne '') { $n32 = 0; if ([int]::TryParse($s, [ref]$n32)) { $ap[$b] = $n32 } else { $ap[$b] = $s } } }
        $pt = @(& $v 'product_types'); if ($pt.Count) { $ap['product_types'] = $pt }
        if ($ap.Count) { Set-OTHProp $it 'applies_to' ([pscustomobject]$ap) } else { Remove-OTHProp $it 'applies_to' }
        Set-OTHProp $it 'references' @(& $v 'references')
    } else {
        foreach ($n in 'id', 'title', 'check', 'expect') { Set-OTHProp $it $n (& $v $n) }
        $p = & $v 'port'
        if ($p -eq '') { Remove-OTHProp $it 'port' } else { $n32 = 0; if ([int]::TryParse($p, [ref]$n32)) { Set-OTHProp $it 'port' $n32 } else { Set-OTHProp $it 'port' $p } }
        $s = & $v 'severity'; if ($s -like '(par défaut*') { Remove-OTHProp $it 'severity' } else { Set-OTHProp $it 'severity' $s }
    }
    $ed.Dirty = $true
    Update-OTHEditorList $ed -KeepSelection
}

# Éléments d'en-tête du fichier (nom, version, description)
function Update-OTHEditorHeaderFromFields($ed) {
    if ($ed.Loading) { return }
    if ($ed.Kind -eq 'policies') { Set-OTHProp $ed.Doc 'library' $ed.HdrName.Text.Trim(); Set-OTHProp $ed.Doc 'version' $ed.HdrVersion.Text.Trim() }
    else { Set-OTHProp $ed.Doc 'name' $ed.HdrName.Text.Trim() }
    Set-OTHProp $ed.Doc 'description' $ed.HdrDesc.Text.Trim()
    $ed.Dirty = $true
    Update-OTHEditorList $ed -KeepSelection
}

# Rafraîchit la liste (lignes en rouge si erreurs) et le bandeau d'état
function Update-OTHEditorList {
    param($ed, [switch]$KeepSelection)
    $items = @(Get-OTHEditorItems $ed.Doc $ed.Kind)
    $v = Test-OTHEditorDoc $ed.Doc $ed.Kind
    $ed.Validation = $v
    $lv = $ed.List
    $ed.Loading = $true
    try {
        $lv.BeginUpdate(); $lv.Items.Clear()
        for ($i = 0; $i -lt $items.Count; $i++) {
            $it = $items[$i]
            $li = New-Object System.Windows.Forms.ListViewItem([string]$it.id)
            if ($ed.Kind -eq 'policies') { [void]$li.SubItems.Add([string]$it.title); [void]$li.SubItems.Add((@($it.profiles) -join ',')) }
            else { [void]$li.SubItems.Add([string]$it.title); [void]$li.SubItems.Add(('{0} {1} -> {2}' -f $it.check, $it.port, $it.expect).Replace('  ', ' ')) }
            if (@($v.Items[$i]).Count) { $li.ForeColor = [System.Drawing.Color]::DarkRed }
            [void]$lv.Items.Add($li)
        }
        if ($KeepSelection -and $ed.Sel -ge 0 -and $ed.Sel -lt $lv.Items.Count) { $lv.Items[$ed.Sel].Selected = $true }
        $lv.EndUpdate()
    } finally { $ed.Loading = $false }
    # message d'erreurs de l'élément sélectionné
    $msg = ''
    if ($ed.Sel -ge 0 -and $v.Items.ContainsKey($ed.Sel)) {
        $msg = (@($v.Items[$ed.Sel] | ForEach-Object { 'Erreur : ' + $_ }) + @($v.Warnings[$ed.Sel] | ForEach-Object { 'À noter : ' + $_ })) -join "`r`n"
    }
    $ed.Err.Text = $msg
    $ed.Err.ForeColor = $(if (@($v.Items[$ed.Sel]).Count) { [System.Drawing.Color]::DarkRed } else { [System.Drawing.Color]::DarkOrange })
    $nErr = $v.Errors.Count; foreach ($k in $v.Items.Keys) { $nErr += @($v.Items[$k]).Count }
    $ed.Status.Text = $(if ($nErr) { "  $nErr erreur(s) : corrigez-les avant d'enregistrer. " + (@($v.Errors) -join ' ; ') } else { '  Aucune erreur : prêt à enregistrer.' }) + $(if ($ed.Dirty) { '   (modifié)' } else { '' })
    $ed.Status.ForeColor = $(if ($nErr) { [System.Drawing.Color]::DarkRed } else { [System.Drawing.Color]::DarkGreen })
    $ed.Form.Text = ('Éditeur : {0}{1}' -f $(if ($ed.Path) { Split-Path -Leaf $ed.Path } else { '(nouveau fichier)' }), $(if ($ed.Dirty) { ' *' } else { '' }))
    $ed.BtnSave.Enabled = ($nErr -eq 0)
    $ed.BtnSaveAs.Enabled = ($nErr -eq 0)
}

function Select-OTHEditorItem($ed, [int]$Index) {
    $ed.Sel = $Index
    Update-OTHEditorFields $ed
    if ($Index -ge 0 -and $Index -lt $ed.List.Items.Count) { $ed.Loading = $true; $ed.List.Items[$Index].Selected = $true; $ed.Loading = $false }
    Update-OTHEditorList $ed -KeepSelection
}

function Add-OTHEditorItem($ed, [switch]$Duplicate) {
    $items = @(Get-OTHEditorItems $ed.Doc $ed.Kind)
    $cur = Get-OTHEditorCurrent $ed
    $new = if ($Duplicate -and $cur) { Copy-OTHEditorItem $cur $ed.Doc $ed.Kind } else { New-OTHEditorItem $ed.Doc $ed.Kind }
    $arr = $items + @($new)
    if ($ed.Kind -eq 'policies') { Set-OTHProp $ed.Doc 'policies' $arr } else { Set-OTHProp $ed.Doc 'links' $arr }
    $ed.Dirty = $true
    Update-OTHEditorList $ed
    Select-OTHEditorItem $ed ($arr.Count - 1)
}

function Remove-OTHEditorItem($ed) {
    $items = @(Get-OTHEditorItems $ed.Doc $ed.Kind)
    if ($ed.Sel -lt 0 -or $ed.Sel -ge $items.Count) { return }
    $arr = @(for ($i = 0; $i -lt $items.Count; $i++) { if ($i -ne $ed.Sel) { $items[$i] } })
    if ($ed.Kind -eq 'policies') { Set-OTHProp $ed.Doc 'policies' $arr } else { Set-OTHProp $ed.Doc 'links' $arr }
    $ed.Dirty = $true
    $ed.Sel = [math]::Min($ed.Sel, $arr.Count - 1)
    Update-OTHEditorList $ed
    Select-OTHEditorItem $ed $ed.Sel
}

# Enregistrement depuis l'interface : avertit si le fichier appartient à une bibliothèque signée / avec manifeste
function Save-OTHEditorUi($ed, [bool]$SaveAs) {
    $path = $ed.Path
    if ($SaveAs -or -not $path) {
        $d = New-Object System.Windows.Forms.SaveFileDialog
        $d.Filter = 'Fichier JSON (*.json)|*.json'; $d.OverwritePrompt = $true
        if ($path) { $d.InitialDirectory = Split-Path -Parent $path; $d.FileName = Split-Path -Leaf $path } else { $d.FileName = $(if ($ed.Kind -eq 'policies') { 'ma-bibliotheque.json' } else { 'mes-liaisons.json' }) }
        if ($d.ShowDialog($ed.Form) -ne 'OK') { return $false }
        $path = $d.FileName
    }
    $dir = Split-Path -Parent $path
    $signed = (Test-Path -LiteralPath (Join-Path $dir 'manifest.json')) -or ($dir -and (Test-Path -LiteralPath (Join-Path (Split-Path -Parent $dir) 'manifest.json')))
    if ($signed -and (Test-Path -LiteralPath $path)) {
        $a = [System.Windows.Forms.MessageBox]::Show("Ce fichier appartient à une bibliothèque qui a un manifeste (manifest.json, éventuellement signé).`n`nAprès modification, le manifeste n'est plus à jour : la signature sera INVALIDE et la bibliothèque sera refusée en mode strict.`nIl faudra régénérer le manifeste et re-signer (⚙ Paramètres > Signature).`n`nEnregistrer quand même ?", 'Bibliothèque signée', 'YesNo', 'Warning')
        if ($a -ne 'Yes') { return $false }
    }
    try { [void](Save-OTHEditorDoc -Doc $ed.Doc -Kind $ed.Kind -Path $path) }
    catch { [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Enregistrement refusé', 'OK', 'Warning'); return $false }
    $ed.Path = $path; $ed.Dirty = $false
    Update-OTHEditorList $ed -KeepSelection
    $true
}

# ------------------------------------------------------------
#  Construction de la fenêtre (non affichée) : retourne l'état $ed
# ------------------------------------------------------------
function New-OTHEditorForm {
    param($Doc, [string]$Kind, [string]$Path)
    Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
    $mono = New-Object System.Drawing.Font('Consolas', 9)
    $bold = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    $ed = @{ Doc = $Doc; Kind = $Kind; Path = $Path; Dirty = $false; Sel = -1; Loading = $false; Ctl = @{}; Validation = $null }
    # Les gestionnaires d'événements s'exécutent APRÈS le retour de cette fonction : ils ne peuvent pas utiliser de variable locale.
    $script:ed = $ed
    $form = New-Object System.Windows.Forms.Form
    $form.Size = New-Object System.Drawing.Size(1180, 800); $form.MinimumSize = New-Object System.Drawing.Size(980, 640); $form.StartPosition = 'CenterParent'; $form.ShowInTaskbar = $false
    $ed.Form = $form

    # --- zone droite : formulaire de l'élément (ajoutée en premier : elle remplit l'espace restant) ---
    $right = New-Object System.Windows.Forms.Panel; $right.Dock = 'Fill'; $right.Padding = '10,8,10,8'
    $err = New-Object System.Windows.Forms.Label; $err.Dock = 'Top'; $err.Height = 64; $err.Font = $bold; $err.AutoEllipsis = $true
    $note = New-Object System.Windows.Forms.Label; $note.Dock = 'Top'; $note.Height = 36; $note.ForeColor = [System.Drawing.Color]::DarkBlue; $note.Visible = $false
    $flow = New-Object System.Windows.Forms.FlowLayoutPanel; $flow.Dock = 'Fill'; $flow.FlowDirection = 'TopDown'; $flow.WrapContents = $false; $flow.AutoScroll = $true
    $tip = New-Object System.Windows.Forms.ToolTip
    foreach ($s in (Get-OTHEditorSpecs $Kind)) {
        $pan = New-Object System.Windows.Forms.Panel; $pan.Width = 640
        $lbl = New-Object System.Windows.Forms.Label; $lbl.Text = $s.L; $lbl.Left = 0; $lbl.Top = 0; $lbl.Width = 630; $lbl.Height = 18
        $pan.Controls.Add($lbl)
        $ctl = $null; $h = 24
        switch ($s.T) {
            'text'  { $ctl = New-Object System.Windows.Forms.TextBox; $ctl.Width = 620; $h = 24; $ctl.Add_TextChanged({ Update-OTHEditorFromFields $script:ed }) }
            'memo'  { $ctl = New-Object System.Windows.Forms.TextBox; $ctl.Multiline = $true; $ctl.ScrollBars = 'Vertical'; $ctl.Width = 620; $ctl.Height = 66; $h = 66; $ctl.Add_TextChanged({ Update-OTHEditorFromFields $script:ed }) }
            'combo' { $ctl = New-Object System.Windows.Forms.ComboBox; $ctl.DropDownStyle = 'DropDownList'; $ctl.Width = 300; [void]$ctl.Items.AddRange(@($s.I)); $ctl.SelectedIndex = 0; $h = 24
                      $ctl.Add_SelectedIndexChanged({ if (-not $script:ed.Loading) { Update-OTHEditorGroups $script:ed }; Update-OTHEditorFromFields $script:ed }) }
            'check' { $ctl = New-Object System.Windows.Forms.CheckBox; $ctl.Text = 'Oui'; $ctl.Width = 200; $h = 24; $ctl.Add_CheckedChanged({ Update-OTHEditorFromFields $script:ed }) }
            'checks' {
                $ctl = New-Object System.Windows.Forms.FlowLayoutPanel; $ctl.Width = 620; $ctl.Height = 26; $h = 26
                foreach ($i in $s.I) { $cb = New-Object System.Windows.Forms.CheckBox; $cb.Text = $i; $cb.AutoSize = $true; $cb.Add_CheckedChanged({ Update-OTHEditorFromFields $script:ed }); $ctl.Controls.Add($cb) }
            }
        }
        $ctl.Left = 0; $ctl.Top = 20; $pan.Controls.Add($ctl); $pan.Height = $h + 26
        $flow.Controls.Add($pan)
        $ed.Ctl[$s.N] = @{ Kind = $s.T; Ctl = $ctl; Panel = $pan; Group = $s.G }
    }
    $right.Controls.Add($flow); $right.Controls.Add($note); $right.Controls.Add($err)
    $ed.Panel = $right; $ed.Err = $err; $ed.Note = $note

    # --- zone gauche : en-tête du fichier + liste ---
    $left = New-Object System.Windows.Forms.Panel; $left.Dock = 'Left'; $left.Width = 440; $left.Padding = '8,8,4,8'
    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = 'Fill'; $lv.View = 'Details'; $lv.FullRowSelect = $true; $lv.GridLines = $true; $lv.MultiSelect = $false; $lv.HideSelection = $false
    foreach ($c in $(if ($Kind -eq 'policies') { @(@('Identifiant', 105), @('Titre', 220), @('Profils', 90)) } else { @(@('Identifiant', 100), @('Titre', 170), @('Contrôle', 140)) })) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $btns = New-Object System.Windows.Forms.FlowLayoutPanel; $btns.Dock = 'Bottom'; $btns.Height = 40
    $bAdd = New-Object System.Windows.Forms.Button; $bAdd.Text = 'Ajouter'; $bAdd.Width = 100; $bAdd.Height = 28
    $bDup = New-Object System.Windows.Forms.Button; $bDup.Text = 'Dupliquer'; $bDup.Width = 100; $bDup.Height = 28
    $bDel = New-Object System.Windows.Forms.Button; $bDel.Text = 'Supprimer'; $bDel.Width = 100; $bDel.Height = 28
    $btns.Controls.AddRange(@($bAdd, $bDup, $bDel))
    $hdr = New-Object System.Windows.Forms.Panel; $hdr.Dock = 'Top'; $hdr.Height = $(if ($Kind -eq 'policies') { 168 } else { 122 })
    $mk = { param($t, $x, $y, $w) $l = New-Object System.Windows.Forms.Label; $l.Text = $t; $l.Left = $x; $l.Top = $y; $l.Width = $w; $l.Height = 18; $hdr.Controls.Add($l) }
    $tb = { param($x, $y, $w, $h) $t = New-Object System.Windows.Forms.TextBox; $t.Left = $x; $t.Top = $y; $t.Width = $w; if ($h) { $t.Multiline = $true; $t.Height = $h }; $hdr.Controls.Add($t); $t }
    & $mk $(if ($Kind -eq 'policies') { 'Nom de la bibliothèque' } else { 'Nom du jeu de liaisons' }) 0 0 300
    $ed.HdrName = & $tb 0 18 300 0
    if ($Kind -eq 'policies') { & $mk 'Version' 310 0 100; $ed.HdrVersion = & $tb 310 18 100 0; & $mk 'Description de la bibliothèque' 0 46 400; $ed.HdrDesc = & $tb 0 64 410 62 }
    else { & $mk 'Description' 0 46 400; $ed.HdrDesc = & $tb 0 64 410 48 }
    $lbl2 = New-Object System.Windows.Forms.Label; $lbl2.Text = $(if ($Kind -eq 'policies') { 'Politiques' } else { 'Liaisons' }); $lbl2.Font = $bold; $lbl2.Left = 0; $lbl2.Top = $(if ($Kind -eq 'policies') { 140 } else { 98 }); $lbl2.Width = 200; $hdr.Controls.Add($lbl2)
    $left.Controls.Add($lv); $left.Controls.Add($btns); $left.Controls.Add($hdr)
    $ed.List = $lv

    # --- barre du bas ---
    $bottom = New-Object System.Windows.Forms.Panel; $bottom.Dock = 'Bottom'; $bottom.Height = 50
    $status = New-Object System.Windows.Forms.Label; $status.Dock = 'Fill'; $status.TextAlign = 'MiddleLeft'; $status.AutoEllipsis = $true
    $bClose = New-Object System.Windows.Forms.Button; $bClose.Text = 'Fermer'; $bClose.Dock = 'Right'; $bClose.Width = 100
    $bSaveAs = New-Object System.Windows.Forms.Button; $bSaveAs.Text = 'Enregistrer sous…'; $bSaveAs.Dock = 'Right'; $bSaveAs.Width = 150
    $bSave = New-Object System.Windows.Forms.Button; $bSave.Text = 'Enregistrer'; $bSave.Dock = 'Right'; $bSave.Width = 120
    $bottom.Controls.Add($status); $bottom.Controls.Add($bSave); $bottom.Controls.Add($bSaveAs); $bottom.Controls.Add($bClose)
    $ed.Status = $status; $ed.BtnSave = $bSave; $ed.BtnSaveAs = $bSaveAs

    $form.Controls.Add($right); $form.Controls.Add($left); $form.Controls.Add($bottom)

    # --- comportements ---
    $script:ed.List.Add_SelectedIndexChanged({ if (-not $script:ed.Loading -and $script:ed.List.SelectedIndices.Count -eq 1) { Select-OTHEditorItem $script:ed $script:ed.List.SelectedIndices[0] } })
    $bAdd.Add_Click({ Add-OTHEditorItem $script:ed })
    $bDup.Add_Click({ Add-OTHEditorItem $script:ed -Duplicate })
    $bDel.Add_Click({ if ($script:ed.Sel -ge 0 -and [System.Windows.Forms.MessageBox]::Show('Supprimer cet élément ?', 'Confirmation', 'YesNo', 'Question') -eq 'Yes') { Remove-OTHEditorItem $script:ed } })
    $script:ed.HdrName.Add_TextChanged({ Update-OTHEditorHeaderFromFields $script:ed }); $script:ed.HdrDesc.Add_TextChanged({ Update-OTHEditorHeaderFromFields $script:ed })
    if ($Kind -eq 'policies') { $script:ed.HdrVersion.Add_TextChanged({ Update-OTHEditorHeaderFromFields $script:ed }) }
    $bSave.Add_Click({ [void](Save-OTHEditorUi $script:ed $false) })
    $bSaveAs.Add_Click({ [void](Save-OTHEditorUi $script:ed $true) })
    $bClose.Add_Click({ $script:ed.Form.Close() })
    $script:ed.Form.Add_FormClosing({
        param($s, $e)
        if ($script:ed.Dirty) {
            $r = [System.Windows.Forms.MessageBox]::Show('Des modifications ne sont pas enregistrées. Fermer sans enregistrer ?', 'Éditeur', 'YesNo', 'Warning')
            if ($r -ne 'Yes') { $e.Cancel = $true }
        }
    })

    # --- état initial ---
    $ed.Loading = $true
    $ed.HdrName.Text = [string]$(if ($Kind -eq 'policies') { $Doc.library } else { $Doc.name }); $ed.HdrDesc.Text = [string]$Doc.description
    if ($Kind -eq 'policies') { $ed.HdrVersion.Text = [string]$Doc.version }
    $ed.Loading = $false
    Update-OTHEditorList $ed
    if (@(Get-OTHEditorItems $Doc $Kind).Count) { Select-OTHEditorItem $ed 0 } else { Update-OTHEditorFields $ed }
    $ed.Dirty = $false
    Update-OTHEditorList $ed -KeepSelection
    $ed
}

# Ouvre l'éditeur (modal). -Path : fichier existant ; sinon -Kind policies|links : nouveau fichier.
function Show-OTHEditor {
    param($Owner, [string]$Path, [string]$Kind)
    if ($Path) { $r = Read-OTHEditorDoc $Path; $doc = $r.Doc; $Kind = $r.Kind } else { $doc = New-OTHEditorDoc $Kind }
    $ed = New-OTHEditorForm -Doc $doc -Kind $Kind -Path $Path
    try { [void]$ed.Form.ShowDialog($Owner) } finally { $ed.Form.Dispose() }
}

#endregion
#region Policy.ps1
# ============================================================
#  OT-Harden - Bibliothèque de politiques (JSON) : intégrité, validation, chargement
# ============================================================

function Resolve-OTHPolicyDir([string]$Path) {
    $cands = @()
    if ($Path) { $cands += $Path }
    $cands += (Join-Path $script:OTH.Root 'policies')
    $cands += (Join-Path $script:OTH.Root '..\..\policies')
    foreach ($c in $cands) { if (Test-Path -LiteralPath $c -PathType Container) { return (Resolve-Path -LiteralPath $c).Path } }
    $null
}

# manifest.json : { "version": "...", "files": [ { "path": "windows/x.json", "sha256": "..." } ] }
function Test-OTHManifest([string]$Dir) {
    $mf = Join-Path $Dir 'manifest.json'
    if (-not (Test-Path -LiteralPath $mf)) { return @{ Valid = $false; Reason = 'manifest.json absent' } }
    try { $m = Get-Content -LiteralPath $mf -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return @{ Valid = $false; Reason = 'manifest.json illisible' } }
    $root = (Resolve-Path -LiteralPath $Dir).Path.TrimEnd('\')
    $listed = @{}
    foreach ($f in @($m.files)) {
        if ($f.path -match '\.\.' -or [IO.Path]::IsPathRooted([string]$f.path)) { return @{ Valid = $false; Reason = "chemin interdit : $($f.path)" } }
        $full = Join-Path $root ($f.path -replace '/', '\')
        if (-not (Test-Path -LiteralPath $full)) { return @{ Valid = $false; Reason = "fichier manquant : $($f.path)" } }
        $h = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash
        if ($h -ne ([string]$f.sha256).ToUpper()) { return @{ Valid = $false; Reason = "empreinte différente : $($f.path)" } }
        $listed[$full.ToLower()] = $true
    }
    foreach ($file in (Get-ChildItem -LiteralPath $root -Recurse -File)) {
        if ($file.Name -in 'manifest.json', 'manifest.json.p7s') { continue }
        if (-not $listed.ContainsKey($file.FullName.ToLower())) { return @{ Valid = $false; Reason = "fichier non référencé : $($file.FullName.Substring($root.Length + 1))" } }
    }
    @{ Valid = $true; Reason = 'OK'; Version = [string]$m.version }
}

# Retourne la liste des erreurs (vide = valide)
function Test-OTHPolicyDef($p) {
    $err = @()
    foreach ($k in 'id', 'title', 'os', 'severity', 'ot_impact', 'profiles', 'type', 'target') {
        if ($null -eq $p.$k -or ($p.$k -is [string] -and -not $p.$k)) { $err += "champ manquant : $k" }
    }
    if ($err) { return $err }
    if ($null -ne $p.applies_to) {
        $ap = $p.applies_to
        foreach ($k in $ap.PSObject.Properties.Name) { if ($k -notin 'min_build', 'max_build', 'product_types') { $err += "applies_to : champ inconnu '$k'" } }
        foreach ($k in 'min_build', 'max_build') {
            if ($null -ne $ap.$k) { $n = 0; if (-not [int]::TryParse([string]$ap.$k, [ref]$n) -or $n -lt 0 -or $n -gt 99999 -or $ap.$k -is [string]) { $err += "applies_to.$k invalide (entier 0-99999)" } }
        }
        if ($null -ne $ap.min_build -and $null -ne $ap.max_build -and [int]$ap.min_build -gt [int]$ap.max_build) { $err += 'applies_to : min_build > max_build' }
        if ($null -ne $ap.product_types) { foreach ($t in @($ap.product_types)) { if ([string]$t -notin 'workstation', 'server') { $err += "applies_to.product_types : valeur inconnue '$t'" } } }
    }
    if ([string]$p.id -notmatch '^(WIN|LNX)-[A-Z]{2,8}-[0-9]{3}$') { $err += 'id invalide' }
    if ($p.os -ne 'windows') { $err += 'os autre que windows' }
    if ($p.severity -notin 'low', 'medium', 'high', 'critical') { $err += 'severity invalide' }
    if ($p.ot_impact -notin 'none', 'low', 'medium', 'high') { $err += 'ot_impact invalide' }
    foreach ($pr in @($p.profiles)) { if ($pr -notin 'safe', 'standard', 'strict') { $err += "profil invalide : $pr" } }
    $t = $p.target
    switch ($p.type) {
        'registry' {
            if ($t.hive -ne 'HKLM') { $err += 'hive non autorisé (HKLM uniquement)' }
            if ([string]$t.path -notmatch '^(SOFTWARE|SYSTEM)\\[A-Za-z0-9 _\-\.\\{}()]+$' -or [string]$t.path -match '\.\.') { $err += 'chemin de clé non autorisé' }
            if ([string]$t.name -notmatch '^[A-Za-z0-9 _\-\.]+$') { $err += 'nom de valeur invalide' }
            $ensure = if ($t.ensure) { [string]$t.ensure } else { 'present' }
            if ($ensure -notin 'present', 'absent') { $err += 'ensure invalide' }
            if ($ensure -eq 'present') {
                if ([string]$t.kind -notin 'DWord', 'QWord', 'String', 'ExpandString', 'MultiString') { $err += 'kind invalide' }
                elseif ($null -eq $t.value) { $err += 'value manquante' }
                elseif ($t.kind -in 'DWord', 'QWord') { $n = 0L; if (-not [int64]::TryParse([string]$t.value, [ref]$n)) { $err += 'value non numérique' } }
            }
        }
        'service' {
            if ([string]$t.name -notmatch '^[A-Za-z0-9_\-\.]+$') { $err += 'nom de service invalide' }
            if ($t.startup -and [string]$t.startup -notin 'Automatic', 'Manual', 'Disabled') { $err += 'startup invalide' }
            if ($t.state -and [string]$t.state -notin 'Running', 'Stopped') { $err += 'state invalide' }
            if (-not $t.startup -and -not $t.state) { $err += 'startup ou state requis' }
        }
        { $_ -in 'firewall', 'auditpol', 'secedit' } { }   # reconnus, non implémentés (lot 2)
        default { $err += "type inconnu : $($p.type)" }
    }
    $err
}

# Contexte système pour l'applicabilité : build Windows et type de produit (1 poste, 2 contrôleur de domaine, 3 serveur)
function Get-OTHOsContext {
    $b = [int][Environment]::OSVersion.Version.Build; $pt = 1; $cap = ''
    try { $o = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop; $b = [int]$o.BuildNumber; $pt = [int]$o.ProductType; $cap = [string]$o.Caption } catch { }
    @{ Build = $b; ProductType = $pt; Caption = $cap }
}

# Une politique peut limiter son périmètre : applies_to = { min_build, max_build, product_types }.
# Builds usuels : 7601 Win7 SP1/2008 R2 ; 9200 Server 2012 ; 9600 8.1/2012 R2 ; 10240 Win10 1507 ; 14393 LTSC 2016/Server 2016 ;
# 17763 LTSC 2019/Server 2019 ; 20348 Server 2022 ; 22000+ Windows 11.
function Test-OTHPolicyApplies($p, $Os) {
    $ap = $p.applies_to
    if ($null -eq $ap) { return @{ Applies = $true; Reason = '' } }
    $why = @()
    if ($null -ne $ap.min_build -and $Os.Build -lt [int]$ap.min_build) { $why += "build $($Os.Build) < $($ap.min_build) requis" }
    if ($null -ne $ap.max_build -and $Os.Build -gt [int]$ap.max_build) { $why += "build $($Os.Build) > $($ap.max_build) maximum" }
    if ($null -ne $ap.product_types) {
        $kind = if ($Os.ProductType -eq 1) { 'workstation' } else { 'server' }
        if (@($ap.product_types) -notcontains $kind) { $why += "type de système '$kind' non concerné (attendu : $(@($ap.product_types) -join ', '))" }
    }
    if ($why.Count) { return @{ Applies = $false; Reason = 'Non applicable à cette version de Windows : ' + ($why -join ' ; ') } }
    @{ Applies = $true; Reason = '' }
}

# Charge les politiques du profil demandé. Retourne @{ Items; Errors; Library }
function Import-OTHPolicies {
    param([string]$Dir, [string]$PolicyProfile, [hashtable]$Os)
    if (-not $Os) { $Os = Get-OTHOsContext }
    $items = @(); $errors = @(); $ids = @{}
    $sub = Join-Path $Dir 'windows'
    $src = if (Test-Path -LiteralPath $sub) { $sub } else { $Dir }
    foreach ($f in (Get-ChildItem -LiteralPath $src -Filter '*.json' -Recurse -File | Where-Object { $_.Name -ne 'manifest.json' })) {
        try { $lib = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json }
        catch { $errors += "$($f.Name) : JSON illisible"; continue }
        if ($lib.schema_version -ne 1 -or -not $lib.policies) { $errors += "$($f.Name) : schema_version/policies invalide"; continue }
        foreach ($p in @($lib.policies)) {
            $label = "$($f.Name)/$($p.id)"
            $e = @(Test-OTHPolicyDef $p)
            if ($e.Count) { $errors += "$label : " + ($e -join ', '); continue }
            if ($ids.ContainsKey($p.id)) { $errors += "$label : id en double"; continue }
            $ids[$p.id] = $true
            if (@($p.profiles) -notcontains $PolicyProfile) { continue }
            $app = Test-OTHPolicyApplies $p $Os
            if (-not $app.Applies) {
                $items += New-OTHItem -Domain 'Policies' -Id $p.id -Title $p.title -Type 'unsupported' -Target @{ Reason = $app.Reason } -Severity $p.severity -Impact $p.ot_impact
                continue
            }
            $t = $p.target
            switch ($p.type) {
                'registry' {
                    $tg = @{ Path = "HKLM:\$($t.path)"; Name = [string]$t.name; Kind = [string]$t.kind; Value = $t.value; Ensure = $(if ($t.ensure) { [string]$t.ensure } else { 'present' }) }
                    $items += New-OTHItem -Domain 'Policies' -Id $p.id -Title $p.title -Type 'registry' -Target $tg -Severity $p.severity -Impact $p.ot_impact -Reboot ([bool]$p.reboot_required)
                }
                'service' {
                    $tg = @{ Name = [string]$t.name; Startup = [string]$t.startup; State = [string]$t.state }
                    $items += New-OTHItem -Domain 'Policies' -Id $p.id -Title $p.title -Type 'service' -Target $tg -Severity $p.severity -Impact $p.ot_impact -Reboot ([bool]$p.reboot_required)
                }
                default {
                    $items += New-OTHItem -Domain 'Policies' -Id $p.id -Title $p.title -Type 'unsupported' -Target @{ Reason = "type '$($p.type)' non implémenté (lot 2)" } -Severity $p.severity -Impact $p.ot_impact
                }
            }
        }
    }
    @{ Items = $items; Errors = $errors }
}

# Liste les fichiers de politiques d'un dossier (LECTURE SEULE : rien n'est écrit, rien n'est appliqué).
# Même parcours que Import-OTHPolicies (sous-dossier windows\ s'il existe, sinon le dossier) ; chaque fichier est validé.
function Get-OTHLibraryList {
    param([string]$Dir)
    if (-not (Test-Path -LiteralPath $Dir -PathType Container)) { throw "Dossier introuvable : $Dir" }
    $root = (Resolve-Path -LiteralPath $Dir).Path.TrimEnd('\')
    $sub = Join-Path $root 'windows'
    $src = if (Test-Path -LiteralPath $sub -PathType Container) { $sub } else { $root }
    $files = @(Get-ChildItem -LiteralPath $src -Filter '*.json' -Recurse -File | Where-Object { $_.Name -ne 'manifest.json' } | Sort-Object FullName | Select-Object -First 200)
    foreach ($f in $files) {
        $o = [pscustomobject]@{ File = $f.FullName.Substring($root.Length).TrimStart('\'); Library = ''; Version = ''; Count = 0; Os = ''; Profiles = ''; State = ''; Valid = $false; Description = ''; Errors = @() }
        if ($f.Length -gt 1MB) { $o.State = 'Trop volumineux (> 1 Mo)'; $o; continue }
        try { $j = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $o.State = 'Illisible (JSON invalide)'; $o; continue }
        if ($null -eq $j -or $null -eq $j.policies) { $o.State = 'Pas une bibliothèque (rejeté au chargement)'; $o; continue }
        $o.Library = [string]$j.library; $o.Version = [string]$j.version; $o.Description = [string]$j.description
        if ($j.schema_version -ne 1) { $o.State = 'schema_version non supportée'; $o.Errors = @('schema_version doit valoir 1'); $o; continue }
        $pol = @($j.policies); $o.Count = $pol.Count
        $errs = @(); $seen = @{}
        foreach ($p in $pol) {
            $id = [string]$p.id
            foreach ($e in @(Test-OTHPolicyDef $p)) { $errs += "$id : $e" }
            if ($id) { if ($seen.ContainsKey($id)) { $errs += "$id : id en double dans ce fichier" }; $seen[$id] = $true }
        }
        $o.Os = (@($pol | ForEach-Object { [string]$_.os } | Where-Object { $_ } | Select-Object -Unique) -join ', ')
        $o.Profiles = ('safe {0} · standard {1} · strict {2}' -f @($pol | Where-Object { @($_.profiles) -contains 'safe' }).Count, @($pol | Where-Object { @($_.profiles) -contains 'standard' }).Count, @($pol | Where-Object { @($_.profiles) -contains 'strict' }).Count)
        $o.Errors = $errs; $o.Valid = ($errs.Count -eq 0)
        $o.State = if ($o.Valid) { 'Valide' } else { "{0} erreur(s)" -f $errs.Count }
        $o
    }
}

#endregion
#region Run.ps1
# ============================================================
#  OT-Harden - Configuration souhaitée et orchestration
# ============================================================

# $Cfg = @{ Dns=[string[]]; NtpServers=[string[]]; UpdateMode; UpdateServer; PolicyProfile; PolicyPath; AllowUnsigned }
function Import-OTHConfigFile([string]$Path) {
    $j = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
    $c = @{}
    if ($j.dns)           { $c.Dns = Split-OTHList $j.dns }
    if ($j.ntpServers)    { $c.NtpServers = Split-OTHList $j.ntpServers }
    if ($j.updateMode)    { $c.UpdateMode = [string]$j.updateMode }
    if ($j.updateServer)  { $c.UpdateServer = [string]$j.updateServer }
    if ($j.policyProfile) { $c.PolicyProfile = [string]$j.policyProfile }
    $c
}

function Test-OTHConfig([hashtable]$Cfg) {
    foreach ($d in @($Cfg.Dns)) { if ($d -and -not (Test-OTHIp $d)) { throw "Adresse DNS invalide : $d" } }
    foreach ($n in @($Cfg.NtpServers)) { if ($n -and -not (Test-OTHHost $n)) { throw "Serveur NTP invalide : $n" } }
    if ($Cfg.UpdateMode) {
        if ($Cfg.UpdateMode -notin 'Unmanaged', 'Manual', 'Notify', 'Server', 'Blocked') { throw "Mode de mise à jour invalide : $($Cfg.UpdateMode)" }
        if ($Cfg.UpdateMode -eq 'Server') {
            if (-not $Cfg.UpdateServer) { throw 'Le mode Server requiert un serveur de mise à jour (URL http(s)://hôte[:port]).' }
            if (-not (Test-OTHUrl $Cfg.UpdateServer)) { throw "URL de serveur de mise à jour invalide : $($Cfg.UpdateServer)" }
        }
    }
    if ($Cfg.PolicyProfile -and $Cfg.PolicyProfile -notin 'safe', 'standard', 'strict') { throw "Profil invalide : $($Cfg.PolicyProfile)" }
}

function Get-OTHSysInfo {
    $os = $null; try { $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop } catch { }
    [ordered]@{
        'Machine'         = $env:COMPUTERNAME
        'Système'         = $(if ($os) { "$($os.Caption) ($($os.Version))" } else { [string][Environment]::OSVersion.VersionString })
        'Utilisateur'     = "$env:USERDOMAIN\$env:USERNAME"
        'Administrateur'  = $(if (Test-OTHAdmin) { 'oui' } else { 'non' })
        'PowerShell'      = [string]$PSVersionTable.PSVersion
        'Outil'           = "$($script:OTH.Product) $($script:OTH.Version)"
        'Session'         = $script:OTH.SessionId
        'Date (UTC)'      = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss')
        'Simulation'      = $(if ($script:OTH.DryRun) { 'oui (aucune modification)' } else { 'non' })
    }
}

# Exécute audit (par défaut) ou application. Retourne tous les résultats.
function Invoke-OTHRun {
    param([hashtable]$Cfg, [switch]$Apply)
    $results = @(); $plan = @()
    $mode = if ($Apply) { 'Application' } else { 'Audit' }
    if ($Apply -and -not $script:OTH.DryRun) { $script:OTH.Persist = $true }   # application réelle : journal autorisé
    Write-OTHLog INFO "$mode démarré"

    # --- DNS ---
    if ($Cfg.Dns)        { $plan += Get-OTHDnsPlan @($Cfg.Dns) }
    else                 { $results += Get-OTHDnsInfo }
    # --- NTP ---
    if ($Cfg.NtpServers) { $plan += Get-OTHNtpPlan @($Cfg.NtpServers) }
    else                 { $results += Get-OTHNtpInfo }
    # --- Windows Update ---
    if ($Cfg.UpdateMode) { $plan += Get-OTHUpdatePlan -Mode $Cfg.UpdateMode -Server $Cfg.UpdateServer }
    else                 { $results += Get-OTHUpdateInfo }

    # --- Politiques ---
    if ($Cfg.PolicyProfile) {
        $dir = Resolve-OTHPolicyDir $Cfg.PolicyPath
        if (-not $dir) {
            $results += New-OTHResult -Domain 'Policies' -Id 'LIB-001' -Title 'Bibliothèque de politiques' -Status 'Error' -Detail 'Dossier policies introuvable'
        } else {
            $mf = Test-OTHManifest $dir
            $live = $Apply -and -not $script:OTH.DryRun
            if (-not $mf.Valid) {
                $blocked = $live -and -not $Cfg.AllowUnsigned
                $results += New-OTHResult -Domain 'Policies' -Id 'LIB-INTEGRITY' -Title 'Intégrité de la bibliothèque' -Status $(if ($blocked) { 'Error' } else { 'Info' }) `
                    -Current $mf.Reason -Severity 'high' -Detail $(if ($blocked) { 'Application refusée (utilisez -AllowUnsigned en connaissance de cause)' } else { 'Bibliothèque non vérifiée' })
                Write-OTHLog WARN "Manifeste : $($mf.Reason)"
            } else {
                $results += New-OTHResult -Domain 'Policies' -Id 'LIB-INTEGRITY' -Title 'Intégrité de la bibliothèque' -Status 'Compliant' -Current "Manifeste OK (v$($mf.Version))"
            }
            # Signature (lot 4 bis) : état de confiance, mode soft (confirmation = case « non signée ») ou strict (refus)
            $sig = Get-OTHLibrarySignature $dir
            $dec = Get-OTHTrustDecision $sig.State $script:OTH.TrustMode $live
            $sigBlocked = (-not $dec.Allowed) -or ($dec.Confirm -and -not $Cfg.AllowUnsigned)
            $sigNames = @{ Trusted = 'signée et de confiance'; Untrusted = 'signée, émetteur inconnu'; Unsigned = 'non signée'; Tampered = 'ALTÉRÉE'; Expired = 'signature expirée' }
            $sigMsg = $dec.Message; if ($dec.Confirm -and -not $Cfg.AllowUnsigned) { $sigMsg += ' Cochez « Bibliothèque non signée » (-AllowUnsigned) pour confirmer.' }
            $results += New-OTHResult -Domain 'Policies' -Id 'LIB-SIGNATURE' -Title 'Signature de la bibliothèque' -Severity $(if ($sig.State -eq 'Tampered') { 'high' } else { 'medium' }) `
                -Status $(if ($sig.State -eq 'Trusted') { 'Compliant' } elseif ($live -and $sigBlocked) { 'Error' } else { 'Info' }) `
                -Current ($sigNames[$sig.State] + $(if ($sig.Signer) { ' : ' + $sig.Signer } else { '' }) + ' [mode ' + $script:OTH.TrustMode + ']') -Detail ($sig.Reason + ' ' + $sigMsg).Trim()
            if ($live -and $sigBlocked) { Write-OTHLog WARN "Bibliothèque refusée (signature : $($sig.State), mode $($script:OTH.TrustMode))" }
            if (-not ($live -and $sigBlocked) -and ($mf.Valid -or -not $live -or $Cfg.AllowUnsigned)) {
                $lib = Import-OTHPolicies -Dir $dir -PolicyProfile $Cfg.PolicyProfile
                foreach ($e in $lib.Errors) { $results += New-OTHResult -Domain 'Policies' -Id 'LIB-REJECT' -Title 'Politique rejetée' -Status 'Error' -Detail $e }
                $plan += $lib.Items
            }
        }
    }

    $results += @(Invoke-OTHPlan -Items $plan -Apply:$Apply)

    # NTP : recharger W32Time si quelque chose a été modifié
    if ($Apply -and -not $script:OTH.DryRun -and (@($results | Where-Object { $_.Domain -eq 'NTP' -and $_.Status -eq 'Applied' }).Count)) {
        $note = Invoke-OTHNtpRefresh
        $results += New-OTHResult -Domain 'NTP' -Id 'NTP-REFRESH' -Title 'Rechargement de W32Time' -Status 'Info' -Detail $note
    }
    # Windows Update : recharger wuauserv si quelque chose a été modifié
    if ($Apply -and -not $script:OTH.DryRun -and (@($results | Where-Object { $_.Domain -eq 'WindowsUpdate' -and $_.Status -eq 'Applied' }).Count)) {
        $note = Invoke-OTHUpdateRefresh
        $results += New-OTHResult -Domain 'WindowsUpdate' -Id 'WU-REFRESH' -Title 'Prise en compte par le service Windows Update' -Status 'Info' -Detail $note
    }
    Write-OTHLog INFO "$mode terminé : $(@($results).Count) résultat(s)"
    $results
}

function Format-OTHResultsText($Results) {
    $lines = foreach ($r in $Results) {
        $l = '{0,-12} {1,-14} {2}' -f $r.Status, $r.Id, $r.Title
        if ($r.Current -or $r.Expected) { $l += "`r`n{0,-27} actuel : {1}   attendu : {2}" -f '', $r.Current, $r.Expected }
        if ($r.After)  { $l += "   après : $($r.After)" }
        if ($r.Detail) { $l += "`r`n{0,-27} ! {1}" -f '', $r.Detail }
        $l
    }
    $lines -join "`r`n"
}

#endregion
#region Report.ps1
# ============================================================
#  OT-Harden - Rapport unique (HTML autonome + JSON + CSV)
# ============================================================

function ConvertTo-OTHHtml($s) { [System.Net.WebUtility]::HtmlEncode([string]$s) }

# Neutralise l'injection de formules (Excel) dans le CSV
function ConvertTo-OTHCsvSafe($s) {
    $t = [string]$s
    if ($t -match '^[=+\-@\t\r]') { return "'" + $t }
    $t
}

$script:StatusFr = @{
    Compliant = 'Conforme'; NonCompliant = 'Non conforme'; Info = 'Info'; Applied = 'Appliqué'
    WouldApply = 'Simulé'; Skipped = 'Ignoré'; Error = 'Erreur'
}
$script:DomainFr = [ordered]@{
    DNS = 'DNS'; NTP = 'Client NTP'; WindowsUpdate = 'Windows Update'; Policies = 'Politiques de durcissement'; Rollback = 'Restauration'
}

function Export-OTHReport {
    param([object[]]$Results, [string]$BasePath, [string]$Mode = 'Audit')
    $dir = Split-Path -Parent $BasePath
    if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $sys = Get-OTHSysInfo
    $Results = @($Results)

    # ---- JSON ----
    [pscustomobject]@{ system = $sys; mode = $Mode; results = $Results } |
        ConvertTo-Json -Depth 5 | Set-Content -LiteralPath ($BasePath + '.json') -Encoding UTF8

    # ---- CSV ----
    $Results | ForEach-Object {
        [pscustomobject]@{
            Domain = $_.Domain; Id = $_.Id; Title = ConvertTo-OTHCsvSafe $_.Title; Status = $_.Status
            Current = ConvertTo-OTHCsvSafe $_.Current; Expected = ConvertTo-OTHCsvSafe $_.Expected; After = ConvertTo-OTHCsvSafe $_.After
            Severity = $_.Severity; Impact = $_.Impact; Reboot = $_.Reboot; Detail = ConvertTo-OTHCsvSafe $_.Detail
        }
    } | Export-Csv -LiteralPath ($BasePath + '.csv') -NoTypeInformation -Encoding UTF8

    # ---- HTML ----
    $e = { param($x) ConvertTo-OTHHtml $x }
    $count = @{}; foreach ($s in $script:StatusFr.Keys) { $count[$s] = @($Results | Where-Object Status -eq $s).Count }
    $scored = $count.Compliant + $count.NonCompliant + $count.Applied + $count.Error + $count.WouldApply
    $score = if ($scored) { [math]::Round(100 * ($count.Compliant + $count.Applied) / $scored) } else { 0 }
    $attention = @($Results | Where-Object { $_.Status -in 'NonCompliant', 'Error', 'WouldApply' -and $_.Impact -in 'medium', 'high' })

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine(@'
<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Rapport WerbOTHarden</title>
<style>
:root{--bg:#fff;--fg:#1b1f24;--mut:#5b6573;--line:#d8dde3;--card:#f5f7f9;--ok:#116329;--ko:#a40e26;--wa:#8a5300;--in:#0b4f9c}
@media(prefers-color-scheme:dark){:root{--bg:#14181d;--fg:#e6e9ed;--mut:#9aa5b1;--line:#2b333c;--card:#1c222a;--ok:#56d364;--ko:#ff7b72;--wa:#e3b341;--in:#79c0ff}}
body{margin:0;padding:1.5rem 1rem;background:var(--bg);color:var(--fg);font:14px/1.45 system-ui,Segoe UI,sans-serif}
main{max-width:1100px;margin:auto}h1{margin:0 0 .25rem}h2{margin:2rem 0 .5rem;border-bottom:1px solid var(--line);padding-bottom:.25rem}
.mut{color:var(--mut)}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:.6rem;margin:1rem 0}
.card{background:var(--card);border:1px solid var(--line);border-radius:6px;padding:.6rem .8rem}.card b{display:block;font-size:1.6rem}
dl{display:grid;grid-template-columns:max-content 1fr;gap:.2rem 1rem}dt{color:var(--mut)}dd{margin:0}
.wrap{overflow-x:auto}table{border-collapse:collapse;width:100%}th,td{text-align:left;padding:.4rem .5rem;border-bottom:1px solid var(--line);vertical-align:top}
th{color:var(--mut);font-weight:600}td.v{font-family:Consolas,monospace;font-size:12px;word-break:break-word}
.s{font-weight:600;white-space:nowrap}.s-Compliant,.s-Applied{color:var(--ok)}.s-NonCompliant,.s-Error{color:var(--ko)}.s-WouldApply,.s-Skipped{color:var(--wa)}.s-Info{color:var(--in)}
</style></head><body><main>
'@)
    [void]$sb.AppendLine("<h1>Rapport WerbOTHarden</h1><div class='mut'>$(& $e $Mode) - $(& $e $sys['Machine']) - $(& $e $sys['Date (UTC)'])</div>")
    if ($script:OTH.DryRun) { [void]$sb.AppendLine("<p class='s s-WouldApply'>Mode simulation : aucune modification n'a été effectuée.</p>") }

    [void]$sb.AppendLine("<div class='grid'><div class='card'>Conformité<b>$score %</b></div>")
    foreach ($s in 'Compliant', 'NonCompliant', 'Applied', 'WouldApply', 'Error', 'Skipped', 'Info') {
        if ($count[$s]) { [void]$sb.AppendLine("<div class='card'>$(& $e $script:StatusFr[$s])<b class='s-$s'>$($count[$s])</b></div>") }
    }
    [void]$sb.AppendLine('</div>')

    [void]$sb.AppendLine('<h2>Machine</h2><dl>')
    foreach ($k in $sys.Keys) { [void]$sb.AppendLine("<dt>$(& $e $k)</dt><dd>$(& $e $sys[$k])</dd>") }
    [void]$sb.AppendLine('</dl>')

    if ($attention.Count) {
        [void]$sb.AppendLine("<h2>Points d'attention ($($attention.Count))</h2><ul>")
        foreach ($a in $attention) { [void]$sb.AppendLine("<li><span class='s s-$($a.Status)'>$(& $e $script:StatusFr[$a.Status])</span> <b>$(& $e $a.Id)</b> $(& $e $a.Title) <span class='mut'>(impact OT : $(& $e $a.Impact))</span></li>") }
        [void]$sb.AppendLine('</ul>')
    }

    foreach ($d in ($Results | Select-Object -ExpandProperty Domain -Unique)) {
        $title = if ($script:DomainFr.Contains($d)) { $script:DomainFr[$d] } else { $d }
        [void]$sb.AppendLine("<h2>$(& $e $title)</h2><div class='wrap'><table><tr><th>Statut</th><th>Id</th><th>Élément</th><th>Actuel</th><th>Attendu</th><th>Après</th><th>Impact</th><th>Détail</th></tr>")
        foreach ($r in ($Results | Where-Object Domain -eq $d)) {
            $st = if ($script:StatusFr.ContainsKey($r.Status)) { $script:StatusFr[$r.Status] } else { $r.Status }
            $imp = (& $e $r.Impact) + $(if ($r.Reboot) { ' / redémarrage' } else { '' })
            [void]$sb.AppendLine("<tr><td class='s s-$($r.Status)'>$(& $e $st)</td><td>$(& $e $r.Id)</td><td>$(& $e $r.Title)</td><td class='v'>$(& $e $r.Current)</td><td class='v'>$(& $e $r.Expected)</td><td class='v'>$(& $e $r.After)</td><td>$imp</td><td>$(& $e $r.Detail)</td></tr>")
        }
        [void]$sb.AppendLine('</table></div>')
    }
    [void]$sb.AppendLine("<p class='mut'>Généré par $(& $e $script:OTH.Product) $(& $e $script:OTH.Version) - $(& $e $script:OTH.Author) - rapport local, sans donnée secrète.</p></main></body></html>")
    Set-Content -LiteralPath ($BasePath + '.html') -Value $sb.ToString() -Encoding UTF8
    $BasePath + '.html'
}

#endregion
#region SelfTest.ps1
# ============================================================
#  OT-Harden - Auto-tests (aucune modification du système : HKCU de test uniquement)
# ============================================================

function Invoke-OTHSelfTests {
    $results = New-Object System.Collections.ArrayList
    function Run-Test([string]$Name, [scriptblock]$Body) {
        try {
            $r = & $Body
            if ($r -is [string] -and $r -like 'SKIP*') { $st = 'SKIP'; $d = $r }
            elseif ($r -eq $true) { $st = 'OK'; $d = '' }
            else { $st = 'ECHEC'; $d = "Résultat : $r" }
        } catch { $st = 'ECHEC'; $d = $_.Exception.Message }
        [void]$results.Add([pscustomobject]@{ Test = $Name; Statut = $st; Detail = $d })
    }
    # Serveur TCP factice (boucle locale, un seul client) : lit la requête puis répond ; ReadFirst=$false répond tout de suite (bannière)
    function Start-MockTcp([byte[]]$Reply, [bool]$ReadFirst = $true) {
        $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0); $l.Start()
        $ps = [powershell]::Create()
        [void]$ps.AddScript({
            param($l, $bytes, $readFirst)
            try {
                $c = $l.AcceptTcpClient(); $s = $c.GetStream(); $s.ReadTimeout = 1500
                if ($readFirst) { $buf = New-Object byte[] 512; try { [void]$s.Read($buf, 0, 512) } catch { } }
                $s.Write($bytes, 0, $bytes.Length); $s.Flush(); Start-Sleep -Milliseconds 300; $c.Close()
            } catch { }
        }).AddArgument($l).AddArgument($Reply).AddArgument($ReadFirst)
        [void]$ps.BeginInvoke()
        @{ Listener = $l; Ps = $ps; Port = [int]([System.Net.IPEndPoint]$l.LocalEndpoint).Port }
    }
    function Stop-MockTcp($m) { try { $m.Listener.Stop() } catch { }; try { $m.Ps.Dispose() } catch { } }
    $isWin = ($PSVersionTable.PSEdition -eq 'Desktop') -or ($PSVersionTable.Platform -eq 'Win32NT')
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('oth_' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    $savedDry = $script:OTH.DryRun; $savedBk = $script:OTH.Backups; $savedData = $script:OTH.DataDir; $savedSid = $script:OTH.SessionId; $savedPersist = $script:OTH.Persist; $savedTemp = $script:OTH.TempDir
    # Les tests de signature utilisent leurs propres certificats : l'épinglage du paquet (certificat de production) est neutralisé le temps des tests
    $savedPinned = $script:OTHPinnedTrust; $script:OTHPinnedTrust = @(); $savedSessionTrust = $script:SigSessionTrust; $script:SigSessionTrust = @{}
    $script:OTH.DataDir = $tmp; $script:OTH.SessionId = '20000101-000000-test'; $script:OTH.Persist = $false; $script:OTH.TempDir = Join-Path $tmp 'wrk'
    $script:OTH.Backups = New-Object System.Collections.ArrayList
    $testKey = 'HKCU:\Software\OTHardenSelfTest'

    try {
        Run-Test 'Validation hôte/IP/URL : valeurs légitimes' {
            (Test-OTHHost 'pool.ntp.org') -and (Test-OTHHost '10.0.0.1') -and (Test-OTHIp '192.168.1.1') -and (Test-OTHUrl 'http://wsus.local:8530')
        }
        Run-Test 'Validation : injections refusées' {
            $bad = @('a; calc', '1.1.1.1 | whoami', '$(calc)', 'a"b', 'a`b', 'x & dir', '')
            (-not ($bad | Where-Object { Test-OTHHost $_ })) -and (-not (Test-OTHUrl 'http://a/b;calc')) -and (-not (Test-OTHUrl 'file:///c:/x')) -and (-not (Test-OTHIp 'fe80::1%eth0 x'))
        }
        Run-Test 'Config : mode Server sans URL refusé' {
            try { Test-OTHConfig @{ UpdateMode = 'Server' }; $false } catch { $_.Exception.Message -like '*requiert*' }
        }
        Run-Test 'Plans Windows Update : 4 modes cohérents' {
            $s = Get-OTHUpdatePlan -Mode Server -Server 'http://wsus:8530'
            $b = Get-OTHUpdatePlan -Mode Blocked
            $u = Get-OTHUpdatePlan -Mode Unmanaged
            $srv = $s | Where-Object { $_.Target.Name -eq 'WUServer' }
            $dis = $b | Where-Object { $_.Target.Name -eq 'DisableWindowsUpdateAccess' }
            $una = $u | Where-Object { $_.Target.Name -eq 'NoAutoUpdate' }
            ($srv.Target.Ensure -eq 'present') -and ($srv.Target.Value -eq 'http://wsus:8530') -and ($dis.Target.Ensure -eq 'present') -and ($una.Target.Ensure -eq 'absent') -and ($b | Where-Object { $_.Type -eq 'service' })
        }
        Run-Test 'Plan NTP : format NtpServer avec flag 0x9' {
            (Get-OTHNtpPlan @('a.example', '10.1.1.1') | Where-Object Id -eq 'NTP-002').Target.Value -eq 'a.example,0x9 10.1.1.1,0x9'
        }
        Run-Test 'Politique : clé hors HKLM\SOFTWARE|SYSTEM refusée' {
            $p = [pscustomobject]@{ id = 'WIN-TST-001'; title = 't'; os = 'windows'; severity = 'low'; ot_impact = 'none'; profiles = @('safe'); type = 'registry'
                target = [pscustomobject]@{ hive = 'HKCU'; path = 'SOFTWARE\x'; name = 'n'; kind = 'DWord'; value = 1 } }
            $e1 = @(Test-OTHPolicyDef $p).Count
            $p.target = [pscustomobject]@{ hive = 'HKLM'; path = 'SOFTWARE\..\SAM'; name = 'n'; kind = 'DWord'; value = 1 }
            $e2 = @(Test-OTHPolicyDef $p).Count
            $p.target = [pscustomobject]@{ hive = 'HKLM'; path = 'SOFTWARE\Vendor'; name = 'n'; kind = 'DWord'; value = 'abc' }
            $e3 = @(Test-OTHPolicyDef $p).Count
            ($e1 -gt 0) -and ($e2 -gt 0) -and ($e3 -gt 0)
        }
        Run-Test 'Bibliothèque : baseline chargée et valide' {
            $dir = Resolve-OTHPolicyDir $null
            if (-not $dir) { return 'SKIP : dossier policies introuvable' }
            $l = Import-OTHPolicies -Dir $dir -PolicyProfile 'standard'
            ($l.Errors.Count -eq 0) -and ($l.Items.Count -gt 0)
        }
        Run-Test 'Manifeste : altération détectée' {
            $pd = Join-Path $tmp 'pol'; New-Item -ItemType Directory -Path (Join-Path $pd 'windows') -Force | Out-Null
            $f = Join-Path $pd 'windows\a.json'; Set-Content -LiteralPath $f -Value '{"schema_version":1,"policies":[]}' -Encoding UTF8
            $h = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash
            @{ version = '1'; files = @(@{ path = 'windows/a.json'; sha256 = $h }) } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $pd 'manifest.json') -Encoding UTF8
            $ok = (Test-OTHManifest $pd).Valid
            Add-Content -LiteralPath $f -Value ' '
            $tampered = -not (Test-OTHManifest $pd).Valid
            Set-Content -LiteralPath $f -Value '{"schema_version":1,"policies":[]}' -Encoding UTF8
            Set-Content -LiteralPath (Join-Path $pd 'windows\extra.json') -Value '{}' -Encoding UTF8
            $extra = -not (Test-OTHManifest $pd).Valid
            $ok -and $tampered -and $extra
        }
        Run-Test 'Zéro trace : un audit n''écrit ni journal ni dossier' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.Persist = $false; $script:OTH.DryRun = $false
            $null = Invoke-OTHRun -Cfg @{}
            Write-OTHLog INFO 'ne doit pas être écrit'
            -not (Test-Path -LiteralPath (Join-Path $tmp 'logs')) -and -not (Test-Path -LiteralPath (Join-Path $tmp 'state'))
        }
        Run-Test 'Zéro trace : fichier temporaire de session supprimé' {
            $f = New-OTHTempPath 'rapport.html'
            Set-Content -LiteralPath $f -Value 'x'
            $existed = Test-Path -LiteralPath $f
            Remove-OTHTemp
            $existed -and -not (Test-Path -LiteralPath $script:OTH.TempDir)
        }
        Run-Test 'Zéro trace : purge supprime journal et états, rien d''autre' {
            $script:OTH.SessionId = '20000101-000000-abcd'
            $script:OTH.Persist = $true
            Write-OTHLog INFO 'a purger'
            Add-OTHBackup @{ Type = 'registry'; Path = 'HKCU:\x'; Name = 'n'; Existed = $false; Kind = $null; Value = $null }
            $foreign = Join-Path $tmp 'autre.txt'; Set-Content -LiteralPath $foreign -Value 'garde-moi'
            $before = (Test-Path -LiteralPath (Join-Path $tmp 'logs')) -and (Test-Path -LiteralPath (Join-Path $tmp 'state'))
            $null = Clear-OTHTraces
            $after = -not (Test-Path -LiteralPath (Join-Path $tmp 'logs')) -and -not (Test-Path -LiteralPath (Join-Path $tmp 'state'))
            $script:OTH.SessionId = '20000101-000000-test'; $script:OTH.Persist = $false
            $script:OTH.Backups = New-Object System.Collections.ArrayList
            $before -and $after -and (Test-Path -LiteralPath $foreign)
        }
        Run-Test 'Registre : application, sauvegarde et rollback' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            Remove-Item -LiteralPath $testKey -Recurse -Force -ErrorAction SilentlyContinue
            $script:OTH.DryRun = $false
            $it = New-OTHItem -Domain 'T' -Id 'T-1' -Title 't' -Type 'registry' -Target @{ Path = $testKey; Name = 'V'; Kind = 'DWord'; Value = 7; Ensure = 'present' }
            $it2 = New-OTHItem -Domain 'T' -Id 'T-2' -Title 't' -Type 'registry' -Target @{ Path = $testKey; Name = 'S'; Kind = 'String'; Value = 'x y'; Ensure = 'present' }
            $before = @(Invoke-OTHPlan -Items @($it, $it2))
            $ap = @(Invoke-OTHPlan -Items @($it, $it2) -Apply)
            $applied = (Get-ItemProperty -LiteralPath $testKey).V -eq 7
            $again = @(Invoke-OTHPlan -Items @($it, $it2) -Apply)
            $rb = @(Invoke-OTHRollback -SessionId 'last')
            $gone = -not (Get-OTHRegState -Path $testKey -Name 'V').Exists
            ($before[0].Status -eq 'NonCompliant') -and ($ap[0].Status -eq 'Applied') -and $applied -and ($again[0].Status -eq 'Compliant') -and ($rb.Count -eq 2) -and $gone
        }
        Run-Test 'Simulation : rien n''est modifié' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            Remove-Item -LiteralPath $testKey -Recurse -Force -ErrorAction SilentlyContinue
            $script:OTH.DryRun = $true
            $it = New-OTHItem -Domain 'T' -Id 'T-3' -Title 't' -Type 'registry' -Target @{ Path = $testKey; Name = 'V'; Kind = 'DWord'; Value = 1; Ensure = 'present' }
            $r = @(Invoke-OTHPlan -Items @($it) -Apply)
            $script:OTH.DryRun = $false
            ($r[0].Status -eq 'WouldApply') -and -not (Test-Path -LiteralPath $testKey)
        }
        Run-Test 'Rapport : HTML échappé, CSV neutralisé, 3 formats' {
            $res = @(
                (New-OTHResult -Domain 'DNS' -Id 'X-1' -Title '<script>alert(1)</script>' -Status 'NonCompliant' -Current '=cmd|calc' -Impact 'medium'),
                (New-OTHResult -Domain 'NTP' -Id 'X-2' -Title 'ok' -Status 'Compliant')
            )
            $base = Join-Path $tmp 'rep'
            $null = Export-OTHReport -Results $res -BasePath $base
            $h = Get-Content -LiteralPath ($base + '.html') -Raw -Encoding UTF8
            $c = Get-Content -LiteralPath ($base + '.csv') -Raw -Encoding UTF8
            $j = Get-Content -LiteralPath ($base + '.json') -Raw -Encoding UTF8 | ConvertFrom-Json
            ($h -notmatch '<script>alert') -and ($h -match '&lt;script&gt;') -and ($c -match "'=cmd") -and ($j.results.Count -eq 2)
        }
        # ---------------- Outils réseau ----------------
        Run-Test 'Réseau : catalogue cohérent (clés uniques, paramètres connus, menu)' {
            $tools = @(Get-OTHNetTools)
            $keys = @($tools | ForEach-Object { $_.Key })
            $okParams = -not (@($tools | ForEach-Object { @($_.Req) + @($_.Opt) } | Where-Object { $_ -and -not $script:NetParamLabel.Contains($_) }).Count)
            $menu = @('diag', 'test', 'link', 'indus', 'it', 'expo', 'conf', 'boot', 'fw' | ForEach-Object { Get-OTHNetMenuItems $_ })
            ($keys.Count -eq @($keys | Select-Object -Unique).Count) -and $okParams -and ($menu.Count -eq $tools.Count) -and
                -not (@($tools | Where-Object { $_.Group -in 'diag', 'expo' -and ($_.Active -or $_.Mutating) }).Count)
        }
        Run-Test 'Démarrage : programme validé (chemin local, extension, dossiers refusés), plan simulé sans écriture, retrait' {
            $script:OTH.Persist = $false
            $exe = Join-Path ([Environment]::GetFolderPath('System')) 'notepad.exe'
            $bad = { param($p) try { [void](Test-OTHNetParams 'bootadd' $p); $false } catch { $true } }
            $refus = (& $bad @{ Exe = '\\serveur\partage\a.exe' }) -and (& $bad @{ Exe = 'a.exe' }) -and (& $bad @{ Exe = 'C:\Windows\..\Windows\notepad.exe' }) -and (& $bad @{ Exe = 'C:\inexistant\a.exe' }) -and
                (& $bad @{ Exe = (Join-Path ([Environment]::GetFolderPath('System')) 'drivers\etc\hosts') }) -and (& $bad @{ Exe = $exe; ExeName = 'a"b' }) -and (& $bad @{ Exe = $exe; ExeArgs = 'x" y' }) -and
                (& $bad @{ Exe = ($exe + ':flux.exe') }) -and (& $bad @{ Exe = ($env:TEMP + '\x.exe') })
            $o = Test-OTHNetParams 'bootadd' @{ Exe = $exe; ExeArgs = '/min' }
            $f0 = & { @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count }
            $script:OTH.DryRun = $true
            $r = @(Invoke-OTHNetTool -Key 'bootadd' -Params @{ Exe = $exe; ExeName = 'WerbOTH-Test'; ExeArgs = '/min' } -Apply)
            $d = @(Invoke-OTHNetTool -Key 'bootdel' -Params @{ ExeName = 'WerbOTH-Test-Absent' } -Apply)
            $script:OTH.DryRun = $false
            $ecrit = (Get-OTHRegState -Path $script:BootRunKey -Name 'WerbOTH-Test').Exists
            $item = Get-OTHBootAddItem $o
            $refus -and ($o.ExeName -like 'WerbOTH_notepad') -and ($r | Where-Object Id -eq 'BOOT-INFO') -and ($r | Where-Object { $_.Status -eq 'WouldApply' }) -and ($d | Where-Object { $_.Status -eq 'Compliant' }) -and
                (-not $ecrit) -and ($item.Target.Value -eq ('"' + $exe + '" /min')) -and ($item.Target.Path -like 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run') -and
                (-not $script:OTH.Persist) -and ((@(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count) -eq $f0)
        }
        Run-Test 'Menu par intention : familles, natures (lecture seule / trafic / modifie), audit complet en tête, aucune action orpheline' {
            $menu = @(Get-OTHMenu)
            $fam = @($menu | ForEach-Object { $_.Family } | Where-Object { $_ } | Select-Object -Unique)
            $famOk = -not (@($fam | Where-Object { -not $script:OTHFamilies.Contains($_) }).Count)
            $items = @($menu | ForEach-Object { $_.Items })
            $natOk = -not (@($items | Where-Object { $_.Nature -notin 'read', 'net', 'write' }).Count)
            # cohérence : une action qui modifie (Apply) est « write » ; une action « read » ne modifie jamais
            $coh = -not (@($items | Where-Object { ($_.Apply -and $_.Nature -ne 'write') -or ((-not $_.Apply) -and $_.Nature -eq 'write') }).Count)
            $voir = @($menu | Where-Object { $_.Family -eq 'VOIR' } | ForEach-Object { $_.Items })
            $voirOk = -not (@($voir | Where-Object { $_.Nature -ne 'read' }).Count)
            $tester = @($menu | Where-Object { $_.Family -eq 'TESTER' } | ForEach-Object { $_.Items })
            $testerOk = -not (@($tester | Where-Object { $_.Nature -ne 'net' }).Count)
            $conf = @($menu | Where-Object { $_.Family -in 'CONFIGURER', 'DURCIR' } | ForEach-Object { $_.Items })
            $confOk = -not (@($conf | Where-Object { $_.Nature -ne 'write' }).Count)
            $keys = @($items | ForEach-Object { $_.Key })
            ($menu[0].Section -eq 'Audit complet') -and (-not $menu[0].Family) -and $famOk -and $natOk -and $coh -and $voirOk -and $testerOk -and $confOk -and
                ($keys.Count -eq @($keys | Select-Object -Unique).Count) -and ($fam.Count -eq 5) -and ($items.Count -ge 40)
        }
        Run-Test 'Diagnostic du poste : comptes, protection, persistance en lecture seule (aucune erreur, aucune écriture, aucun secret)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.Persist = $false
            $f0 = & { @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count }
            $keys = 'admins', 'accounts', 'pwdpol', 'seclog', 'defender', 'bitlocker', 'certs', 'tasks', 'svcauto'
            $bad = @()
            foreach ($k in $keys) {
                $r = @(Invoke-OTHAuditTool -Key $k)
                if (-not $r.Count -or @($r | Where-Object { $_.Status -eq 'Error' }).Count) { $bad += $k }
                # aucun secret : ni clé de récupération BitLocker (48 chiffres par groupes de 6), ni mot de passe
                if (@($r | Where-Object { (([string]$_.Current + ' ' + [string]$_.Detail) -match '\d{6}-\d{6}-\d{6}-\d{6}') }).Count) { $bad += "$k (secret)" }
            }
            $adm = @(Invoke-OTHAuditTool -Key 'admins')
            $adminOk = @($adm | Where-Object { $_.Id -eq 'AUD-ADM-N' }).Count -eq 1
            $acc = @(Invoke-OTHAuditTool -Key 'accounts')
            $accOk = @($acc | Where-Object { $_.Id -eq 'AUD-ACC' }).Count -ge 1
            if ($bad.Count) { return "Outils en erreur : $($bad -join ', ')" }
            $adminOk -and $accOk -and (-not $script:OTH.Persist) -and ((@(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count) -eq $f0)
        }
        Run-Test 'Pare-feu : paramètres validés, profils et règles simulés sans écriture ni sauvegarde, restauration cohérente' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.Persist = $false
            $bad = { param($k, $p) try { [void](Test-OTHNetParams $k $p); $false } catch { $true } }
            $refus = (& $bad 'fwset' @{ FwProfile = 'Public' }) -and (& $bad 'fwset' @{ FwProfile = 'Autre'; FwIn = 'block' }) -and (& $bad 'fwset' @{ FwProfile = 'Public'; FwIn = 'tout' }) -and
                (& $bad 'fwadd' @{ RuleName = 'a'; RuleDir = 'in'; RuleAction = 'allow'; RuleProto = 'tcp'; RulePorts = '502' }) -and
                (& $bad 'fwadd' @{ RuleName = 'a'; RuleDir = 'in'; RuleAction = 'allow'; RuleProto = 'tcp'; RuleAddr = '10.0.0.0/24' }) -and
                (& $bad 'fwadd' @{ RuleName = 'a'; RuleDir = 'in'; RuleAction = 'allow'; RuleProto = 'tcp'; RulePorts = '502'; RuleAddr = 'Any' }) -and
                (& $bad 'fwadd' @{ RuleName = 'a'; RuleDir = 'in'; RuleAction = 'allow'; RuleProto = 'tcp'; RulePorts = '70000'; RuleAddr = '10.0.0.1' }) -and
                (& $bad 'fwadd' @{ RuleName = 'a'; RuleDir = 'in'; RuleAction = 'block'; RuleProto = 'any'; RulePorts = '80' }) -and
                (& $bad 'fwadd' @{ RuleName = 'a"b'; RuleDir = 'in'; RuleAction = 'block'; RuleProto = 'tcp' }) -and (& $bad 'fwadd' @{ RuleName = 'a'; RuleDir = 'in'; RuleAction = 'block'; RuleProto = 'tcp'; RuleAddr = '300.1.1.1' }) -and
                (& $bad 'fwstate' @{ RuleName = 'x'; RuleEnable = 'peut-être' })
            $ok1 = Test-OTHNetParams 'fwadd' @{ RuleName = 'Supervision'; RuleDir = 'in'; RuleAction = 'allow'; RuleProto = 'tcp'; RulePorts = '502,44818,1000-2000'; RuleAddr = '10.0.0.0/24,LocalSubnet,10.1.0.1-10.1.0.9' }
            $o = Test-OTHNetParams 'fwset' @{ FwProfile = 'public'; FwState = 'on'; FwIn = 'block' }
            $normOk = ($o.FwProfile -eq 'Public') -and ($o.FwState -eq $true) -and ($o.FwIn -eq 'Block') -and ($ok1.RulePorts -eq '502,44818,1000-2000') -and ($ok1.FwProfile -eq 'All')
            # lecture réelle de l'état des profils (COM, lecture seule)
            $st = Get-OTHFwProfileState 'Public'
            $readOk = ($st.Enabled -is [bool]) -and ($st.In -in 'Allow', 'Block') -and ($st.Out -in 'Allow', 'Block')
            $nB = $script:OTH.Backups.Count
            $script:OTH.DryRun = $true
            $r1 = @(Invoke-OTHNetTool -Key 'fwset' -Params @{ FwProfile = 'Public'; FwState = 'on'; FwIn = $(if ($st.In -eq 'Block') { 'allow' } else { 'block' }) } -Apply)
            $r2 = @(Invoke-OTHNetTool -Key 'fwadd' -Params @{ RuleName = 'WerbOTH Test Simulation'; RuleDir = 'in'; RuleAction = 'allow'; RuleProto = 'tcp'; RulePorts = '49999'; RuleAddr = '192.0.2.0/24' } -Apply)
            $r3 = @(Invoke-OTHNetTool -Key 'fwdel' -Params @{ RuleName = 'WerbOTH Test Simulation' } -Apply)
            $r4 = @(Invoke-OTHNetTool -Key 'fwstate' -Params @{ RuleName = 'WerbOTH règle inexistante 12345'; RuleEnable = 'off' } -Apply)
            $script:OTH.DryRun = $false
            $simOk = (@($r1 | Where-Object Status -eq 'WouldApply').Count -eq 1) -and (@($r2 | Where-Object Status -eq 'WouldApply').Count -eq 1) -and (@($r3 | Where-Object Status -eq 'Compliant').Count -eq 1) -and (@($r4 | Where-Object Status -eq 'Skipped').Count -eq 1)
            $noWrite = (@(Find-OTHFwRules 'WerbOTH - WerbOTH Test Simulation').Count -eq 0) -and ($script:OTH.Backups.Count -eq $nB) -and (-not $script:OTH.Persist) -and ((Get-OTHFwProfileState 'Public').In -eq $st.In)
            # éléments du moteur : valeurs COM attendues (entrant = 1, autorise = 1, tcp = 6) et groupe
            $it = Get-OTHFwAddItem $ok1.Clone()
            $itemOk = ($it.Target.Direction -eq 1) -and ($it.Target.Action -eq 1) -and ($it.Target.Protocol -eq 6) -and ($it.Target.Name -eq 'WerbOTH - Supervision') -and ($it.Target.Profiles -eq 7)
            # rollback : une entrée inconnue est refusée clairement
            $rb = try { Restore-OTHFwEntry ([pscustomobject]@{ Type = 'fwrule'; Op = 'inconnue'; Name = 'x' }); $false } catch { $true }
            $refus -and $normOk -and $readOk -and $simOk -and $noWrite -and $itemOk -and $rb
        }
        Run-Test 'Inventaire : relevé complet au format 1.1 (sans clé de licence ni nom d''utilisateur), export JSON UTF-8 sans BOM seulement sur demande' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.Persist = $false
            $f0 = & { @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count }
            $r = Get-OTHInventory
            $js = $r | ConvertTo-Json -Depth 8
            $back = $js | ConvertFrom-Json
            $struct = ($r.schemaVersion -eq '1.1') -and ($r.generator -like 'WerbOTHarden *') -and $r.machine.hostname -and ($r.applications -is [array] -or $r.applicationCount -eq 0) -and ($r.applicationCount -eq @($r.applications).Count) -and
                ($back.machine.os.architecture -in 'x64', 'x86') -and ($null -ne $back.collectionErrors)
            # AUCUN secret : ni clé de licence complète (5 groupes de 5), ni collectedBy
            $secret = ($js -match '[A-Z0-9]{5}(-[A-Z0-9]{5}){4}') -or ($r.Contains('collectedBy')) -or ($js -match '"(productKey|oemKey|installedKey)"')
            $noWrite = (@(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count) -eq $f0
            # export : seulement sur demande, UTF-8 sans BOM, refus d'un chemin invalide
            $dir = Join-Path $tmp ('inv_' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $dir | Out-Null
            $ex = Export-OTHInventoryJson -Report $r -Path $dir
            $bytes = [IO.File]::ReadAllBytes($ex)
            $bomOk = -not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
            $name = ($ex -like '*.json') -and ((Split-Path -Leaf $ex) -like ($env:COMPUTERNAME + '_*.json'))
            $bad = { param($p) try { [void](Export-OTHInventoryJson -Report $r -Path $p); $false } catch { $true } }
            $refus = (& $bad ($dir + '\x.txt')) -and (& $bad ($dir + '\absent\x.json')) -and (& $bad '')
            Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
            $tool = @(Invoke-OTHAuditTool -Key 'inventory')
            $toolOk = (@($tool | Where-Object Status -eq 'Error').Count -eq 0) -and ($tool | Where-Object Id -eq 'INV-MACHINE') -and ($tool | Where-Object Id -eq 'INV-APPS-N') -and $script:OTH.LastInventory
            $struct -and (-not $secret) -and $noWrite -and $bomOk -and $name -and $refus -and $toolOk -and (-not $script:OTH.Persist)
        }
        Run-Test 'Réseau : cibles légitimes acceptées, injections refusées' {
            $ok = (Test-OTHNetTarget '10.0.0.5') -and (Test-OTHNetTarget 'plc-01.usine.local') -and (Test-OTHNetTarget 'fe80::1')
            $bad = @('a; calc', '-n 100', '1.1.1.1 | whoami', '$(calc)', 'a b', 'x&dir', '', 'fe80::1%eth0', '`whoami`', '.hidden')
            $ko = -not (@($bad | Where-Object { Test-OTHNetTarget $_ }).Count)
            $al = (Test-OTHNetAlias 'Ethernet 2') -and -not (Test-OTHNetAlias "x' OR '1'='1") -and -not (Test-OTHNetAlias 'a\b')
            $ok -and $ko -and $al
        }
        Run-Test 'Réseau : paramètres (port, compteur, préfixe, IP, passerelle) validés' {
            function Bad($k, $h) { try { [void](Test-OTHNetParams $k $h); $false } catch { $true } }
            $g = Test-OTHNetParams 'ping' @{ Target = '10.0.0.1' }
            (Bad 'port' @{ Target = '10.0.0.1'; Port = '0' }) -and (Bad 'port' @{ Target = '10.0.0.1'; Port = '70000' }) -and (Bad 'port' @{ Target = '10.0.0.1' }) -and
            (Bad 'ping' @{ Target = '10.0.0.1'; Count = '99' }) -and ($g.Count -eq 4) -and (Bad 'ping' @{}) -and
            (Bad 'resolve' @{ Target = 'a.b'; DnsServer = 'pas-une-ip' }) -and
            (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '10.0.0.0'; Prefix = '24' }) -and (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '10.0.0.255'; Prefix = '24' }) -and
            (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '127.0.0.1'; Prefix = '8' }) -and (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '10.0.0.20'; Prefix = '33' }) -and
            (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '10.0.0.20'; Prefix = '24'; Gateway = '10.0.1.1' }) -and (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '10.0.0.20'; Prefix = '24'; Gateway = '10.0.0.20' }) -and
            -not (Bad 'ipset' @{ Iface = 'Ethernet'; Ip = '10.0.0.20'; Prefix = '24'; Gateway = '10.0.0.1' })
        }
        Run-Test 'Réseau : conversions masque <-> préfixe' {
            (ConvertTo-OTHMask 24) -eq '255.255.255.0' -and (ConvertTo-OTHMask 30) -eq '255.255.255.252' -and (ConvertTo-OTHMask 8) -eq '255.0.0.0' -and
            (ConvertTo-OTHPrefix '255.255.254.0') -eq 23 -and (ConvertTo-OTHPrefix (ConvertTo-OTHMask 17)) -eq 17
        }
        Run-Test 'Réseau : table TCP (cmdlet et repli .NET/netstat) voit un port en écoute' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
            $l.Start()
            try {
                $port = ([System.Net.IPEndPoint]$l.LocalEndpoint).Port
                $a = @(Get-OTHTcpTable | Where-Object { $_.State -eq 'Listen' -and $_.LocalPort -eq $port })
                $b = @(Get-OTHTcpTable -NoCmdlet | Where-Object { $_.State -eq 'Listen' -and $_.LocalPort -eq $port })
                ($a.Count -ge 1) -and ($b.Count -ge 1) -and ($b[0].Pid -eq $PID) -and ($b[0].Process)
            } finally { $l.Stop() }
        }
        Run-Test 'Réseau : diagnostics locaux sans erreur et sans trace disque' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.DryRun = $false; $script:OTH.Persist = $false
            $snap = { @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName + '|' + $_.Length }) -join ';' }
            $files0 = & $snap
            $bad = @()
            foreach ($t in (Get-OTHNetTools | Where-Object { $_.Group -in 'diag', 'expo' })) {
                $r = @(Invoke-OTHNetTool -Key $t.Key -Params @{})
                if (-not $r.Count -or @($r | Where-Object { $_.Status -eq 'Error' }).Count) { $bad += $t.Key + ':' + (($r | Where-Object Status -eq 'Error' | Select-Object -First 1).Detail) }
            }
            if ($bad.Count) { return "Échec : $($bad -join ' | ')" }
            ((& $snap) -eq $files0) -and -not $script:OTH.Persist
        }
        Run-Test 'Réseau : ping et test de port en boucle locale' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $p = @(Invoke-OTHNetTool -Key 'ping' -Params @{ Target = '127.0.0.1'; Count = '2' })
            $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0); $l.Start()
            try { $open = [int]([System.Net.IPEndPoint]$l.LocalEndpoint).Port } finally { $l.Stop() }
            $c = @(Invoke-OTHNetTool -Key 'port' -Params @{ Target = '127.0.0.1'; Port = "$open" })
            ($p[0].Status -eq 'Info') -and ($c[0].Current -like 'FERMÉ*')
        }
        Run-Test 'Réseau : adresse IP en simulation, rien n''est modifié ; cache DNS simulé sans journal' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $names = Get-OTHNetAdapterNames
            $cfg = @(Get-OTHAdapters) | Select-Object -First 1
            if (-not $cfg -or -not $names[[int]$cfg.Index]) { return 'SKIP : aucune carte IP active' }
            $before = (Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "Index=$($cfg.Index)").IPAddress -join ','
            $script:OTH.DryRun = $true; $script:OTH.Persist = $false
            $files0 = @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count
            $r = @(Invoke-OTHNetTool -Key 'ipset' -Params @{ Iface = $names[[int]$cfg.Index]; Ip = '192.0.2.77'; Prefix = '24' } -Apply)
            $f = @(Invoke-OTHNetTool -Key 'dnsflush' -Params @{} -Apply)
            $script:OTH.DryRun = $false
            $after = (Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "Index=$($cfg.Index)").IPAddress -join ','
            ($r[0].Status -eq 'WouldApply') -and ($f[0].Status -eq 'WouldApply') -and ($before -eq $after) -and -not $script:OTH.Persist -and (@(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue).Count -eq $files0)
        }
        # ---------------- Protocoles industriels / IT ----------------
        Run-Test 'Protocoles : trames émises = lecture seule (aucun code fonction d''écriture)' {
            $m = New-OTHModbusRequest; $s7 = New-OTHS7Request; $en = New-OTHEnipRequest; $iec = New-OTHIec104Test; $hel = New-OTHOpcUaHello 'opc.tcp://10.0.0.8:4840'
            ($m.Length -eq 11) -and ($m[7] -eq 0x2B) -and ($m[8] -eq 0x0E) -and
            ($s7.Length -eq 22) -and ($s7[3] -eq 0x16) -and ($s7[5] -eq 0xE0) -and
            ($en.Length -eq 24) -and ($en[0] -eq 0x63) -and
            ($iec.Length -eq 6) -and ($iec[2] -eq 0x43) -and
            ((Get-OTHAscii $hel 0 4) -eq 'HELF') -and ([BitConverter]::ToUInt32($hel, 4) -eq $hel.Length) -and ((Get-OTHAscii $hel 32 23) -eq 'opc.tcp://10.0.0.8:4840')
        }
        Run-Test 'Protocoles : analyse Modbus (identité, exception, bruit)' {
            $ok = [byte[]](@(0, 1, 0, 0, 0, 0x13, 1, 0x2B, 0x0E, 1, 1, 0, 0, 2, 0, 4) + [System.Text.Encoding]::ASCII.GetBytes('Acme') + @(1, 3) + [System.Text.Encoding]::ASCII.GetBytes('P42'))
            $a = Read-OTHModbusReply $ok
            $b = Read-OTHModbusReply ([byte[]]@(0, 1, 0, 0, 0, 3, 1, 0xAB, 1))
            $c = Read-OTHModbusReply ([byte[]]@(0x48, 0x54, 0x54, 0x50, 0x2F, 0x31, 0x2E, 0x31, 0x20, 0x34, 0x30, 0x30))
            $d = Read-OTHModbusReply ([byte[]]@(0, 1, 0, 0, 0, 0x50, 1, 0x2B, 0))
            $a.Valid -and ($a.Objects[0] -eq 'Acme') -and ($a.Objects[1] -eq 'P42') -and $b.Valid -and ($b.Exception -eq 1) -and -not $c.Valid -and -not $d.Valid
        }
        Run-Test 'Protocoles : analyse EtherNet/IP List Identity' {
            $p = New-Object System.Collections.ArrayList
            [void]$p.AddRange([byte[]](@(0x63, 0) + (, 0 * 22)))
            [void]$p.AddRange([byte[]]@(1, 0, 0x0C, 0, 40, 0, 1, 0)); [void]$p.AddRange([byte[]](, 0 * 16))
            [void]$p.AddRange([byte[]]@(1, 0, 12, 0, 34, 0, 3, 4, 0, 0, 0xEF, 0xBE, 0xAD, 0xDE, 6)); [void]$p.AddRange([System.Text.Encoding]::ASCII.GetBytes('Mock-1'))
            $i = Read-OTHEnipIdentity ([byte[]]$p.ToArray())
            ($i.Name -eq 'Mock-1') -and ($i.Vendor -eq 1) -and ($i.DeviceType -eq 12) -and ($i.ProductCode -eq 34) -and ($i.Revision -eq '3.4') -and ($i.Serial -eq 'DEADBEEF') -and -not (Read-OTHEnipIdentity ([byte[]](, 1 * 70)))
        }
        Run-Test 'Protocoles : NTP (horodatage aller-retour, décalage, strate, bruit)' {
            $t1 = [datetime]::UtcNow
            $rt = ConvertFrom-OTHNtpStamp (ConvertTo-OTHNtpBytes $t1) 0
            $pkt = New-Object byte[] 48; $pkt[0] = 0x24; $pkt[1] = 2; $pkt[12] = 10; $pkt[15] = 1
            [Array]::Copy((ConvertTo-OTHNtpBytes $t1.AddSeconds(5)), 0, $pkt, 32, 8); [Array]::Copy((ConvertTo-OTHNtpBytes $t1.AddSeconds(5)), 0, $pkt, 40, 8)
            $n = Read-OTHNtpReply $pkt $t1 $t1.AddMilliseconds(20)
            $bad = New-Object byte[] 48; $bad[0] = 0x1B
            ([math]::Abs(($rt - $t1).TotalMilliseconds) -lt 1) -and ($n.Stratum -eq 2) -and ($n.Ref -eq '10.0.0.1') -and ($n.Version -eq 4) -and ($n.OffsetMs -gt 4985) -and ($n.OffsetMs -lt 4995) -and -not (Read-OTHNtpReply $bad $t1 $t1)
        }
        Run-Test 'Protocoles : texte réseau assaini (pas de caractère de contrôle)' {
            $t = Format-OTHSafeText ("SSH-2.0`e[31m-x`r`n" + [char]7)
            ($t -notmatch '[\x00-\x1F\x7F]') -and ((Format-OTHSafeText ('a' * 500) 50).Length -eq 53)
        }
        Run-Test 'Protocoles : port par défaut appliqué, port explicite respecté' {
            $a = Test-OTHNetParams 'modbus' @{ Target = '10.0.0.5' }; $b = Test-OTHNetParams 'http' @{ Target = 'wsus'; Port = '8530' }; $c = Test-OTHNetParams 'ntp' @{ Target = '10.0.0.1' }
            ($a.Port -eq 502) -and ($b.Port -eq 8530) -and ($c.Port -eq 123)
        }
        Run-Test 'Protocoles : dialogues réels en boucle locale (Modbus, S7, EtherNet/IP, OPC UA, IEC 104, HTTP, bannière)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $enip = New-Object System.Collections.ArrayList
            [void]$enip.AddRange([byte[]](@(0x63, 0) + (, 0 * 22))); [void]$enip.AddRange([byte[]]@(1, 0, 0x0C, 0, 40, 0, 1, 0)); [void]$enip.AddRange([byte[]](, 0 * 16))
            [void]$enip.AddRange([byte[]]@(1, 0, 12, 0, 34, 0, 3, 4, 0, 0, 1, 2, 3, 4, 4)); [void]$enip.AddRange([System.Text.Encoding]::ASCII.GetBytes('Mock'))
            $cases = @(
                @{ Key = 'modbus'; Reply = [byte[]]@(0, 1, 0, 0, 0, 3, 1, 0xAB, 1); Expect = 'MODBUS DÉTECTÉ*' },
                @{ Key = 's7';     Reply = [byte[]]@(3, 0, 0, 0x0B, 6, 0xD0, 0, 1, 0, 0, 0); Expect = '*ACTIF*' },
                @{ Key = 'enip';   Reply = [byte[]]$enip.ToArray(); Expect = 'ETHERNET/IP DÉTECTÉ ; Mock*' },
                @{ Key = 'opcua';  Reply = [byte[]]([System.Text.Encoding]::ASCII.GetBytes('ACKF') + [BitConverter]::GetBytes([uint32]28) + (, 0 * 20)); Expect = 'OPC UA DÉTECTÉ*' },
                @{ Key = 'iec104'; Reply = [byte[]]@(0x68, 4, 0x83, 0, 0, 0); Expect = '*IEC 104 ACTIF*' },
                @{ Key = 'http';   Reply = [System.Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nServer: MockSrv`r`nContent-Length: 0`r`n`r`n"); Expect = 'HTTP 200*MockSrv*' },
                @{ Key = 'banner'; Reply = [System.Text.Encoding]::ASCII.GetBytes("SSH-2.0-Mock`r`n"); Expect = 'SSH-2.0-Mock*'; ReadFirst = $false }
            )
            $bad = @()
            foreach ($c in $cases) {
                $rf = $true; if ($c.ContainsKey('ReadFirst')) { $rf = [bool]$c.ReadFirst }
                $m = Start-MockTcp $c.Reply $rf
                try {
                    $r = @(Invoke-OTHNetTool -Key $c.Key -Params @{ Target = '127.0.0.1'; Port = [string]$m.Port })
                    if (-not ($r[0].Status -eq 'Info' -and $r[0].Current -like $c.Expect)) { $bad += "$($c.Key) -> $($r[0].Status) '$($r[0].Current)' $($r[0].Detail)" }
                } finally { Stop-MockTcp $m }
            }
            if ($bad.Count) { return "Échec : $($bad -join ' | ')" }
            $true
        }
        Run-Test 'Protocoles : service absent = Erreur claire, réponse étrangère = non reconnue' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0); $l.Start(); $closed = [int]([System.Net.IPEndPoint]$l.LocalEndpoint).Port; $l.Stop()
            $e1 = @(Invoke-OTHNetTool -Key 'modbus' -Params @{ Target = '127.0.0.1'; Port = "$closed" })
            $e2 = @(Invoke-OTHNetTool -Key 'tls' -Params @{ Target = '127.0.0.1'; Port = "$closed" })
            $m = Start-MockTcp ([System.Text.Encoding]::ASCII.GetBytes("HTTP/1.1 400 Bad Request`r`n`r`n"))
            try { $f = @(Invoke-OTHNetTool -Key 's7' -Params @{ Target = '127.0.0.1'; Port = [string]$m.Port }) } finally { Stop-MockTcp $m }
            ($e1[0].Status -eq 'Error') -and ($e1[0].Detail -like '*refusée*') -and ($e2[0].Status -eq 'Error') -and ($f[0].Status -eq 'Info') -and ($f[0].Current -like '*NON reconnue*')
        }
        # ---------------- Test de liaison ----------------
        Run-Test 'Liaison : profils fournis valides, liste des profils' {
            $d = Get-OTHLinkDir
            if (-not $d) { return 'SKIP : dossier policies\links introuvable' }
            $names = @(Get-OTHLinkProfiles | ForEach-Object { $_.Name })
            $bad = @($names | Where-Object { try { [void](Get-OTHLinkSet $_); $false } catch { $true } })
            ($names -contains 'dockprotosim') -and ($names -contains 'segmentation-ot') -and -not $bad.Count
        }
        Run-Test 'Liaison : schéma strict (champ inconnu, doublon, port, check, expect, titre, taille)' {
            function Mk($links, $extra = @{}) { $o = [pscustomobject]@{ schema_version = 1; name = 'x'; links = $links }; foreach ($k in $extra.Keys) { $o | Add-Member -NotePropertyName $k -NotePropertyValue $extra[$k] }; $o }
            function L($id, $check, $port, $expect, $title = 't') { $o = [pscustomobject]@{ id = $id; title = $title; check = $check; expect = $expect }; if ($null -ne $port) { $o | Add-Member -NotePropertyName port -NotePropertyValue $port }; $o }
            $good = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' 80 'open'), (L 'B' 'ping' $null 'unreachable'), (L 'C' 'modbus' $null 'open')))).Count -eq 0
            $e1 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' 80 'open')) @{ evil = 1 })).Count -gt 0
            $e2 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' 80 'open'), (L 'A' 'tcp' 81 'open')))).Count -gt 0
            $e3 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' 70000 'open')))).Count -gt 0
            $e4 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' $null 'open')))).Count -gt 0
            $e5 = @(Test-OTHLinkSet (Mk @((L 'A' 'powershell' 80 'open')))).Count -gt 0
            $e6 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' 80 'peut-etre')))).Count -gt 0
            $e7 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' 80 'open' "x`$(calc)<b>")))).Count -gt 0
            $e8 = @(Test-OTHLinkSet (Mk @((L 'A;calc' 'tcp' 80 'open')))).Count -gt 0
            $e9 = @(Test-OTHLinkSet (Mk @((L 'A' 'ping' 80 'open')))).Count -gt 0
            $e10 = @(Test-OTHLinkSet (Mk @(1..65 | ForEach-Object { L "L$_" 'tcp' 80 'open' }))).Count -gt 0
            $e11 = @(Test-OTHLinkSet (Mk @((L 'A' 'tcp' '80' 'open')))).Count -gt 0
            $good -and $e1 -and $e2 -and $e3 -and $e4 -and $e5 -and $e6 -and $e7 -and $e8 -and $e9 -and $e10 -and $e11
        }
        Run-Test 'Liaison : fichier refusé si trop gros, illisible ou introuvable ; paramètre validé' {
            $f1 = Join-Path $tmp 'gros.json'; Set-Content -LiteralPath $f1 -Value ('{"x":"' + ('a' * 300000) + '"}')
            $f2 = Join-Path $tmp 'casse.json'; Set-Content -LiteralPath $f2 -Value '{ pas du json'
            function Thr($s) { try { [void](Get-OTHLinkSet $s); $false } catch { $true } }
            $p1 = try { [void](Test-OTHNetParams 'link' @{ Target = '127.0.0.1'; Links = 'a;b' }); $false } catch { $true }
            $p2 = (Test-OTHNetParams 'link' @{ Links = 'list' }).Links -eq 'list'
            (Thr $f1) -and (Thr $f2) -and (Thr (Join-Path $tmp 'absent.json')) -and (Thr 'profil-inexistant') -and $p1 -and $p2
        }
        Run-Test 'Liaison : attendu vs constaté en boucle locale (open, closed, unreachable, mauvais protocole)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0); $l.Start(); $closed = [int]([System.Net.IPEndPoint]$l.LocalEndpoint).Port; $l.Stop()
            $mb = Start-MockTcp ([byte[]]@(0, 1, 0, 0, 0, 3, 1, 0xAB, 1))
            $s7bad = Start-MockTcp ([System.Text.Encoding]::ASCII.GetBytes("HTTP/1.1 400 Bad Request`r`n`r`n"))
            try {
                $set = [ordered]@{ schema_version = 1; name = 'test-local'; description = 'boucle locale'; links = @(
                    [ordered]@{ id = 'T-OPEN';   title = 'Modbus attendu ouvert';      check = 'modbus'; port = $mb.Port;    expect = 'open' },
                    [ordered]@{ id = 'T-CLOSED'; title = 'Port fermé attendu fermé';   check = 'tcp';    port = $closed;     expect = 'closed' },
                    [ordered]@{ id = 'T-UNREACH';title = 'Port fermé attendu inaccessible'; check = 'tcp'; port = $closed;    expect = 'unreachable' },
                    [ordered]@{ id = 'T-WRONG';  title = 'Port fermé alors que open attendu'; check = 'tcp'; port = $closed;  expect = 'open' },
                    [ordered]@{ id = 'T-PROTO';  title = 'Mauvais protocole';          check = 's7';     port = $s7bad.Port; expect = 'open' }
                ) }
                $file = Join-Path $tmp 'liaisons.json'
                ($set | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath $file -Encoding UTF8
                $r = @(Invoke-OTHNetTool -Key 'link' -Params @{ Target = '127.0.0.1'; Links = $file })
                $by = @{}; foreach ($x in $r) { $by[$x.Id] = $x }
                ($by['T-OPEN'].Status -eq 'Compliant') -and ($by['T-CLOSED'].Status -eq 'Compliant') -and ($by['T-UNREACH'].Status -eq 'Compliant') -and
                ($by['T-WRONG'].Status -eq 'NonCompliant') -and ($by['T-PROTO'].Status -eq 'NonCompliant') -and ($by['T-PROTO'].Current -like '*pas ce protocole*') -and
                ($by['LINK-SUM'].Current -like '3/5*') -and ($r[0].Domain -like 'Liaison : test-local')
            } finally { Stop-MockTcp $mb; Stop-MockTcp $s7bad }
        }
        Run-Test 'Protocoles : repli Modbus en lecture (0x03) quand 0x2B est ignoré' {
            $rq = New-OTHModbusReadRequest
            $ok = Read-OTHModbusReply ([byte[]]@(0, 2, 0, 0, 0, 5, 1, 3, 2, 0, 100))
            $ex = Read-OTHModbusReply ([byte[]]@(0, 2, 0, 0, 0, 3, 1, 0x83, 2))
            ($rq[7] -eq 0x03) -and ($rq.Length -eq 12) -and $ok.Valid -and ($ex.Valid -and $ex.Exception -eq 2)
        }
        # ---------------- Signature et confiance ----------------
        $canSign = [bool]('System.Security.Cryptography.X509Certificates.CertificateRequest' -as [type])
        $sg = @{}
        $storeBefore = @(Get-ChildItem Cert:\CurrentUser\My -ErrorAction SilentlyContinue | Where-Object Subject -like 'CN=WerbOTHarden*').Count
        $pwOk = ConvertTo-SecureString 'Mot-de-passe-test-12' -AsPlainText -Force
        Run-Test 'Signature : certificat auto-signé (RSA 3072, signature de code, non CA), export PFX/CER protégé' {
            if (-not $canSign) { return 'SKIP : .NET Framework 4.7.2 requis' }
            $c = New-OTHSigningCertificate -Name 'Test Site'
            $pfx = Join-Path $tmp 'cle.pfx'
            $f = Export-OTHSigningCertificate -Cert $c -PfxPath $pfx -Password $pwOk
            $reload = Import-OTHPfx $pfx $pwOk
            $sg.Cert = $c; $sg.Signer = $reload; $sg.Pfx = $pfx; $sg.Cer = $f.Cer
            $eku = @($c.Extensions | Where-Object { $_ -is [System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension] } | ForEach-Object { $_.EnhancedKeyUsages.Value })
            $bc = $c.Extensions | Where-Object { $_ -is [System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension] }
            $pub = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $f.Cer
            $bad = @{ short = $false; over = $false; wrong = $false; ext = $false }
            try { [void](Export-OTHSigningCertificate -Cert $c -PfxPath (Join-Path $tmp 'b.pfx') -Password (ConvertTo-SecureString 'court' -AsPlainText -Force)) } catch { $bad.short = $true }
            try { [void](Export-OTHSigningCertificate -Cert $c -PfxPath $pfx -Password $pwOk) } catch { $bad.over = $true }
            try { [void](Import-OTHPfx $pfx (ConvertTo-SecureString 'mauvais-mot-de-passe' -AsPlainText -Force)) } catch { $bad.wrong = $true }
            try { [void](New-OTHSigningCertificate -Name 'x;calc') } catch { $bad.ext = $true }
            $days = ($c.NotAfter - (Get-Date)).TotalDays
            ($c.Subject -eq 'CN=WerbOTHarden - Test Site') -and ($c.Subject -eq $c.Issuer) -and ($c.PublicKey.Key.KeySize -eq 3072) -and ($eku -contains '1.3.6.1.5.5.7.3.3') -and -not $bc.CertificateAuthority -and
            $reload.HasPrivateKey -and -not $pub.HasPrivateKey -and ($days -gt 725) -and ($days -lt 735) -and $bad.short -and $bad.over -and $bad.wrong -and $bad.ext
        }
        Run-Test 'Certificats auto-signés : usages, algorithmes (RSA, ECDSA), hachage, PSS, noms DNS/IP, export PFX/CER/PEM, refus' {
            if (-not $canSign) { return 'SKIP : .NET Framework 4.7.2 requis' }
            $x = 'System.Security.Cryptography.X509Certificates'
            function EkuOf($c) { @($c.Extensions | Where-Object { $_ -is [System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension] } | ForEach-Object { $_.EnhancedKeyUsages.Value }) }
            function SanOf($c) { $e = $c.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.17' }; if ($e) { $e.Format($false) } else { '' } }
            $a = New-OTHCertificate @{ Name = 'srv.local'; Purpose = 'tlsserver'; Algo = 'rsa2048'; Hash = 'sha256'; San = 'srv.local, 10.0.0.5' }
            $b = New-OTHCertificate @{ Name = 'ec384'; Purpose = 'tlsclient'; Algo = 'p384'; Hash = 'sha384'; Days = 30 }
            $d = New-OTHCertificate @{ Name = 'Mon AC'; Purpose = 'ca'; Algo = 'p521'; Hash = 'sha512'; Org = 'Site Test'; Country = 'fr' }
            $e = New-OTHCertificate @{ Name = 'pss'; Purpose = 'email'; Algo = 'rsa2048'; Hash = 'sha256'; Padding = 'pss' }
            $f = New-OTHCertificate @{ Name = 'code'; Algo = 'rsa3072' }
            $cs = $d.Extensions | Where-Object { $_ -is [System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension] }
            $dns = Test-OTHCertSpec @{ Name = 'serveur-1'; Purpose = 'tlsserver' }
            function Bad($h) { try { [void](New-OTHCertificate $h); $false } catch { $true } }
            $g90 = New-OTHSigningCertificate -Name 'duree' -Days 90
            $d90 = ($g90.NotAfter - (Get-Date)).TotalDays
            $d4k = try { [void](New-OTHSigningCertificate -Name 'x' -Days 4000); $false } catch { $true }
            $gOk = ($d90 -gt 88) -and ($d90 -lt 91) -and $d4k -and ((Test-OTHSignParams 'newcert' @{ Pfx = (Join-Path $tmp 'd.pfx'); Name = 'D'; Days = '365' }).Days -eq '365')
            $bad = (Bad @{ Name = 'x'; Hash = 'sha1' }) -and (Bad @{ Name = 'x'; Algo = 'rsa512' }) -and (Bad @{ Name = 'x;calc' }) -and (Bad @{ Name = 'x'; Days = 4000 }) -and
                   (Bad @{ Name = 'x'; Algo = 'p256'; Padding = 'pss' }) -and (Bad @{ Name = 'x'; Purpose = 'codesign'; Padding = 'pss' }) -and (Bad @{ Name = 'x y'; Purpose = 'tlsserver' }) -and
                   (Bad @{ Name = 'x'; Purpose = 'tlsserver'; San = 'a b_c' }) -and (Bad @{ Name = 'x'; Purpose = 'codesign'; San = 'srv.local' }) -and (Bad @{ Name = 'x'; Country = 'FRA' })
            $out = Join-Path $tmp 'gen.pfx'
            $files = Export-OTHCertificateFiles -Cert $a -PfxPath $out -Password $pwOk
            $re = Import-OTHPfx $out $pwOk
            $pemTxt = [IO.File]::ReadAllText($files.Pem)
            $pemRound = New-Object "$x.X509Certificate2" (,[Convert]::FromBase64String(($pemTxt -replace '-----[A-Z ]+-----', '' -replace '\s', '')))
            $over = try { [void](Export-OTHCertificateFiles -Cert $a -PfxPath $out -Password $pwOk); $false } catch { $true }
            $ecRe = (New-Object "$x.X509Certificate2" ($b.Export('Pfx', $pwOk)), $pwOk)
            ((EkuOf $a) -contains '1.3.6.1.5.5.7.3.1') -and ($a.PublicKey.Key.KeySize -eq 2048) -and ((SanOf $a) -match 'srv\.local') -and ((SanOf $a) -match '10\.0\.0\.5') -and
            ((EkuOf $b) -contains '1.3.6.1.5.5.7.3.2') -and ($b.SignatureAlgorithm.FriendlyName -eq 'sha384ECDSA') -and ($b.PublicKey.Oid.FriendlyName -eq 'ECC') -and $ecRe.HasPrivateKey -and (([int]($b.NotAfter - $b.NotBefore).TotalDays) -in 30, 31) -and
            $cs.CertificateAuthority -and ($d.Subject -eq 'CN=Mon AC, O=Site Test, C=FR') -and ($d.SignatureAlgorithm.FriendlyName -eq 'sha512ECDSA') -and
            ($e.SignatureAlgorithm.Value -eq '1.2.840.113549.1.1.10') -and ((EkuOf $f) -contains '1.3.6.1.5.5.7.3.3') -and ($f.PublicKey.Key.KeySize -eq 3072) -and
            ($dns.Dns -contains 'serveur-1') -and $bad -and $gOk -and $re.HasPrivateKey -and ($files.Cer -like '*.cer') -and (Test-Path $files.Cer) -and ($pemTxt -match 'BEGIN CERTIFICATE') -and ($pemRound.Thumbprint -eq $a.Thumbprint) -and $over
        }
        Run-Test 'Signature : bibliothèque signée, de confiance, altérations détectées (manifeste, politique, ajout, retrait)' {
            if (-not $sg.Signer) { return 'SKIP : certificat de test indisponible' }
            $lib = Join-Path $tmp 'siglib'; New-Item -ItemType Directory -Path (Join-Path $lib 'windows') -Force | Out-Null
            $trust = Join-Path $tmp 'trust'; New-Item -ItemType Directory -Path $trust -Force | Out-Null
            $a = Join-Path $lib 'windows\a.json'; Set-Content -LiteralPath $a -Value '{"schema_version":1,"policies":[]}' -Encoding UTF8
            [void](New-OTHManifestFile -Dir $lib -Version '9.9')
            $s0 = (Get-OTHLibrarySignature $lib $trust).State
            Set-OTHManifestSignature -Dir $lib -Cert $sg.Signer
            $s1 = (Get-OTHLibrarySignature $lib $trust).State
            [IO.File]::WriteAllBytes((Join-Path $trust 'site.cer'), $sg.Cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert))
            $s2 = (Get-OTHLibrarySignature $lib $trust).State
            $mf = Join-Path $lib 'manifest.json'; $mb = [IO.File]::ReadAllBytes($mf)
            Add-Content -LiteralPath $mf -Value ' '; $t1 = (Get-OTHLibrarySignature $lib $trust).State; [IO.File]::WriteAllBytes($mf, $mb)
            $ab = [IO.File]::ReadAllBytes($a)
            Add-Content -LiteralPath $a -Value ' '; $t2 = (Get-OTHLibrarySignature $lib $trust).State; [IO.File]::WriteAllBytes($a, $ab)
            $x = Join-Path $lib 'windows\extra.json'; Set-Content -LiteralPath $x -Value '{}'; $t3 = (Get-OTHLibrarySignature $lib $trust).State; Remove-Item -LiteralPath $x
            $again = (Get-OTHLibrarySignature $lib $trust).State
            Remove-Item -LiteralPath ($mf + '.p7s'); $u = (Get-OTHLibrarySignature $lib $trust).State
            $sg.Lib = $lib
            ($s0 -eq 'Unsigned') -and ($s1 -eq 'Untrusted') -and ($s2 -eq 'Trusted') -and ($t1 -eq 'Tampered') -and ($t2 -eq 'Tampered') -and ($t3 -eq 'Tampered') -and ($again -eq 'Trusted') -and ($u -eq 'Unsigned')
        }
        Run-Test 'Signature : script Authenticode signé, de confiance, modification détectée, BOM exigé' {
            if (-not $sg.Signer) { return 'SKIP : certificat de test indisponible' }
            $trust0 = Join-Path $tmp 'trust-vide'; New-Item -ItemType Directory -Path $trust0 -Force | Out-Null
            $ps = Join-Path $tmp 'sc.ps1'; [IO.File]::WriteAllText($ps, "Write-Host 'été'`r`n", (New-Object System.Text.UTF8Encoding($true)))
            $s0 = (Get-OTHScriptSignature $ps $trust0).State
            [void](Set-OTHScriptSignature -Path $ps -Cert $sg.Signer)
            $s1 = (Get-OTHScriptSignature $ps $trust0).State
            $s2 = (Get-OTHScriptSignature $ps (Join-Path $tmp 'trust')).State
            Add-Content -LiteralPath $ps -Value '# modif'
            $s3 = (Get-OTHScriptSignature $ps (Join-Path $tmp 'trust')).State
            $nb = Join-Path $tmp 'nobom.ps1'; [IO.File]::WriteAllText($nb, "Write-Host 'été'", (New-Object System.Text.UTF8Encoding($false)))
            $refused = try { [void](Set-OTHScriptSignature -Path $nb -Cert $sg.Signer); $false } catch { $_.Exception.Message -like '*BOM*' }
            $badExt = try { [void](Set-OTHScriptSignature -Path (Join-Path $tmp 'siglib\manifest.json') -Cert $sg.Signer); $false } catch { $true }
            ($s0 -eq 'Unsigned') -and ($s1 -eq 'Untrusted') -and ($s2 -eq 'Trusted') -and ($s3 -eq 'Tampered') -and $refused -and $badExt
        }
        Run-Test 'Signature : certificat expiré ou sans clé privée refusé pour signer' {
            if (-not $canSign) { return 'SKIP : .NET Framework 4.7.2 requis' }
            $old = New-OTHSigningCertificate -Name 'Vieux' -ValidFrom (Get-Date).AddDays(-10) -ValidTo (Get-Date).AddDays(-1)
            $e1 = try { Test-OTHCertUsable $old; $false } catch { $_.Exception.Message -like '*expiré*' }
            $pubOnly = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $sg.Cer
            $e2 = try { Test-OTHCertUsable $pubOnly; $false } catch { $_.Exception.Message -like '*clé privée*' }
            $rep = @(Get-OTHCertReport $old)
            $e1 -and $e2 -and (@($rep | Where-Object { $_.Title -eq 'Validité' -and $_.Status -eq 'NonCompliant' }).Count -eq 1)
        }
        Run-Test 'Signature : décisions soft / strict (altéré toujours refusé, lecture seule sans restriction)' {
            $d = { param($s, $m, $l) Get-OTHTrustDecision $s $m $l }
            $a = & $d 'Trusted' 'strict' $true; $b = & $d 'Unsigned' 'strict' $true; $c = & $d 'Unsigned' 'soft' $true; $e = & $d 'Untrusted' 'soft' $false; $f = & $d 'Tampered' 'soft' $true; $g = & $d 'Expired' 'strict' $true
            $a.Allowed -and -not $a.Confirm -and -not $b.Allowed -and $c.Allowed -and $c.Confirm -and $e.Allowed -and -not $e.Confirm -and -not $f.Allowed -and -not $g.Allowed
        }
        Run-Test 'Signature : paramètres validés, simulation sans écriture' {
            function Bad($k, $h) { try { [void](Test-OTHSignParams $k $h); $false } catch { $true } }
            $ok = Test-OTHSignParams 'newcert' @{ Pfx = (Join-Path $tmp 'nouveau.pfx'); Name = 'Site 1' }
            $dry = $script:OTH.DryRun
            $script:OTH.DryRun = $true
            $before = (Get-FileHash -LiteralPath (Join-Path $tmp 'sc.ps1')).Hash
            $r1 = @(Invoke-OTHSignTool -Key 'sign' -Params @{ Path = (Join-Path $tmp 'sc.ps1'); Pfx = $sg.Pfx } -Apply)
            $r2 = @(Invoke-OTHSignTool -Key 'newcert' -Params @{ Pfx = (Join-Path $tmp 'nouveau.pfx'); Name = 'Site 1' } -Apply)
            $script:OTH.DryRun = $dry
            $r3 = @(Invoke-OTHSignTool -Key 'sign' -Params @{ Path = (Join-Path $tmp 'sc.ps1'); Pfx = $sg.Pfx })
            (Bad 'verify' @{}) -and (Bad 'verify' @{ Path = 'C:\x*' }) -and (Bad 'certinfo' @{}) -and (Bad 'certinfo' @{ Pfx = 'a.pfx'; Thumbprint = ('A' * 40) }) -and
            (Bad 'certinfo' @{ Thumbprint = 'XYZ' }) -and (Bad 'newcert' @{ Pfx = 'a.txt'; Name = 'x' }) -and (Bad 'newcert' @{ Pfx = 'a.pfx'; Name = 'x;calc' }) -and (Bad 'inconnu' @{}) -and
            ($ok.Name -eq 'Site 1') -and ($r1[0].Status -eq 'WouldApply') -and ($r2[0].Status -eq 'WouldApply') -and ($r3[0].Status -eq 'Info') -and
            ((Get-FileHash -LiteralPath (Join-Path $tmp 'sc.ps1')).Hash -eq $before) -and -not (Test-Path -LiteralPath (Join-Path $tmp 'nouveau.pfx')) -and -not (Test-Path -LiteralPath (Join-Path $tmp 'nouveau.cer'))
        }
        Run-Test 'Signature : confiance de session (.cer seulement) et signature intégrée au run de politiques' {
            if (-not $sg.Lib) { return 'SKIP : bibliothèque signée indisponible' }
            $lib = $sg.Lib
            Set-OTHManifestSignature -Dir $lib -Cert $sg.Signer
            $badExt = try { [void](Add-OTHSessionTrust (Join-Path $tmp 'sc.ps1')); $false } catch { $true }
            $script:SigSessionTrust = @{}
            $r1 = @(Invoke-OTHRun -Cfg @{ PolicyProfile = 'standard'; PolicyPath = $lib }) | Where-Object Id -eq 'LIB-SIGNATURE'
            [void](Add-OTHSessionTrust $sg.Cer)
            $r2 = @(Invoke-OTHRun -Cfg @{ PolicyProfile = 'standard'; PolicyPath = $lib }) | Where-Object Id -eq 'LIB-SIGNATURE'
            $script:SigSessionTrust = @{}
            $r3 = @(Invoke-OTHSignTool -Key 'trustlist' -Params @{})
            $badExt -and ($r1.Current -like 'signée, émetteur inconnu*') -and ($r1.Status -eq 'Info') -and ($r2.Current -like 'signée et de confiance*') -and ($r2.Status -eq 'Compliant') -and ($r3.Count -ge 1)
        }
        Run-Test 'Signature : certificats épinglés par le build (un .cer ajouté ensuite dans trust/ est ignoré)' {
            if (-not $sg.Lib) { return 'SKIP : bibliothèque signée indisponible' }
            $trust = Join-Path $tmp 'trust'; $fp = Get-OTHCertFingerprint $sg.Cert
            $saved = $script:OTHPinnedTrust
            try {
                $script:OTHPinnedTrust = @('AB' * 32)
                $t1 = (Get-OTHTrustedCerts $trust).ContainsKey($fp)
                $st = (Get-OTHLibrarySignature $sg.Lib $trust).State
                $script:OTHPinnedTrust = @($fp)
                $t2 = (Get-OTHTrustedCerts $trust).ContainsKey($fp)
                $t3 = (Get-OTHTrustedCerts (Join-Path $tmp 'trust-vide')).ContainsKey($fp)
                $st2 = (Get-OTHLibrarySignature $sg.Lib (Join-Path $tmp 'trust-vide')).State
            } finally { $script:OTHPinnedTrust = $saved }
            -not $t1 -and ($st -eq 'Untrusted') -and $t2 -and $t3 -and ($st2 -eq 'Trusted')
        }
        Run-Test 'Signature : zéro trace (aucun certificat ajouté au magasin, secret absent du journal)' {
            $after = @(Get-ChildItem Cert:\CurrentUser\My -ErrorAction SilentlyContinue | Where-Object Subject -like 'CN=WerbOTHarden*').Count
            $logs = Join-Path $tmp 'logs'
            $leak = (Test-Path -LiteralPath $logs) -and ((Get-ChildItem -LiteralPath $logs -File | Get-Content -Raw -ErrorAction SilentlyContinue) -match 'Mot-de-passe-test')
            ($after -eq $storeBefore) -and -not $leak
        }
        Run-Test 'Politiques : périmètre applies_to validé et appliqué selon le build et le type de système' {
            $base = [pscustomobject]@{ id = 'WIN-TST-001'; title = 't'; os = 'windows'; severity = 'low'; ot_impact = 'none'; profiles = @('safe'); type = 'registry'
                target = [pscustomobject]@{ hive = 'HKLM'; path = 'SOFTWARE\Vendor'; name = 'n'; kind = 'DWord'; value = 1 } }
            function WithAp($ap) { $c = $base.PSObject.Copy(); $c | Add-Member -NotePropertyName applies_to -NotePropertyValue $ap -Force; $c }
            $okDef = @(Test-OTHPolicyDef (WithAp ([pscustomobject]@{ min_build = 10240; product_types = @('workstation') }))).Count -eq 0
            $badDefs = @(
                (WithAp ([pscustomobject]@{ min_build = 'abc' })), (WithAp ([pscustomobject]@{ min_build = 20000; max_build = 10000 })),
                (WithAp ([pscustomobject]@{ inconnu = 1 })), (WithAp ([pscustomobject]@{ product_types = @('mainframe') })), (WithAp ([pscustomobject]@{ max_build = -5 }))
            ) | Where-Object { @(Test-OTHPolicyDef $_).Count -eq 0 }
            $win10 = @{ Build = 19045; ProductType = 1 }; $win7 = @{ Build = 7601; ProductType = 1 }; $srv = @{ Build = 20348; ProductType = 3 }
            $p10 = WithAp ([pscustomobject]@{ min_build = 10240 }); $pws = WithAp ([pscustomobject]@{ product_types = @('workstation') }); $old = WithAp ([pscustomobject]@{ max_build = 9600 })
            $a = (Test-OTHPolicyApplies $base $win7).Applies -and (Test-OTHPolicyApplies $p10 $win10).Applies -and -not (Test-OTHPolicyApplies $p10 $win7).Applies -and
                (Test-OTHPolicyApplies $pws $win10).Applies -and -not (Test-OTHPolicyApplies $pws $srv).Applies -and (Test-OTHPolicyApplies $old $win7).Applies -and -not (Test-OTHPolicyApplies $old $win10).Applies
            $reason = (Test-OTHPolicyApplies $p10 $win7).Reason
            # chargement d'une bibliothèque : hors périmètre -> élément « unsupported » (rapporté Ignoré), dans le périmètre -> registre
            $d = Join-Path $tmp 'ap-lib'; New-Item -ItemType Directory -Path $d -Force | Out-Null
            $j = '{"schema_version":1,"library":"ap","version":"1","policies":[{"id":"WIN-TST-001","title":"t","os":"windows","severity":"low","ot_impact":"none","profiles":["safe"],"applies_to":{"min_build":22000},"type":"registry","target":{"hive":"HKLM","path":"SOFTWARE\\Vendor","name":"n","kind":"DWord","value":1}}]}'
            Set-Content -LiteralPath (Join-Path $d 'a.json') -Value $j -Encoding UTF8
            $lo = Import-OTHPolicies -Dir $d -PolicyProfile 'safe' -Os @{ Build = 19045; ProductType = 1 }
            $hi = Import-OTHPolicies -Dir $d -PolicyProfile 'safe' -Os @{ Build = 22621; ProductType = 1 }
            $rep = @(Invoke-OTHPlan -Items $lo.Items)
            $okDef -and -not @($badDefs).Count -and $a -and ($reason -like 'Non applicable*build 7601 < 10240*') -and ($lo.Items[0].Type -eq 'unsupported') -and ($hi.Items[0].Type -eq 'registry') -and ($rep[0].Status -eq 'Skipped') -and ($rep[0].Detail -like 'Non applicable*')
        }
        Run-Test 'Moteur : service absent = Ignoré (non applicable), jamais une erreur' {
            $it = New-OTHItem -Domain 'T' -Id 'T-SVC' -Title 't' -Type 'service' -Target @{ Name = 'WerbOTHServiceInexistant'; Startup = 'Disabled'; State = 'Stopped' }
            $saved = $script:OTH.DryRun; $script:OTH.DryRun = $true
            $a = @(Invoke-OTHPlan -Items @($it)); $b = @(Invoke-OTHPlan -Items @($it) -Apply)
            $script:OTH.DryRun = $saved
            ($a[0].Status -eq 'Skipped') -and ($b[0].Status -eq 'Skipped') -and ($a[0].Detail -like '*service*')
        }
        Run-Test 'Bibliothèques fournies : tous profils valides, ids uniques, références normalisées, USB cohérent' {
            $pd = Resolve-OTHPolicyDir $null
            if (-not $pd) { return 'SKIP : dossier policies introuvable' }
            $errs = @(); $ids = @()
            foreach ($pr in 'safe', 'standard', 'strict') { $l = Import-OTHPolicies -Dir $pd -PolicyProfile $pr -Os @{ Build = 19045; ProductType = 1 }; $errs += $l.Errors; if (-not $l.Items.Count) { $errs += "profil $pr vide" } }
            $refRx = '^(ANSSI-PA-108 R[0-9]+[+-]? \(C[1-4]\)|ANSSI hygiène M[0-9]{1,2}|IEC 62443-[0-9]-[0-9] SR [0-9]\.[0-9]{1,2}( RE ?[0-9])?|IEC TR 62443-2-3)$'
            $all = @()
            foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $pd 'windows') -Filter '*.json' -File)) { $all += @((Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).policies) }
            $dup = @($all | Group-Object id | Where-Object Count -gt 1)
            $noRef = @($all | Where-Object { -not @($_.references).Count })
            $badRef = @($all | ForEach-Object { $id = $_.id; @($_.references) | Where-Object { $_ -notmatch $refRx } | ForEach-Object { "$id : $_" } })
            $usb = @($all | Where-Object { $_.id -like 'WIN-USB-*' })
            $usbOk = ($usb.Count -ge 3) -and -not @($usb | Where-Object { $_.type -ne 'registry' -or $_.target.hive -ne 'HKLM' -or $_.target.path -notlike 'SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices*' }).Count -and
                (@($usb | Where-Object { $_.target.name -eq 'Deny_All' })[0].profiles -notcontains 'standard') -and (@($usb | Where-Object { $_.target.name -eq 'Deny_All' })[0].ot_impact -eq 'high')
            if ($errs.Count) { return "Échec : $($errs -join ' | ')" }
            if ($badRef.Count) { return "Échec références : $($badRef -join ' | ')" }
            ($all.Count -ge 25) -and -not $dup.Count -and -not $noRef.Count -and $usbOk
        }
        # ---------------- Mises à jour (mode Notify), diagnostics système, bouton « Comprendre » ----------------
        Run-Test 'Windows Update : mode Notify (reprise de set_manu_update.ps1) et autres modes cohérents' {
            function V($plan, $name) { ($plan | Where-Object { $_.Target.Name -eq $name } | Select-Object -First 1) }
            $n = @(Get-OTHUpdatePlan -Mode Notify); $m = @(Get-OTHUpdatePlan -Mode Manual); $u = @(Get-OTHUpdatePlan -Mode Unmanaged); $b = @(Get-OTHUpdatePlan -Mode Blocked)
            $okCfg = try { Test-OTHConfig @{ UpdateMode = 'Notify' }; $true } catch { $false }
            $badCfg = try { Test-OTHConfig @{ UpdateMode = 'Automatique' }; $false } catch { $true }
            (V $n 'NoAutoUpdate').Target.Value -eq 0 -and (V $n 'NoAutoUpdate').Target.Ensure -eq 'present' -and
            (V $n 'AUOptions').Target.Value -eq 2 -and (V $n 'AUOptions').Target.Ensure -eq 'present' -and
            (V $n 'AlwaysAutoRebootAtScheduledTime').Target.Value -eq 0 -and (V $n 'AlwaysAutoRebootAtScheduledTime').Target.Ensure -eq 'present' -and
            (V $n 'NoAutoRebootWithLoggedOnUsers').Target.Value -eq 1 -and
            (V $n 'wuauserv').Target.Startup -eq 'Manual' -and (V $n 'UsoSvc').Target.Startup -eq 'Manual' -and
            (V $m 'NoAutoUpdate').Target.Value -eq 1 -and (V $m 'AUOptions').Target.Ensure -eq 'absent' -and (V $m 'UsoSvc').Target.Startup -eq 'Manual' -and
            (V $u 'AUOptions').Target.Ensure -eq 'absent' -and -not (V $u 'UsoSvc') -and (V $b 'wuauserv').Target.Startup -eq 'Disabled' -and $okCfg -and $badCfg
        }
        Run-Test 'Diagnostic système : mises à jour et démarrage, lecture seule, sans effet de bord (service non démarré)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.DryRun = $false; $script:OTH.Persist = $false
            $snap = { @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName + '|' + $_.Length }) -join ';' }
            $f0 = & $snap
            $w0 = (Get-Service wuauserv -ErrorAction SilentlyContinue).Status
            $r1 = @(Invoke-OTHAuditTool -Key 'update'); $r2 = @(Invoke-OTHAuditTool -Key 'startup')
            $w1 = (Get-Service wuauserv -ErrorAction SilentlyContinue).Status
            $err = @(@($r1) + @($r2) | Where-Object { $_.Status -eq 'Error' })
            $unk = try { [void](Invoke-OTHAuditTool -Key 'inconnu'); $false } catch { $true }
            if ($err.Count) { return "Échec : $($err[0].Detail)" }
            ($r1.Count -ge 5) -and ($r2.Count -ge 1) -and ($w0 -eq $w1) -and ((& $snap) -eq $f0) -and -not $script:OTH.Persist -and $unk -and
            (@($r1 | Where-Object { $_.Id -eq 'AUD-UPD-MODE' }).Count -eq 1) -and (@(Get-OTHAuditTools).Count -eq @(@(Get-OTHAuditMenuItems)).Count)
        }
        Run-Test 'Diagnostic système : tâches de démarrage (Boot / Logon, désactivées exclues, hors Microsoft signalées)' {
            function Task($path, $name, $state, $kinds) {
                [pscustomobject]@{ TaskPath = $path; TaskName = $name; State = $state
                    Triggers = @($kinds | ForEach-Object { [pscustomobject]@{ CimClass = [pscustomobject]@{ CimClassName = $_ } } })
                    Actions = @([pscustomobject]@{ Execute = 'C:\Vendor\agent.exe'; Arguments = '/start' }); Principal = [pscustomobject]@{ UserId = 'SYSTEM' } }
            }
            $script:AuditDomain = 'test'
            $rows = @(ConvertTo-OTHStartupTaskRows @(
                (Task '\Vendor\' 'Agent' 'Ready' @('MSFT_TaskBootTrigger')),
                (Task '\Microsoft\Windows\X\' 'Y' 'Ready' @('MSFT_TaskLogonTrigger')),
                (Task '\Vendor\' 'Off' 'Disabled' @('MSFT_TaskBootTrigger')),
                (Task '\Vendor\' 'Planifiee' 'Ready' @('MSFT_TaskTimeTrigger')),
                (Task '\Vendor\' 'Mixte' 'Running' @('MSFT_TaskTimeTrigger', 'MSFT_TaskLogonTrigger'))))
            $v = @($rows | Where-Object { $_.Title -like '*Agent*' })[0]; $ms = @($rows | Where-Object { $_.Title -like '*\Microsoft\*' })[0]
            ($rows.Count -eq 3) -and ($v.Current -like '*déclencheur Boot*agent.exe /start*SYSTEM*') -and ($v.Detail -like '*hors \Microsoft\*') -and ($ms.Detail -eq '') -and
            -not (@($rows | Where-Object { $_.Title -like '*Off*' -or $_.Title -like '*Planifiee*' }).Count) -and (@($rows | Where-Object { $_.Title -like '*Mixte*' })[0].Current -like '*déclencheur Logon*')
        }
        Run-Test 'Comprendre : chaque action du menu est expliquée, trames issues du code réel, plan de configuration, lecture seule' {
            $script:OTH.Persist = $false
            $snap = { @(Get-ChildItem -LiteralPath $tmp -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName + '|' + $_.Length }) -join ';' }
            $f0 = & $snap
            $miss = @()
            foreach ($sec in (Get-OTHMenu)) { foreach ($i in $sec.Items) {
                $act = [pscustomobject]@{ Key = $i.Key; Name = $i.Name; Desc = $i.Desc; Apply = $i.Apply; Domains = @($i.Domains) }
                $t = Get-OTHActionExplain -Act $act -Cfg @{} -Params @{ Target = '10.0.0.5' }
                if ($t -notlike "*COMPRENDRE : $($i.Name)*" -or $t -notlike '*NATURE :*' -or $t -like '*Aucune explication détaillée*') { $miss += $i.Key }
            } }
            if ($miss.Count) { return "Actions sans explication : $($miss -join ', ')" }
            $mb = Get-OTHActionExplain -Act ([pscustomobject]@{ Key = 'net-modbus'; Name = 'Modbus'; Desc = 'd'; Apply = $false; Domains = @() }) -Params @{ Target = '10.0.0.5' }
            $s7 = Get-OTHActionExplain -Act ([pscustomobject]@{ Key = 'net-s7'; Name = 'S7'; Desc = 'd'; Apply = $false; Domains = @() }) -Params @{ Target = '10.0.0.5' }
            $ping = Get-OTHActionExplain -Act ([pscustomobject]@{ Key = 'net-ping'; Name = 'Ping'; Desc = 'd'; Apply = $false; Domains = @() }) -Params @{ Target = '10.0.0.5'; Count = '3' }
            $upd = Get-OTHActionExplain -Act ([pscustomobject]@{ Key = 'update'; Name = 'WU'; Desc = 'd'; Apply = $true; Domains = @('Update') }) -Cfg @{ UpdateMode = 'Notify' }
            $dns = Get-OTHActionExplain -Act ([pscustomobject]@{ Key = 'dns'; Name = 'DNS'; Desc = 'd'; Apply = $true; Domains = @('Dns') }) -Cfg @{ Dns = @('10.0.0.2') }
            $evil = Get-OTHActionExplain -Act ([pscustomobject]@{ Key = 'net-ping'; Name = 'Ping'; Desc = 'd'; Apply = $false; Domains = @() }) -Params @{ Target = "a;calc`e[31m" }
            $okFrame = ($mb -like ('*' + (ConvertTo-OTHHex (New-OTHModbusRequest)) + '*')) -and ($mb -like ('*' + (ConvertTo-OTHHex (New-OTHModbusReadRequest)) + '*')) -and ($s7 -like ('*' + (ConvertTo-OTHHex (New-OTHS7Request)) + '*')) -and ($mb -like '*Jamais envoyées*écriture*')
            $okCmds = ($ping -like '*Ping]::Send(''10.0.0.5''*x 3*') -and ($ping -like '*Test-Connection -ComputerName 10.0.0.5 -Count 3*')
            $okPlan = ($upd -like '*NoAutoUpdate = 0 (DWord)*') -and ($upd -like '*Set-ItemProperty -Path*AUOptions*') -and ($upd -like '*Set-Service -Name UsoSvc -StartupType Manual*') -and ($upd -like '*wuauserv est redémarré*') -and ($upd -like '*MODIFIE LA MACHINE*') -and ($dns -like '*Set-DnsClientServerAddress*10.0.0.2*')
            $okSan = ($evil -notmatch '[\x00-\x1F\x7F]' -or $evil -match '^[\x09\x0A\x0D\x20-\x7E\u00A0-\uFFFF]*$') -and ($evil -notlike '*\e*')
            $okFrame -and $okCmds -and $okPlan -and ($evil -notlike "*$([char]27)*") -and ((& $snap) -eq $f0) -and -not $script:OTH.Persist
        }
        Run-Test 'Comprendre : coloration (commandes, commentaires, octets, état) sans perte de texte' {
            function K($line) { @(Get-OTHExplainRuns $line) }
            function Of($runs, $kind) { (@($runs | Where-Object { $_.Kind -eq $kind } | ForEach-Object { $_.Text }) -join '|') }
            $ps = K '  PS> Get-NetRoute -AddressFamily IPv4'
            $n1 = K '  1. Get-CimInstance Win32_Share   # liste les partages'
            $n2 = K '  1. Connexion TCP vers 10.0.0.5:502, envoi d''UNE requête'
            $n3 = K '  2. Get-ScheduledTask : tâches non désactivées'
            $eq = K '      équivalent : Set-ItemProperty -Path ''HKLM:\X'' -Name ''N'' -Value 0 -Type DWord'
            $fr = K '  Requête envoyée : 00 01 00 00 00 05 01 2B 0E 01 00'
            $an = K '    2B          fonction 43 (0x2B) : « Encapsulated Interface Transport »'
            $pl = K '  - WU-008 : service wuauserv : démarrage Manual   [actuel : DÉJÀ CONFORME]'
            $pw = K '  - WU-011 : service UsoSvc : démarrage Manual   [actuel : Startup=Automatic, State=Running]'
            $hd = K '=== COMPRENDRE : X ==='
            $wr = K 'À SAVOIR : COUPE la session'
            $plain = @(K 'Texte courant sans rien de particulier.')
            $sample = @('  PS> Get-NetRoute -AddressFamily IPv4', '  1. Get-CimInstance Win32_Share   # liste', '  Requête envoyée : 00 01 2B', '    2B          fonction', '  - X : y   [actuel : z]   fin', '', '   ', 'NATURE : x')
            $lossless = -not @($sample | Where-Object { ((K $_ | ForEach-Object { $_.Text }) -join '') -ne $_ }).Count
            # invariant sur TOUTES les explications du menu : la concaténation des segments redonne exactement chaque ligne
            $bad = 0
            foreach ($sec in (Get-OTHMenu)) { foreach ($i in $sec.Items) {
                $act = [pscustomobject]@{ Key = $i.Key; Name = $i.Name; Desc = $i.Desc; Apply = $i.Apply; Domains = @($i.Domains) }
                foreach ($ln in ((Get-OTHActionExplain -Act $act -Cfg @{} -Params @{ Target = '10.0.0.5' }) -split "`r?`n")) { if (((K $ln | ForEach-Object { $_.Text }) -join '') -ne $ln) { $bad++ } }
            } }
            (Of $ps 'command') -eq 'Get-NetRoute -AddressFamily IPv4' -and (Of $n1 'command') -eq 'Get-CimInstance Win32_Share' -and (Of $n1 'comment') -like '*# liste les partages' -and
            -not (Of $n2 'command') -and (Of $n3 'command') -eq 'Get-ScheduledTask' -and (Of $eq 'command') -like 'Set-ItemProperty -Path*DWord' -and
            (Of $fr 'bytes') -eq '00 01 00 00 00 05 01 2B 0E 01 00' -and (Of $an 'bytes') -eq '2B' -and (Of $pl 'ok') -eq '[actuel : DÉJÀ CONFORME]' -and
            (Of $pw 'warn') -like '[[]actuel : Startup=Automatic*' -and (Of $hd 'header') -like '=== COMPRENDRE*' -and (Of $wr 'warn') -like 'À SAVOIR*' -and
            ($plain.Count -eq 1 -and $plain[0].Kind -eq 'normal') -and $lossless -and ($bad -eq 0)
        }
        Run-Test 'Comprendre : fenêtre popup (couleurs réelles, texte copiable, réutilisée)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $w = New-OTHExplainForm
            try {
                $txt = "=== COMPRENDRE : X ===`nCE QUE FAIT L'OUTIL :`n  1. Get-NetTCPConnection -State Listen   # ports ouverts`n  Requête envoyée : 00 01 2B`n  - WU-001 : x   [actuel : DÉJÀ CONFORME]`nÀ SAVOIR : attention`n"
                Set-OTHExplainContent $w 'X' $txt
                $t = $w.Box.Text
                function ColorAt($s, $len) { $w.Box.Select($t.IndexOf($s), $len); $w.Box.SelectionColor.ToArgb() }
                $cmd = ColorAt 'Get-NetTCPConnection' 3; $com = ColorAt '# ports ouverts' 3; $hex = ColorAt '00 01 2B' 2; $ok = ColorAt '[actuel : DÉJÀ' 3; $warn = ColorAt 'À SAVOIR' 3
                $txtc = ColorAt 'attention' 3
                $w.Box.Select($t.IndexOf('=== COMPRENDRE'), 3); $boldHeader = $w.Box.SelectionFont.Bold
                $w.Box.Select($t.IndexOf('Get-NetTCPConnection'), 3); $boldCmd = $w.Box.SelectionFont.Bold
                $titleOk = ($w.Form.Text -eq 'Comprendre : X'); $copyOk = ([string]$w.Form.Tag -like '*Get-NetTCPConnection -State Listen*') -and ([string]$w.Form.Tag -match "`r`n")
                Set-OTHExplainContent $w 'Y' "=== COMPRENDRE : Y ===`nautre"        # réutilisation : le contenu est remplacé
                $reuse = ($w.Box.Text -notlike '*Get-NetTCPConnection*') -and ($w.Box.Text -like '*autre*') -and ($w.Form.Text -eq 'Comprendre : Y')
                $C = [System.Drawing.Color]
                ($cmd -eq $C::Cyan.ToArgb()) -and ($com -eq $C::Gray.ToArgb()) -and ($hex -eq $C::Gold.ToArgb()) -and ($ok -eq $C::LimeGreen.ToArgb()) -and ($warn -eq $C::Orange.ToArgb()) -and
                ($txtc -eq $C::Orange.ToArgb() -or $txtc -eq $C::LightGreen.ToArgb()) -and $boldHeader -and -not $boldCmd -and $titleOk -and $copyOk -and $reuse -and
                $w.Form.ShowInTaskbar -eq $false -and $w.Box.ReadOnly
            } finally { $w.Form.Dispose() }
        }
        Run-Test 'Guide : popup à part (titres, code coloré, tableaux lisibles), distincte de « Comprendre », fermeture sans erreur' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:guideWin = $null; $script:explainWin = New-OTHExplainForm
            try {
                $bt = [string][char]96; $md = "# Mon guide : titre`n`n## À quoi ça sert ?`nUn **texte** avec ${bt}code${bt}.`n`n| A | B |`n|---|---|`n| un | deux |`n`n> Attention : danger`n${bt}${bt}${bt}powershell`n.\WerbOTHarden.ps1 -Mode Audit`n${bt}${bt}${bt}`n"
                Show-OTHExplainWindow -Owner $null -Title 'E' -Text "=== COMPRENDRE : E ===`nexplication"
                $script:explainWin.Form.Opacity = 0
                $err = ''
                try { Show-OTHGuideWindow -Owner $null -Title 'Mon guide' -Text $md; $script:guideWin.Form.Opacity = 0 } catch { $err = $_.Exception.Message }
                $g = $script:guideWin; $t = $g.Box.Text
                $C = [System.Drawing.Color]
                $at = { param($s) $g.Box.Select($t.IndexOf($s), 3); $g.Box.SelectionColor.ToArgb() }
                $g.Box.Select($t.IndexOf('À QUOI'), 3); $boldH = $g.Box.SelectionFont.Bold
                $sep = [bool]($t -match '---')
                $ok = (-not $err) -and ($g.Form.Text -eq 'Guide : Mon guide') -and ($t -like '*À QUOI ÇA SERT ?*') -and (-not $t.Contains('**')) -and (-not $t.Contains($bt)) -and (-not $sep) -and ($t -like '*| un | deux |*') -and
                    ((& $at '.\WerbOTHarden.ps1') -eq $C::Cyan.ToArgb()) -and ((& $at 'Attention') -eq $C::Orange.ToArgb()) -and $boldH -and
                    ($script:explainWin.Box.Text -like '*explication*') -and ($script:explainWin.Form.Text -eq 'Comprendre : E') -and -not [object]::ReferenceEquals($g.Form, $script:explainWin.Form)
                $btn = @($g.Form.Controls | ForEach-Object { $_.Controls } | Where-Object { $_ -is [System.Windows.Forms.Button] -and $_.Text -eq 'Fermer' })[0]
                $btn.PerformClick(); $hid = -not $g.Form.Visible
                Show-OTHGuideWindow -Owner $null -Title 'Autre' -Text '# Autre'; $script:guideWin.Form.Opacity = 0
                $reuse = ($script:guideWin.Form.Text -eq 'Guide : Autre') -and [object]::ReferenceEquals($g.Form, $script:guideWin.Form)
                $ok -and $hid -and $reuse
            } finally { if ($script:guideWin) { $script:guideWin.Form.Dispose() }; $script:explainWin.Form.Dispose(); $script:guideWin = $null; $script:explainWin = $null }
        }
        Run-Test 'Comprendre : la popup se ferme sans erreur (Fermer, Échap, croix) et reste réutilisable' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            # Régression : les gestionnaires utilisaient une variable locale de la fonction constructrice (nulle après son retour)
            $script:explainWin = New-OTHExplainForm
            $script:explainWin.Form.Opacity = 0
            $err = ''
            try {
                Show-OTHExplainWindow -Owner $null -Title 'T' -Text "=== COMPRENDRE : T ===`nx"
                $f = $script:explainWin.Form
                $shown = $f.Visible
                $btnClose = @($f.Controls | ForEach-Object { $_.Controls } | Where-Object { $_ -is [System.Windows.Forms.Button] -and $_.Text -eq 'Fermer' })[0]
                $btnCopy = @($f.Controls | ForEach-Object { $_.Controls } | Where-Object { $_ -is [System.Windows.Forms.Button] -and $_.Text -like 'Copier*' })[0]
                $btnCopy.PerformClick()
                $btnClose.PerformClick(); $hid1 = -not $f.Visible
                Show-OTHExplainWindow -Owner $null -Title 'T2' -Text "=== COMPRENDRE : T2 ===`ny"
                $kea = [System.Windows.Forms.KeyEventArgs]::new([System.Windows.Forms.Keys]::Escape)
                $m = [System.Windows.Forms.Form].GetMethod('OnKeyDown', [System.Reflection.BindingFlags]'NonPublic,Instance'); [void]$m.Invoke($f, [object[]]($kea)); $hid2 = -not $f.Visible
                Show-OTHExplainWindow -Owner $null -Title 'T3' -Text "=== COMPRENDRE : T3 ===`nz"
                $f.Close(); $hid3 = (-not $f.Visible) -and (-not $f.IsDisposed)
                Show-OTHExplainWindow -Owner $null -Title 'T4' -Text "=== COMPRENDRE : T4 ===`nw"
                $again = $f.Visible -and ($f.Text -eq 'Comprendre : T4') -and ($script:explainWin.Form -eq $f)
            } catch { $err = $_.Exception.Message }
            finally { try { $script:explainWin.Form.Dispose() } catch { }; $script:explainWin = $null }
            if ($err) { return "Échec : $err" }
            $shown -and $hid1 -and $hid2 -and $hid3 -and $again
        }
        Run-Test 'Éditeur JSON : sérialisation stable (types, échappements) et aller-retour de TOUS les fichiers fournis' {
            $o = [ordered]@{ s = "a`"b\c`nd`te é $([char]1)"; n = 255; b = $true; z = $null; arr = @('x', 'y'); empty = @(); obj = [ordered]@{ min_build = 6000 }; deep = @([ordered]@{ k = 1; l = @(1, 2) }) }
            $j = ConvertTo-OTHJson $o
            $back = $j | ConvertFrom-Json
            function Deq($a, $b) {
                if ($null -eq $a -or $null -eq $b) { return ($null -eq $a -and $null -eq $b) }
                if ($a -is [System.Management.Automation.PSCustomObject] -or $a -is [System.Collections.IDictionary]) {
                    $na = if ($a -is [System.Collections.IDictionary]) { @($a.Keys) } else { @($a.PSObject.Properties.Name) }
                    $nb = if ($b -is [System.Collections.IDictionary]) { @($b.Keys) } else { @($b.PSObject.Properties.Name) }
                    if ($na.Count -ne $nb.Count) { return $false }
                    foreach ($k in $na) { if ($nb -notcontains $k) { return $false }; if (-not (Deq $a.$k $b.$k)) { return $false } }
                    return $true
                }
                if ($a -is [string]) { return ($b -is [string] -and $a -ceq $b) }
                if ($a -is [System.Collections.IEnumerable]) { $x = @($a); $y = @($b); if ($x.Count -ne $y.Count) { return $false }; for ($i = 0; $i -lt $x.Count; $i++) { if (-not (Deq $x[$i] $y[$i])) { return $false } }; return $true }
                $a -eq $b
            }
            $unit = (Deq $o $back) -and ($j -notmatch "'") -and ($j -like '*"min_build": 6000*') -and $j.Contains('"arr": ["x", "y"]')
            $pd = Resolve-OTHPolicyDir $null
            if (-not $pd) { return $unit }
            $bad = @()
            foreach ($f in @(Get-ChildItem -LiteralPath $pd -Recurse -Filter '*.json' -File | Where-Object { $_.Name -ne 'manifest.json' -and $_.Name -notlike '*.schema.json' })) {
                try {
                    $r = Read-OTHEditorDoc $f.FullName
                    $p1 = Join-Path $tmp ('rt1-' + $f.Name); $p2 = Join-Path $tmp ('rt2-' + $f.Name)
                    [void](Save-OTHEditorDoc -Doc $r.Doc -Kind $r.Kind -Path $p1)
                    $orig = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                    $new = Get-Content -LiteralPath $p1 -Raw -Encoding UTF8 | ConvertFrom-Json
                    $r2 = Read-OTHEditorDoc $p1; [void](Save-OTHEditorDoc -Doc $r2.Doc -Kind $r2.Kind -Path $p2)
                    $bytes = [IO.File]::ReadAllBytes($p1); $noBom = -not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF)
                    if (-not (Deq $orig $new)) { $bad += "$($f.Name) : contenu différent" }
                    if ((Get-Content -LiteralPath $p1 -Raw) -ne (Get-Content -LiteralPath $p2 -Raw)) { $bad += "$($f.Name) : non idempotent" }
                    if (-not $noBom) { $bad += "$($f.Name) : BOM" }
                } catch { $bad += "$($f.Name) : $($_.Exception.Message)" }
            }
            if ($bad.Count) { return "Échec : $($bad -join ' | ')" }
            $unit
        }
        Run-Test 'Éditeur JSON : validation (mêmes règles que le chargeur) et enregistrement gardé' {
            $d = New-OTHEditorDoc 'policies'
            $empty = Test-OTHEditorDoc $d 'policies'
            $p = New-OTHEditorItem $d 'policies'; Set-OTHProp $d 'policies' @($p)
            $okDoc = (Test-OTHEditorDoc $d 'policies')
            $p2 = Copy-OTHEditorItem $p $d 'policies'; $p2.id = $p.id            # doublon volontaire
            Set-OTHProp $d 'policies' @($p, $p2)
            $dup = Test-OTHEditorDoc $d 'policies'
            $p2.id = 'WIN-SYS-002'; $p2.severity = 'extreme'; $p2.target.hive = 'HKCU'
            $bad = Test-OTHEditorDoc $d 'policies'
            $warn = (Test-OTHEditorDoc $d 'policies').Warnings[0]
            $p2.severity = 'low'; $p2.target.hive = 'HKLM'
            $nextOk = (Get-OTHNextId $d 'policies' 'SYS') -eq 'WIN-SYS-003'
            $copy = Copy-OTHEditorItem $p $d 'policies'
            # liens
            $l = New-OTHEditorDoc 'links'; $li = New-OTHEditorItem $l 'links'; Set-OTHProp $l 'links' @($li)
            $lok = (Test-OTHEditorDoc $l 'links'); $li.check = 'powershell'; $li.port = 99999
            $lbad = Test-OTHEditorDoc $l 'links'; $li.check = 'tcp'; $li.port = 80
            # garde d'enregistrement
            function Refuse($path) { try { [void](Save-OTHEditorDoc -Doc $d -Kind 'policies' -Path $path); $false } catch { $true } }
            $d2 = New-OTHEditorDoc 'policies'
            $inv = try { [void](Save-OTHEditorDoc -Doc $d2 -Kind 'policies' -Path (Join-Path $tmp 'invalide.json')); $false } catch { $true }
            $sub = Join-Path $tmp 'ed-sub'; New-Item -ItemType Directory -Path $sub -Force | Out-Null      # dossier dédié : le chargeur lit TOUT le dossier
            $good = Join-Path $sub 'ed-ok.json'
            $saved = Save-OTHEditorDoc -Doc $d -Kind 'policies' -Path $good
            $loaded = Import-OTHPolicies -Dir (Split-Path -Parent $good) -PolicyProfile 'strict' -Os @{ Build = 19045; ProductType = 1 }
            $lp = Join-Path $tmp 'ed-links.json'; [void](Save-OTHEditorDoc -Doc $l -Kind 'links' -Path $lp)
            $lset = Get-OTHLinkSet $lp
            $files = @(Get-ChildItem -LiteralPath $tmp -File | Where-Object { $_.Name -like 'ed-*.tmp' -or $_.Name -like '*.bak' })
            ($empty.Errors.Count -gt 0) -and ($okDoc.Errors.Count -eq 0) -and (@($okDoc.Items[0]).Count -eq 0) -and
            (@($dup.Items[1]) -join ' ') -like '*double*' -and (@($bad.Items[1]) -join ' ') -like '*severity*' -and (@($bad.Items[1]) -join ' ') -like '*hive*' -and
            (@($warn) -join ' ') -like '*aucune référence*' -and $nextOk -and ($copy.id -eq 'WIN-SYS-003') -and ($copy.title -like '*(copie)') -and
            $lok.Errors.Count -eq 0 -and (@($lbad.Items[0]) -join ' ') -like '*check*' -and (@($lbad.Items[0]) -join ' ') -like '*port*' -and
            (Refuse (Join-Path $tmp 'manifest.json')) -and (Refuse (Join-Path $tmp 'x.schema.json')) -and (Refuse (Join-Path $tmp 'x.txt')) -and (Refuse (Join-Path $tmp 'dossier-absent\x.json')) -and (Refuse (Join-Path $tmp 'a*.json')) -and $inv -and
            (Test-Path -LiteralPath $good) -and (@($loaded.Errors).Count -eq 0) -and ($loaded.Items.Count -eq 2) -and ($lset.Set.links.Count -eq 1) -and -not $files.Count
        }
        Run-Test 'Éditeur JSON : interface réelle (clics, champs, validation en direct, type, périmètre, enregistrement)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $src = Join-Path $tmp 'ed-ui.json'
            $d0 = New-OTHEditorDoc 'policies'; $p0 = New-OTHEditorItem $d0 'policies'; $p0.id = 'WIN-USB-001'; $p0.title = 'Un'; $p0.references = @('ANSSI hygiène M15'); $p0.description = 'd'
            Set-OTHProp $d0 'policies' @($p0); [void](Save-OTHEditorDoc -Doc $d0 -Kind 'policies' -Path $src)
            $r = Read-OTHEditorDoc $src
            $ed = New-OTHEditorForm -Doc $r.Doc -Kind $r.Kind -Path $src
            $err = ''
            try {
                $ed.Form.Opacity = 0; $ed.Form.Show()
                $btn = { param($t) @($ed.Form.Controls | ForEach-Object { $_.Controls } | ForEach-Object { $_; $_.Controls } | Where-Object { $_ -is [System.Windows.Forms.Button] -and $_.Text -eq $t })[0] }
                $n0 = @(Get-OTHEditorItems $ed.Doc 'policies').Count
                (& $btn 'Ajouter').PerformClick()
                $n1 = @(Get-OTHEditorItems $ed.Doc 'policies').Count; $selAfterAdd = $ed.Sel; $dirty1 = $ed.Dirty
                $ed.Ctl['id'].Ctl.Text = 'mauvais'                                       # déclenche le gestionnaire réel
                $errNow = @($ed.Validation.Items[1]).Count; $saveOff = -not $ed.BtnSave.Enabled
                $ed.Ctl['id'].Ctl.Text = 'WIN-NET-777'
                $okNow = (@($ed.Validation.Items[1]).Count -eq 0) -and $ed.BtnSave.Enabled
                $ed.Ctl['type'].Ctl.SelectedItem = 'service'
                $svcVisible = $ed.Ctl['svc_name'].Panel.Visible -and -not $ed.Ctl['reg_path'].Panel.Visible
                $ed.Ctl['svc_name'].Ctl.Text = 'RemoteRegistry'; $ed.Ctl['svc_startup'].Ctl.SelectedItem = 'Disabled'; $ed.Ctl['svc_state'].Ctl.SelectedItem = 'Stopped'
                $ed.Ctl['min_build'].Ctl.Text = '10240'; $ed.Ctl['product_types'].Ctl.Controls[0].Checked = $true
                $ed.Ctl['references'].Ctl.Text = "ANSSI-PA-108 R156 (C1)`r`nIEC 62443-3-3 SR 7.7"
                $ed.Ctl['profiles'].Ctl.Controls[1].Checked = $true
                $it = @(Get-OTHEditorItems $ed.Doc 'policies')[1]
                $mapped = ($it.type -eq 'service') -and ($it.target.name -eq 'RemoteRegistry') -and ($it.target.startup -eq 'Disabled') -and ($it.target.state -eq 'Stopped') -and
                    ($it.applies_to.min_build -eq 10240) -and (@($it.applies_to.product_types) -contains 'workstation') -and (@($it.references).Count -eq 2) -and (@($it.profiles) -contains 'standard') -and
                    -not $it.target.PSObject.Properties['path']
                $ed.Ctl['min_build'].Ctl.Text = 'abc'; $badBuild = @($ed.Validation.Items[1]).Count -gt 0; $ed.Ctl['min_build'].Ctl.Text = ''
                $cur = @(Get-OTHEditorItems $ed.Doc 'policies')[1]; $noAp = (-not $cur.PSObject.Properties['applies_to']) -or (-not $cur.applies_to.min_build)
                $ed.HdrName.Text = 'ma-lib'; $ed.HdrVersion.Text = '2.0'
                $hdr = ($ed.Doc.library -eq 'ma-lib') -and ($ed.Doc.version -eq '2.0')
                (& $btn 'Dupliquer').PerformClick(); $n2 = @(Get-OTHEditorItems $ed.Doc 'policies').Count
                Remove-OTHEditorItem $ed; $n3 = @(Get-OTHEditorItems $ed.Doc 'policies').Count
                $out = Join-Path $tmp 'ed-ui-out.json'
                $res = Save-OTHEditorDoc -Doc $ed.Doc -Kind $ed.Kind -Path $out
                $lib = Import-OTHPolicies -Dir (Split-Path -Parent $out) -PolicyProfile 'standard' -Os @{ Build = 19045; ProductType = 1 }
                $ed.Dirty = $false
            } catch { $err = $_.Exception.Message }
            finally { try { $ed.Dirty = $false; $ed.Form.Close(); $ed.Form.Dispose() } catch { } }
            if ($err) { return "Échec : $err" }
            ($n1 -eq $n0 + 1) -and ($selAfterAdd -eq 1) -and $dirty1 -and ($errNow -gt 0) -and $saveOff -and $okNow -and $svcVisible -and $mapped -and $badBuild -and $noAp -and $hdr -and ($n2 -eq $n0 + 2) -and ($n3 -eq $n0 + 1) -and (Test-Path -LiteralPath $out)
        }
        Run-Test 'Bibliothèques : liste d''un dossier (valide, erreurs, doublon, illisible, autre JSON), lecture seule' {
            $d = Join-Path $tmp 'liblist'; New-Item -ItemType Directory -Path $d -Force | Out-Null
            $pol = '{"id":"WIN-TST-001","title":"t","os":"windows","severity":"low","ot_impact":"none","profiles":["safe","standard"],"type":"registry","target":{"hive":"HKLM","path":"SOFTWARE\\Vendor","name":"n","kind":"DWord","value":1}}'
            $bad = '{"id":"WIN-TST-002","title":"t","os":"windows","severity":"low","ot_impact":"none","profiles":["strict"],"type":"registry","target":{"hive":"HKCU","path":"SOFTWARE\\Vendor","name":"n","kind":"DWord","value":1}}'
            Set-Content -LiteralPath (Join-Path $d 'a-ok.json') -Value ('{"schema_version":1,"library":"ok-lib","version":"1.2","description":"desc","policies":[' + $pol + ']}') -Encoding UTF8
            Set-Content -LiteralPath (Join-Path $d 'b-erreurs.json') -Value ('{"schema_version":1,"library":"bad-lib","version":"0.1","policies":[' + $bad + ',' + $bad + ']}') -Encoding UTF8
            Set-Content -LiteralPath (Join-Path $d 'c-casse.json') -Value '{ pas du json' -Encoding UTF8
            Set-Content -LiteralPath (Join-Path $d 'd-autre.json') -Value '{"schema_version":1,"links":[]}' -Encoding UTF8
            Set-Content -LiteralPath (Join-Path $d 'manifest.json') -Value '{}' -Encoding UTF8
            $snap = { @(Get-ChildItem -LiteralPath $d -Recurse -File | ForEach-Object { $_.Name + $_.Length + $_.LastWriteTimeUtc.Ticks }) -join ';' }
            $before = & $snap
            $r = @(Get-OTHLibraryList $d)
            $after = & $snap
            $by = @{}; foreach ($x in $r) { $by[$x.File] = $x }
            $thr = try { [void](@(Get-OTHLibraryList (Join-Path $tmp 'nexiste-pas'))); $false } catch { $true }
            $pd = Resolve-OTHPolicyDir $null
            $shipped = if ($pd) { @(Get-OTHLibraryList $pd) } else { @() }
            ($r.Count -eq 4) -and ($by['a-ok.json'].Valid) -and ($by['a-ok.json'].Library -eq 'ok-lib') -and ($by['a-ok.json'].Version -eq '1.2') -and ($by['a-ok.json'].Count -eq 1) -and ($by['a-ok.json'].Profiles -like 'safe 1 · standard 1 · strict 0') -and
            (-not $by['b-erreurs.json'].Valid) -and ($by['b-erreurs.json'].Count -eq 2) -and (@($by['b-erreurs.json'].Errors | Where-Object { $_ -like '*hive*' }).Count -ge 1) -and (@($by['b-erreurs.json'].Errors | Where-Object { $_ -like '*double*' }).Count -eq 1) -and
            ($by['c-casse.json'].State -like 'Illisible*') -and ($by['d-autre.json'].State -like 'Pas une biblioth*') -and -not $by.ContainsKey('manifest.json') -and
            ($before -eq $after) -and $thr -and ((-not $pd) -or ((@($shipped | Where-Object Valid).Count -ge 1) -and -not @($shipped | Where-Object { -not $_.Valid -and $_.Count -gt 0 }).Count))
        }
        Run-Test 'Paramètres : réglages de session par défaut, résumé, menu sans réglages ni signature' {
            $d = Get-OTHDefaultSettings
            $saved = $script:settings
            $script:settings = @{ Profile = 'strict'; LibPath = 'C:\bib'; Unsigned = $true; Trust = 'strict' }
            $sum = Get-OTHSettingsSummary
            $script:settings = $saved
            $menu = @(Get-OTHMenu)
            $allDomains = @($menu | ForEach-Object { $_.Domains; $_.Items | ForEach-Object { $_.Domains } })
            ($d.Profile -eq 'standard') -and ($d.Trust -eq 'soft') -and -not $d.Unsigned -and -not $d.LibPath -and
            ($sum -like '*profil strict*C:\bib*confiance stricte*non signé accepté*') -and
            -not (@($menu | Where-Object { $_.Section -eq 'Signature' }).Count) -and ($allDomains -notcontains 'Trust') -and (-not (@($allDomains | Where-Object { $_ -like 'Sig*' }).Count))
        }
        Run-Test 'Guides : liste, rattachement au menu, nom de guide validé' {
            $list = @(Get-OTHGuideList)
            if (-not $list.Count) { return 'SKIP : dossier guides introuvable' }
            $names = @($list | ForEach-Object { $_.Name })
            $missing = @(Get-OTHMenu | Where-Object { $_.Guide -and ($names -notcontains $_.Guide) })
            $trav = try { [void](Get-OTHGuideText '..\..\LICENSE'); $false } catch { $true }
            ($list.Count -ge 6) -and -not $missing.Count -and $trav -and ((Get-OTHGuideText $names[0]).Length -gt 100) -and ((Get-OTHGuideText 'inexistant') -like 'Guide introuvable*')
        }
        Run-Test 'Audit complet en lecture seule (Windows)' {
            if (-not $isWin) { return 'SKIP : non Windows' }
            $script:OTH.DryRun = $false
            $r = @(Invoke-OTHRun -Cfg @{})
            ($r.Count -ge 3) -and -not ($r | Where-Object { $_.Status -notin 'Info' })
        }
        Run-Test 'Journal : ligne écrite' {
            $script:OTH.Persist = $true
            Write-OTHLog INFO 'selftest'
            @(Get-ChildItem -LiteralPath (Join-Path $tmp 'logs') -Filter '*.log').Count -eq 1
        }
    } finally {
        $script:OTHPinnedTrust = $savedPinned; $script:SigSessionTrust = $savedSessionTrust
        $script:OTH.DryRun = $savedDry; $script:OTH.Backups = $savedBk; $script:OTH.DataDir = $savedData; $script:OTH.SessionId = $savedSid; $script:OTH.Persist = $savedPersist; $script:OTH.TempDir = $savedTemp
        Remove-Item -LiteralPath $testKey -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
    $results
}

function Format-OTHTestResults($Results) {
    ($Results | ForEach-Object {
        $line = '{0,-6} {1}' -f $_.Statut, $_.Test
        if ($_.Detail) { $line += "  -> $($_.Detail)" }
        $line
    }) -join "`r`n"
}

#endregion
#region Gui.ps1
# ============================================================
#  WerbOTHarden - Interface WinForms (base : NTP-Manager)
#  Menu gauche : sections (familles d'actions) > actions.
#  ZERO TRACE : aucun rapport écrit automatiquement ; "Ouvrir" = fichier temporaire purgé à la fermeture.
# ============================================================

# Définition du menu, rangé par INTENTION (Family) : VOIR (lecture seule) > TESTER (émet du trafic) > CONFIGURER (modifie) > DURCIR (politiques) > OUTILS.
# Pour ajouter une action : l'ajouter à une section ; pour une famille : ajouter une section avec son Family. Nature de chaque action : read | net | write.
$script:OTHFamilies = [ordered]@{
    'VOIR'       = @{ Nature = 'read';  Desc = 'Lecture seule : rien n''est modifié, aucun trafic n''est émis. Sans risque pour la production.' }
    'TESTER'     = @{ Nature = 'net';   Desc = 'Émet du trafic vers la cible que VOUS indiquez, uniquement au clic sur Exécuter. Aucune cible par défaut.' }
    'CONFIGURER' = @{ Nature = 'write'; Desc = 'Modifie la machine : simulation par défaut, sauvegarde avant chaque modification, retour arrière possible.' }
    'DURCIR'     = @{ Nature = 'write'; Desc = 'Applique les politiques de la bibliothèque : simulation par défaut, impact OT indiqué, retour arrière possible.' }
    'OUTILS'     = @{ Nature = 'read';  Desc = 'Restauration, effacement des traces locales et auto-tests.' }
}
$script:OTHNatureGlyph = @{ read = [string][char]0x25C7; net = [string][char]0x25C8; write = [string][char]0x25C6 }   # ◇ lecture seule, ◈ trafic, ◆ modifie

function Get-OTHMenu {
    @(
        @{ Family = ''; Section = 'Audit complet'; Guide = '01-premiers-pas'; Desc = 'Lecture seule : état de la machine (DNS, NTP, Windows Update, politiques), aucune modification. Point d''entrée recommandé.'; Domains = @('Dns', 'Ntp', 'Update', 'Policy'); Items = @(
            @{ Key = 'audit'; Name = 'Audit complet'; Apply = $false; Nature = 'read'; Domains = @('Dns', 'Ntp', 'Update', 'Policy'); Desc = "Audit complet en lecture seule. Les paramètres renseignés servent de cible de conformité." }
        ) },
        # ---------------- VOIR ----------------
        @{ Family = 'VOIR'; Section = 'Réseau local'; Guide = '02-diagnostic-reseau'; Desc = 'Lecture seule, locale : aucun trafic n''est émis vers le réseau.'; Domains = @(Get-OTHNetSectionDomains 'diag'); Items = @(Get-OTHNetMenuItems 'diag') },
        @{ Family = 'VOIR'; Section = 'Exposition réseau'; Guide = '02-diagnostic-reseau'; Desc = 'Lecture seule : pare-feu, partages et configuration SMB.'; Domains = @(Get-OTHNetSectionDomains 'expo'); Items = @(Get-OTHNetMenuItems 'expo') },
        @{ Family = 'VOIR'; Section = 'Inventaire de la machine'; Guide = '15-inventaire-de-la-machine'; Desc = 'Lecture seule : relevé complet de la machine (système, matériel, réseau, applications, comptes, correctifs, certificats, durcissement), enregistrable en JSON pour WerbExploitation.'; Domains = @(); Items = @(Get-OTHAuditMenuItems -Group 'inventaire') },
        @{ Family = 'VOIR'; Section = 'Comptes et accès'; Guide = '13-comptes-et-protection-du-poste'; Desc = 'Lecture seule : qui est administrateur, état des comptes locaux, politique de mot de passe, événements sensibles du journal de sécurité.'; Domains = @(); Items = @(Get-OTHAuditMenuItems -Group 'compte') },
        @{ Family = 'VOIR'; Section = 'Protection du poste'; Guide = '13-comptes-et-protection-du-poste'; Desc = 'Lecture seule : antivirus, chiffrement BitLocker, certificats, état des mises à jour.'; Domains = @(); Items = @(Get-OTHAuditMenuItems -Group 'poste') },
        @{ Family = 'VOIR'; Section = 'Démarrage et persistance'; Guide = '11-diagnostic-systeme'; Desc = 'Lecture seule : ce qui se lance tout seul (démarrage, tâches planifiées, services automatiques).'; Domains = @(); Items = @(Get-OTHAuditMenuItems -Group 'persist') },
        # ---------------- TESTER ----------------
        @{ Family = 'TESTER'; Section = 'Joignabilité'; Guide = '03-tests-reseau'; Desc = 'Ping, port TCP, traceroute, résolution DNS vers la cible indiquée, uniquement au clic sur Exécuter. Aucune cible par défaut.'; Domains = @(Get-OTHNetSectionDomains 'test'); Items = @(Get-OTHNetMenuItems 'test') },
        @{ Family = 'TESTER'; Section = 'Protocoles industriels'; Guide = '04-protocoles-industriels'; Desc = 'Modbus, S7, EtherNet/IP, OPC UA, IEC 104 : requêtes en LECTURE SEULE, uniquement au clic. Aucune écriture n''est jamais émise.'; Domains = @(Get-OTHNetSectionDomains 'indus'); Items = @(Get-OTHNetMenuItems 'indus') },
        @{ Family = 'TESTER'; Section = 'Protocoles IT'; Guide = '05-protocoles-it'; Desc = 'NTP, HTTP, TLS, bannière TCP : requêtes ponctuelles vers la cible indiquée, uniquement au clic.'; Domains = @(Get-OTHNetSectionDomains 'it'); Items = @(Get-OTHNetMenuItems 'it') },
        @{ Family = 'TESTER'; Section = 'Test de liaison'; Guide = '07-valider-une-liaison'; Desc = 'Compare les liaisons ATTENDUES (profil ou fichier JSON) au constaté : conforme / non conforme. Émet du trafic vers la cible, uniquement au clic.'; Domains = @(Get-OTHNetSectionDomains 'link'); Items = @(Get-OTHNetMenuItems 'link') },
        # ---------------- CONFIGURER ----------------
        @{ Family = 'CONFIGURER'; Section = 'Réseau'; Guide = '06-adresse-ip-et-rollback'; Desc = 'Configuration réseau : DNS, NTP, adresse IP, cache DNS.'; Domains = (@('Dns', 'Ntp') + @(Get-OTHNetSectionDomains 'conf')); Items = @(
            @{ Key = 'dns'; Name = 'Serveurs DNS'; Apply = $true; Nature = 'write'; Domains = @('Dns'); Desc = 'Fixe les serveurs DNS de toutes les cartes réseau actives.' },
            @{ Key = 'ntp'; Name = 'Client NTP'; Apply = $true; Nature = 'write'; Domains = @('Ntp'); Desc = 'Configure W32Time : serveurs NTP manuels, service automatique.' }
        ) + @(Get-OTHNetMenuItems 'conf') },
        @{ Family = 'CONFIGURER'; Section = 'Pare-feu Windows'; Guide = '14-pare-feu-windows'; Desc = 'Profils (Domain, Private, Public) : activation et action par défaut ; règles : ajouter, retirer (celles de WerbOTHarden), activer ou désactiver. Simulation par défaut, sauvegarde et rollback.'; Domains = @(Get-OTHNetSectionDomains 'fw'); Items = @(Get-OTHNetMenuItems 'fw') },
        @{ Family = 'CONFIGURER'; Section = 'Mises à jour Windows'; Guide = '11-diagnostic-systeme'; Desc = 'Stratégie de mise à jour : à la demande, serveur choisi, ou bloquée.'; Domains = @('Update'); Items = @(
            @{ Key = 'update'; Name = 'Politique Windows Update'; Apply = $true; Nature = 'write'; Domains = @('Update'); Desc = 'Unmanaged (défaut Windows) | Manual (pas d''auto) | Notify (notification : l''opérateur valide) | Server (WSUS choisi) | Blocked (interdit).' }
        ) },
        @{ Family = 'CONFIGURER'; Section = 'Programmes au démarrage'; Guide = '12-programmes-au-demarrage'; Desc = 'Ajouter ou retirer un programme lancé à l''ouverture de session (clé Run de la machine). Simulation par défaut, sauvegarde et rollback.'; Domains = @(Get-OTHNetSectionDomains 'boot'); Items = @(Get-OTHNetMenuItems 'boot') },
        # ---------------- DURCIR ----------------
        @{ Family = 'DURCIR'; Section = 'Politiques de durcissement'; Guide = '10-politiques-de-durcissement'; Desc = 'Politiques de la bibliothèque JSON (registre, services...).'; Domains = @('Policy'); Items = @(
            @{ Key = 'policy'; Name = 'Politiques de durcissement'; Apply = $true; Nature = 'write'; Domains = @('Policy'); Desc = 'Applique les politiques du profil choisi. Chaque politique indique son impact OT dans le rapport.' }
        ) },
        # ---------------- OUTILS ----------------
        @{ Family = 'OUTILS'; Section = 'Maintenance'; Desc = 'Restauration, effacement des traces et auto-tests.'; Domains = @(); Items = @(
            @{ Key = 'rollback'; Name = 'Annuler la dernière session'; Apply = $true; Nature = 'write'; Domains = @(); Desc = 'Restaure les valeurs sauvegardées de la dernière session.' },
            @{ Key = 'purge'; Name = 'Effacer les traces locales'; Apply = $true; Nature = 'write'; Domains = @(); Desc = 'Supprime journaux, états de rollback et rapports locaux. Le rollback ne sera plus possible.' },
            @{ Key = 'tests'; Name = 'Auto-tests'; Apply = $false; Nature = 'read'; Domains = @(); Desc = 'Tests internes sans modification du système.' }
        ) }
    )
}

function Start-OTHGui {
    param([string]$ConfigFile)
    $script:OTH.GuiMode = $true      # les saisies de mot de passe passent par une boîte de dialogue masquée
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $mono = New-Object System.Drawing.Font('Consolas', 10)
    $bold = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)

    $script:form = New-Object System.Windows.Forms.Form
    $script:form.Text = "$($script:OTH.Product) $($script:OTH.Version) - $($script:OTH.Author)" + $(if (Test-OTHAdmin) { '' } else { '  [non administrateur : lecture seule]' })
    $script:form.Size = New-Object System.Drawing.Size(1180, 780); $script:form.StartPosition = 'CenterScreen'
    $script:form.MinimumSize = New-Object System.Drawing.Size(950, 600)

    # --- Menu gauche : sections > actions ---
    $left = New-Object System.Windows.Forms.Panel; $left.Dock = 'Left'; $left.Width = 340; $left.Padding = '8,8,4,8'
    $lbl = New-Object System.Windows.Forms.Label; $lbl.Text = 'Menu'; $lbl.Dock = 'Top'; $lbl.Height = 22; $lbl.Font = $bold
    $script:tree = New-Object System.Windows.Forms.TreeView
    $script:tree.Dock = 'Fill'; $script:tree.HideSelection = $false; $script:tree.ShowLines = $false; $script:tree.ShowRootLines = $false
    $script:tree.FullRowSelect = $true; $script:tree.ShowNodeToolTips = $true; $script:tree.ItemHeight = 26; $script:tree.Font = New-Object System.Drawing.Font('Segoe UI', 10)
    $firstAction = $null
    $natCol = @{ read = [System.Drawing.Color]::SeaGreen; net = [System.Drawing.Color]::RoyalBlue; write = [System.Drawing.Color]::Chocolate }
    $famNodes = @{}
    $allSections = @(Get-OTHMenu)
    foreach ($s in $allSections) {
        $parent = $script:tree.Nodes
        if ($s.Family) {
            if (-not $famNodes.ContainsKey($s.Family)) {
                $fi = $script:OTHFamilies[$s.Family]
                $fd = @($allSections | Where-Object { $_.Family -eq $s.Family } | ForEach-Object { $_.Domains } | Select-Object -Unique)
                $fn = New-Object System.Windows.Forms.TreeNode($s.Family + '   ' + $script:OTHNatureGlyph[$fi.Nature])
                $fn.NodeFont = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold); $fn.ForeColor = $natCol[$fi.Nature]
                $fn.Tag = [pscustomobject]@{ Kind = 'section'; Key = ''; Name = $s.Family; Apply = $false; Domains = $fd; Desc = $fi.Desc; Guide = '' }
                [void]$script:tree.Nodes.Add($fn); $famNodes[$s.Family] = $fn
            }
            $parent = $famNodes[$s.Family].Nodes
        }
        $sn = New-Object System.Windows.Forms.TreeNode($s.Section + '   ')     # espace de réserve : le gras est mesuré après la création du nœud
        $sn.NodeFont = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
        $sn.Tag = [pscustomobject]@{ Kind = 'section'; Key = ''; Name = $s.Section; Apply = $false; Domains = @($s.Domains); Desc = $s.Desc; Guide = [string]$s.Guide }
        foreach ($i in $s.Items) {
            $nat = if ($i.Nature) { [string]$i.Nature } elseif ($i.Apply) { 'write' } else { 'read' }
            $in = New-Object System.Windows.Forms.TreeNode($script:OTHNatureGlyph[$nat] + ' ' + $i.Name); $in.ToolTipText = $i.Name; $in.ForeColor = $natCol[$nat]
            $in.Tag = [pscustomobject]@{ Kind = 'action'; Key = $i.Key; Name = $i.Name; Apply = $i.Apply; Domains = @($i.Domains); Desc = $i.Desc; Guide = [string]$s.Guide }
            [void]$sn.Nodes.Add($in)
            if (-not $firstAction) { $firstAction = $in }
        }
        [void]$parent.Add($sn)
    }
    $script:tree.CollapseAll(); foreach ($n in $script:tree.Nodes) { $n.Expand() }       # familles ouvertes, sections repliées
    $lbl.Text = 'Menu    ' + $script:OTHNatureGlyph['read'] + ' lecture seule   ' + $script:OTHNatureGlyph['net'] + ' trafic   ' + $script:OTHNatureGlyph['write'] + ' modifie'
    $left.Controls.Add($script:tree); $left.Controls.Add($lbl)

    # --- Zone droite ---
    $right = New-Object System.Windows.Forms.TableLayoutPanel
    $right.Dock = 'Fill'; $right.Padding = '4,8,8,8'; $right.ColumnCount = 1; $right.RowCount = 4
    [void]$right.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 62)))
    [void]$right.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 175)))
    [void]$right.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 74)))
    [void]$right.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 100)))

    $script:lblCtx = New-Object System.Windows.Forms.Label; $script:lblCtx.Dock = 'Fill'; $script:lblCtx.TextAlign = 'BottomLeft'; $script:lblCtx.Font = $bold
    $script:grid = New-Object System.Windows.Forms.DataGridView
    $script:grid.Dock = 'Fill'; $script:grid.AllowUserToAddRows = $false; $script:grid.AllowUserToDeleteRows = $false; $script:grid.RowHeadersVisible = $false
    [void]$script:grid.Columns.Add('Name', 'Paramètre'); [void]$script:grid.Columns.Add('Value', 'Valeur'); [void]$script:grid.Columns.Add('Help', 'Aide')
    $script:grid.Columns[0].ReadOnly = $true; $script:grid.Columns[2].ReadOnly = $true
    $script:grid.Columns[0].AutoSizeMode = 'Fill'; $script:grid.Columns[0].FillWeight = 22
    $script:grid.Columns[1].AutoSizeMode = 'Fill'; $script:grid.Columns[1].FillWeight = 40
    $script:grid.Columns[2].AutoSizeMode = 'Fill'; $script:grid.Columns[2].FillWeight = 38
    $init = @{}
    if ($ConfigFile) { try { $init = Import-OTHConfigFile $ConfigFile } catch { } }
    # Réglages globaux (profil, bibliothèque, confiance) : fenêtre « Paramètres » (Settings.ps1), pas dans la grille
    $script:settings = Get-OTHDefaultSettings
    if ($init.PolicyProfile) { $script:settings.Profile = [string]$init.PolicyProfile }
    $script:rowDomain = @{ DNS = 'Dns'; NTP = 'Ntp'; MAJ_MODE = 'Update'; MAJ_SERVEUR = 'Update' }
    $rows = @(
        @('DNS', (@($init.Dns) -join ','), 'IPs séparées par des virgules'),
        @('NTP', (@($init.NtpServers) -join ','), 'Hôtes/IPs séparés par des virgules'),
        @('MAJ_MODE', [string]$init.UpdateMode, 'Unmanaged | Manual | Notify | Server | Blocked'),
        @('MAJ_SERVEUR', [string]$init.UpdateServer, 'URL WSUS (mode Server) http://hôte:8530')
    )
    # Paramètres des outils réseau (Network.ps1 : libellés et aide centralisés)
    foreach ($k in $script:NetParamLabel.Keys) {
        $script:rowDomain[$script:NetParamLabel[$k]] = 'Net' + $k
        $def = ''; if ($k -eq 'Count') { $def = '4' }
        $rows += , @($script:NetParamLabel[$k], $def, $script:NetParamHelp[$k])
    }
    foreach ($r in $rows) { [void]$script:grid.Rows.Add($r[0], $r[1], $r[2]) }
    foreach ($row in $script:grid.Rows) { $row.Cells[2].ToolTipText = [string]$row.Cells[2].Value }      # aide complète au survol (colonne tronquée)

    $bar = New-Object System.Windows.Forms.FlowLayoutPanel; $bar.Dock = 'Fill'; $bar.WrapContents = $true
    $script:chkDry = New-Object System.Windows.Forms.CheckBox; $script:chkDry.Text = 'Simulation (dry-run)'; $script:chkDry.Checked = $true; $script:chkDry.AutoSize = $true; $script:chkDry.Margin = '3,10,12,3'
    $script:btnSet = New-Object System.Windows.Forms.Button; $script:btnSet.Text = '⚙ Paramètres'; $script:btnSet.Width = 105; $script:btnSet.Height = 30
    $script:btnRun = New-Object System.Windows.Forms.Button; $script:btnRun.Text = '▶ Exécuter'; $script:btnRun.Width = 95; $script:btnRun.Height = 30
    $script:btnRep = New-Object System.Windows.Forms.Button; $script:btnRep.Text = 'Ouvrir le rapport'; $script:btnRep.Width = 110; $script:btnRep.Height = 30; $script:btnRep.Enabled = $false
    $script:btnSav = New-Object System.Windows.Forms.Button; $script:btnSav.Text = 'Enregistrer le rapport...'; $script:btnSav.Width = 140; $script:btnSav.Height = 30; $script:btnSav.Enabled = $false
    $script:btnClr = New-Object System.Windows.Forms.Button; $script:btnClr.Text = 'Effacer'; $script:btnClr.Width = 62; $script:btnClr.Height = 30
    $script:btnAbout = New-Object System.Windows.Forms.Button; $script:btnAbout.Text = 'À propos'; $script:btnAbout.Width = 72; $script:btnAbout.Height = 30
    $script:btnGuide = New-Object System.Windows.Forms.Button; $script:btnGuide.Text = '? Guide'; $script:btnGuide.Width = 66; $script:btnGuide.Height = 30
    $script:btnExp = New-Object System.Windows.Forms.Button; $script:btnExp.Text = 'ℹ Comprendre'; $script:btnExp.Width = 105; $script:btnExp.Height = 30
    $bar.Controls.AddRange(@($script:chkDry, $script:btnRun, $script:btnRep, $script:btnSav, $script:btnClr, $script:btnExp, $script:btnGuide, $script:btnSet, $script:btnAbout))

    $script:txt = New-Object System.Windows.Forms.TextBox
    $script:txt.Multiline = $true; $script:txt.Dock = 'Fill'; $script:txt.Font = $mono; $script:txt.ScrollBars = 'Both'; $script:txt.ReadOnly = $true
    $script:txt.BackColor = [System.Drawing.Color]::Black; $script:txt.ForeColor = [System.Drawing.Color]::LightGreen; $script:txt.WordWrap = $false

    $right.Controls.Add($script:lblCtx, 0, 0); $right.Controls.Add($script:grid, 0, 1); $right.Controls.Add($bar, 0, 2); $right.Controls.Add($script:txt, 0, 3)
    $script:form.Controls.Add($right); $script:form.Controls.Add($left)
    $script:state = @{ Results = $null; Mode = ''; Key = '' }

    function Out([string]$t) { $script:txt.AppendText("[$(Get-Date -Format 'HH:mm:ss')] $t`r`n`r`n") }

    # Configuration de l'action sélectionnée (partagée par l'exécution et le bouton « Comprendre »)
    function Get-GuiCfg($act) {
        $cfg = @{ AllowUnsigned = [bool]$script:settings.Unsigned; PolicyPath = [string]$script:settings.LibPath }
        if ($act.Domains -contains 'Dns')    { $v = Split-OTHList (Get-Val 'DNS'); if ($v) { $cfg.Dns = $v } }
        if ($act.Domains -contains 'Ntp')    { $v = Split-OTHList (Get-Val 'NTP'); if ($v) { $cfg.NtpServers = $v } }
        if ($act.Domains -contains 'Update') { $m = Get-Val 'MAJ_MODE'; if ($m) { $cfg.UpdateMode = $m; $cfg.UpdateServer = Get-Val 'MAJ_SERVEUR' } }
        if ($act.Domains -contains 'Policy') { $cfg.PolicyProfile = [string]$script:settings.Profile }
        $cfg
    }
    function Get-Val($n) { foreach ($r in $script:grid.Rows) { if ($r.Cells[0].Value -eq $n) { return ([string]$r.Cells[1].Value).Trim() } } return '' }

    # Contexte : n'afficher que les paramètres de la famille sélectionnée
    function Show-Context {
        $n = $script:tree.SelectedNode
        if (-not $n) { return }
        $t = $n.Tag
        $script:grid.CurrentCell = $null
        $any = $false
        foreach ($r in $script:grid.Rows) {
            $vis = (@($t.Domains) -contains $script:rowDomain[[string]$r.Cells[0].Value])
            $r.Visible = $vis; if ($vis) { $any = $true }
        }
        $script:grid.Visible = $any
        $script:lblCtx.Text = $(if ($t.Kind -eq 'section') { "Section : $($t.Name)`r`n$($t.Desc)" } else { "$($t.Name)`r`n$($t.Desc)" })
        if (@($t.Domains) -contains 'Policy') { $script:lblCtx.Text += "`r`n" + (Get-OTHSettingsSummary) + '  (bouton « ⚙ Paramètres »)' }
        $script:btnRun.Enabled = ($t.Kind -eq 'action')
    }
    $script:tree.Add_AfterSelect({ Show-Context })

    $script:btnClr.Add_Click({ $script:txt.Clear() })
    # Comprendre : explique l'action sélectionnée (nature, commandes, trame, ce qui serait modifié) SANS l'exécuter
    $script:btnExp.Add_Click({
        try {
            $n = $script:tree.SelectedNode; if (-not $n) { return }
            $act = $n.Tag
            if ($act.Kind -ne 'action') {
                $list = (@($n.Nodes | ForEach-Object { '  - ' + $_.Text }) -join "`n")
                Show-OTHExplainWindow -Owner $script:form -Title $act.Name -Text ("=== COMPRENDRE : $($act.Name) ===`n$($act.Desc)`n`nActions de cette section :`n$list`n`nSélectionnez une action puis cliquez sur « ℹ Comprendre » pour voir exactement ce qu'elle fait.")
                return
            }
            $np = @{}; foreach ($k in $script:NetParamLabel.Keys) { $np[$k] = Get-Val $script:NetParamLabel[$k] }
            $txt = Get-OTHActionExplain -Act $act -Cfg (Get-GuiCfg $act) -Params $np
            Show-OTHExplainWindow -Owner $script:form -Title $act.Name -Text ($txt -replace "`r?`n", "`n")
        } catch { Out "ERREUR : $($_.Exception.Message)" }
    })
    # Fenêtre Paramètres (modale) : réglages de session ; le contexte est rafraîchi à la fermeture
    $script:btnSet.Add_Click({ Show-OTHSettings $script:form; Show-Context })
    # Guide du novice : lecture seule d'un fichier .md fourni avec l'outil (aucune écriture, jamais exécuté)
    $script:btnGuide.Add_Click({
        $g = ''; if ($script:tree.SelectedNode) { $g = [string]$script:tree.SelectedNode.Tag.Guide }
        if (-not $g) { $g = '01-premiers-pas' }
        # Guide : popup à part (comme « Comprendre »), Markdown lu en lecture seule ; le panneau noir principal n'est pas touché
        $gt = $g; $gi = @(Get-OTHGuideList | Where-Object { $_.Name -eq $g })[0]; if ($gi -and $gi.Title) { $gt = $gi.Title }
        Show-OTHGuideWindow -Owner $script:form -Title $gt -Text ((Get-OTHGuideText $g) -replace "`r?`n", "`n")
    })
    $script:btnAbout.Add_Click({
        $msg = "$($script:OTH.Product) v$($script:OTH.Version)`r`n$($script:OTH.Author)`r`n`r`nConfiguration de base, durcissement et rapport pour machines OT isolées.`r`nAudit par défaut, sauvegarde et rollback systématiques.`r`nZéro trace : aucun fichier laissé sans demande explicite."
        [void][System.Windows.Forms.MessageBox]::Show($msg, 'À propos', 'OK', 'Information')
    })

    # Ouvrir : fichier TEMPORAIRE, supprimé à la fermeture de l'application
    $script:btnRep.Add_Click({
        if (-not $script:state.Results) { return }
        try {
            $html = Export-OTHReport -Results $script:state.Results -BasePath (New-OTHTempPath 'rapport') -Mode $script:state.Mode
            Start-Process -FilePath $html
        } catch { Out "ERREUR : $($_.Exception.Message)" }
    })
    # Enregistrer : seul moyen de conserver un rapport (choix explicite de l'emplacement)
    $script:btnSav.Add_Click({
        if (-not $script:state.Results) { return }
        $dlg = New-Object System.Windows.Forms.SaveFileDialog
        $isInv = ($script:state.Key -eq 'sys-inventory' -and $script:OTH.LastInventory)
        if ($isInv) { $dlg.Filter = 'Inventaire machine pour WerbExploitation (*.json)|*.json|Rapport HTML (*.html)|*.html'; $dlg.FileName = "{0}_{1}.json" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd-HHmmss') }
        else { $dlg.Filter = 'Rapport HTML (*.html)|*.html'; $dlg.FileName = "rapport-{0}-{1}.html" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd-HHmm') }
        if ($dlg.ShowDialog() -eq 'OK') {
            if ($isInv -and $dlg.FilterIndex -eq 1) { try { $ip = Export-OTHInventoryJson -Report $script:OTH.LastInventory -Path $dlg.FileName; Out "Inventaire enregistré : $ip (à importer dans WerbExploitation : Inventaires de machines)" } catch { Out "ERREUR : $($_.Exception.Message)" }; return }
            try { $p = Export-OTHReport -Results $script:state.Results -BasePath ($dlg.FileName -replace '\.html$', '') -Mode $script:state.Mode; Out "Rapport enregistré : $p (+ .json, .csv)" }
            catch { Out "ERREUR : $($_.Exception.Message)" }
        }
    })

    $script:btnRun.Add_Click({
        $act = $script:tree.SelectedNode.Tag
        if ($act.Kind -ne 'action') { return }
        $script:form.Cursor = 'WaitCursor'; [System.Windows.Forms.Application]::DoEvents()
        try {
            $script:OTH.DryRun = $script:chkDry.Checked
            $script:OTH.TrustMode = $(if ($script:settings.Trust -eq 'strict') { 'strict' } else { 'soft' })
            $live = $act.Apply -and -not $script:OTH.DryRun
            if ($live -and -not (Test-OTHAdmin) -and $act.Key -ne 'purge') { throw 'Droits administrateur requis (ou cochez Simulation).' }
            switch ($act.Key) {
                'tests'    { Out ("AUTO-TESTS`r`n" + (Format-OTHTestResults (Invoke-OTHSelfTests))); return }
                'rollback' {
                    if ($live -and [System.Windows.Forms.MessageBox]::Show('Restaurer la dernière session ?', 'Confirmation', 'YesNo', 'Warning') -ne 'Yes') { return }
                    $res = @(Invoke-OTHRollback 'last')
                }
                'purge'    {
                    if ($live -and [System.Windows.Forms.MessageBox]::Show("Supprimer journaux, états de rollback et rapports locaux ?`nLe rollback ne sera plus possible.", 'Confirmation', 'YesNo', 'Warning') -ne 'Yes') { return }
                    $res = @(Clear-OTHTraces)
                }
                { $_ -like 'sys-*' } { $res = @(Invoke-OTHAuditTool -Key $act.Key.Substring(4)) }
                { $_ -like 'net-*' } {
                    $nk = $act.Key.Substring(4)
                    $np = @{}; foreach ($k in $script:NetParamLabel.Keys) { $np[$k] = Get-Val $script:NetParamLabel[$k] }
                    [void](Test-OTHNetParams $nk $np)      # valider AVANT toute confirmation ou émission de trafic
                    if ($live -and [System.Windows.Forms.MessageBox]::Show("Appliquer « $($act.Name) » sur cette machine ?`nUne sauvegarde permet le rollback (sauf vidage de cache).", 'Confirmation', 'YesNo', 'Warning') -ne 'Yes') { return }
                    $res = @(Invoke-OTHNetTool -Key $nk -Params $np -Apply:$act.Apply)
                }
                default {
                    $cfg = Get-GuiCfg $act
                    Test-OTHConfig $cfg
                    if ($live) {
                        $pre = @(Invoke-OTHRun -Cfg $cfg | Where-Object { $_.Status -eq 'NonCompliant' }).Count
                        if ([System.Windows.Forms.MessageBox]::Show("$pre modification(s) seront appliquées sur cette machine.`nUne sauvegarde permet le rollback.`n`nContinuer ?", 'Confirmation', 'YesNo', 'Warning') -ne 'Yes') { return }
                    }
                    $res = @(Invoke-OTHRun -Cfg $cfg -Apply:$act.Apply)
                }
            }
            $script:state.Results = $res; $script:state.Mode = $act.Name; $script:state.Key = $act.Key
            $script:btnRep.Enabled = ($act.Key -ne 'purge'); $script:btnSav.Enabled = ($act.Key -ne 'purge')
            Out ("$($act.Name)`r`n" + (Format-OTHResultsText $res))
        } catch { Out "ERREUR : $($_.Exception.Message)" }
        finally { $script:form.Cursor = 'Default'; $script:OTH.DryRun = $false }
    })

    $script:form.Add_FormClosed({ if ($script:explainWin -and -not $script:explainWin.Form.IsDisposed) { $script:explainWin.Form.Dispose() }; if ($script:guideWin -and -not $script:guideWin.Form.IsDisposed) { $script:guideWin.Form.Dispose() }; Remove-OTHTemp })
    $script:tree.SelectedNode = $firstAction
    Show-Context
    Out "$($script:OTH.Product) $($script:OTH.Version) - $($script:OTH.Author)`r`nSimulation activée par défaut. Décochez-la pour appliquer réellement.`r`nAucun fichier n'est écrit sans votre demande (ouvrir un rapport = fichier temporaire supprimé à la fermeture)."
    [void]$script:form.ShowDialog()
}

#endregion
# ------------------------------ Point d'entrée ------------------------------
# -WhatIf = simulation OT-Harden (drapeau DryRun). On l'empêche de se propager aux cmdlets internes
# (journal, rapport, Get-FileHash...) : seules les modifications du système sont court-circuitées par le moteur.
$dryRun = [bool]$WhatIfPreference
$WhatIfPreference = $false
Initialize-OTH -Root $PSScriptRoot -DataDir $DataDir
$script:OTH.DryRun = $dryRun

if ($Mode -ne 'Gui') { Show-OTHBanner }

if ($Mode -eq 'SelfTest') {
    $res = Invoke-OTHSelfTests
    Write-Host (Format-OTHTestResults $res)
    $fail = @($res | Where-Object Statut -eq 'ECHEC').Count
    Write-Host ("Résumé : {0} OK / {1} ÉCHEC / {2} IGNORÉ" -f @($res | Where-Object Statut -eq 'OK').Count, $fail, @($res | Where-Object Statut -eq 'SKIP').Count) -ForegroundColor $(if ($fail) { 'Red' } else { 'Green' })
    exit $fail
}

if ($Mode -eq 'Guide') {
    # Guides du novice : lecture seule. -Mode Guide (liste) ou -Mode Guide -GuideName <nom>
    if ($GuideName) { Write-Host (Get-OTHGuideText $GuideName) }
    else { Write-Host 'Guides disponibles (-Mode Guide -GuideName <nom>) :'; Get-OTHGuideList | ForEach-Object { Write-Host ('  {0,-28} {1}' -f $_.Name, $_.Title) } }
    exit 0
}

$exitCode = 0
try {
    if ($TrustMode) { $script:OTH.TrustMode = $TrustMode }
    if ($TrustCert) { [void](Add-OTHSessionTrust $TrustCert) }      # confiance de SESSION seulement (rien n'est écrit)
    if ($Mode -eq 'Gui') { Start-OTHGui -ConfigFile $ConfigFile; return }

    if ($Mode -eq 'Rollback') {
        if (-not $script:OTH.DryRun -and -not (Test-OTHAdmin)) { throw 'Droits administrateur requis.' }
        $results = @(Invoke-OTHRollback -SessionId $Session)
    } elseif ($Mode -eq 'Sys') {
        # Diagnostic système (lecture seule) : -SysTool list | update | startup ; -Explain affiche ce que fait l'outil sans l'exécuter
        if (-not $SysTool -or $SysTool -eq 'list') {
            Write-Host 'Diagnostics système (-SysTool <clé>) :'
            foreach ($t in (Get-OTHAuditTools)) { Write-Host ('  {0,-9} {1}' -f $t.Key, $t.Name) }
            return
        }
        $stl = Get-OTHAuditTool $SysTool
        if (-not $stl) { throw "Diagnostic inconnu : $SysTool (voir -SysTool list)" }
        if ($Explain) { Write-OTHExplainConsole (Get-OTHActionExplain -Act @{ Key = 'sys-' + $SysTool; Name = $stl.Name; Desc = $stl.Desc; Apply = $false }); return }
        if ($SysTool -eq 'inventory') { $script:OTH.InventoryOpts = @{ IncludeAppx = [bool]$InventoryAppx; NoNetwork = [bool]$InventoryNoNetwork; NoAccounts = [bool]$InventoryNoAccounts; NoHardening = [bool]$InventoryNoHardening } }
        $results = @(Invoke-OTHAuditTool -Key $SysTool)
        if ($SysTool -eq 'inventory' -and $InventoryPath) { $invFile = Export-OTHInventoryJson -Report $script:OTH.LastInventory -Path $InventoryPath; Write-Host "Inventaire enregistré : $invFile" -ForegroundColor Green }
    } elseif ($Mode -eq 'Sig') {
        # Signature et confiance : vérification partout ; signature/création de certificat sur poste d'ingénierie (-Execute)
        if (-not $SigTool -or $SigTool -eq 'list') {
            Write-Host 'Outils de signature (-SigTool <clé>) :'
            foreach ($t in (Get-OTHSigTools)) { Write-Host ('  {0,-10} {1,-38} [{2}]' -f $t.Key, $t.Name, $(if ($t.Mutating) { 'ÉCRIT (-Execute)' } else { 'lecture seule' })) }
            return
        }
        $stool = Get-OTHSigTool $SigTool
        if (-not $stool) { throw "Outil de signature inconnu : $SigTool (voir -SigTool list)" }
        $sp = @{ Path = $SignPath; Thumbprint = $Thumbprint; Pfx = $PfxPath; Name = $CertName; Purpose = $CertPurpose; Algo = $CertAlgo; Hash = $CertHash; Padding = $CertPadding; Days = $CertDays; Org = $CertOrg; Country = $CertCountry; San = $CertSan }
        $so = Test-OTHSignParams $SigTool $sp
        $doApply = [bool]($Execute -and $stool.Mutating)
        $pw = $null
        if ($stool.NeedsSecret -and $so.Pfx -and -not $script:OTH.DryRun -and ($SigTool -eq 'certinfo' -or $doApply)) {
            $pw = Read-OTHSecret $(if ($SigTool -in 'newcert', 'gencert') { 'Mot de passe du nouveau PFX (12 caractères minimum)' } else { 'Mot de passe du PFX' }) -Confirm:($SigTool -in 'newcert', 'gencert')
        }
        if ($doApply -and $SigTool -eq 'sign' -and -not $script:OTH.DryRun -and -not $Force -and (Read-Host "Signer '$($so.Path)'. Poste d'ingénierie uniquement. Tapez OUI pour continuer") -ne 'OUI') { Write-Host 'Annulé.'; return }
        $results = @(Invoke-OTHSignTool -Key $SigTool -Params $sp -Password $pw -Apply:$doApply)
    } elseif ($Mode -eq 'Net') {
        # Outils réseau : lecture seule par défaut ; une action modifiante exige -Execute (+ confirmation ou -Force)
        if (-not $NetTool -or $NetTool -eq 'list') {
            Write-Host 'Outils réseau (-NetTool <clé>) :'
            foreach ($t in (Get-OTHNetTools)) {
                $kind = if ($t.Mutating) { 'MODIFIE (-Execute)' } elseif ($t.Active) { 'émet du trafic' } else { 'lecture seule' }
                Write-Host ('  {0,-9} {1,-34} [{2}]  params : {3}' -f $t.Key, $t.Name, $kind, ((@($t.Req) + @($t.Opt)) -join ', '))
            }
            return
        }
        $np = @{ Target = $Target; Port = $Port; DnsServer = $NameServer; Iface = $Interface; Count = $PingCount; Ip = $IpAddress; Prefix = $PrefixLength; Gateway = $Gateway; Links = $Links; Exe = $ExePath; ExeName = $EntryName; ExeArgs = $ExeArgs; FwProfile = $FwProfile; FwState = $FwState; FwIn = $FwIn; FwOut = $FwOut; RuleName = $RuleName; RuleDir = $RuleDir; RuleAction = $RuleAction; RuleProto = $RuleProto; RulePorts = $RulePorts; RuleAddr = $RuleAddr; RuleEnable = $RuleEnable }
        $tool = Get-OTHNetTool $NetTool
        if (-not $tool) { throw "Outil réseau inconnu : $NetTool (voir -NetTool list)" }
        [void](Test-OTHNetParams $NetTool $np)
        if ($Explain) { Write-OTHExplainConsole (Get-OTHActionExplain -Act @{ Key = 'net-' + $NetTool; Name = $tool.Name; Desc = $tool.Desc; Apply = [bool]$tool.Mutating } -Params $np); return }
        $doApply = [bool]($Execute -and $tool.Mutating)
        if ($doApply -and -not $script:OTH.DryRun) {
            if (-not (Test-OTHAdmin)) { throw 'Droits administrateur requis pour appliquer (ou utilisez -WhatIf).' }
            if (-not $Force -and (Read-Host "Appliquer '$($tool.Name)' sur cette machine. Tapez OUI pour continuer") -ne 'OUI') { Write-Host 'Annulé.'; return }
        }
        $results = @(Invoke-OTHNetTool -Key $NetTool -Params $np -Apply:$doApply)
    } elseif ($Mode -eq 'Purge') {
        if (-not $script:OTH.DryRun -and -not $Force -and (Read-Host 'Supprimer journaux, états de rollback et rapports locaux ? Le rollback ne sera plus possible. Tapez OUI') -ne 'OUI') { Write-Host 'Annulé.'; return }
        $results = @(Clear-OTHTraces)
    } else {
        $cfg = @{}
        if ($ConfigFile) { $cfg = Import-OTHConfigFile $ConfigFile }
        if ($Dns)           { $cfg.Dns = Split-OTHList $Dns }
        if ($NtpServer)     { $cfg.NtpServers = Split-OTHList $NtpServer }
        if ($UpdateMode)    { $cfg.UpdateMode = $UpdateMode }
        if ($UpdateServer)  { $cfg.UpdateServer = $UpdateServer }
        if ($PolicyProfile) { $cfg.PolicyProfile = $PolicyProfile }
        $cfg.PolicyPath = $PolicyPath; $cfg.AllowUnsigned = [bool]$AllowUnsigned
        Test-OTHConfig $cfg

        $apply = ($Mode -eq 'Apply')
        if ($apply -and -not $script:OTH.DryRun) {
            if (-not (Test-OTHAdmin)) { throw 'Droits administrateur requis pour appliquer (ou utilisez -WhatIf).' }
            $pending = @(Invoke-OTHRun -Cfg $cfg | Where-Object { $_.Status -eq 'NonCompliant' }).Count
            Write-Host "$pending modification(s) à appliquer. Session de rollback : $($script:OTH.SessionId)" -ForegroundColor Yellow
            if (-not $Force -and (Read-Host 'Tapez OUI pour continuer') -ne 'OUI') { Write-Host 'Annulé.'; return }
        }
        $results = @(Invoke-OTHRun -Cfg $cfg -Apply:$apply)
    }
    Write-Host (Format-OTHResultsText $results)
    # ZERO TRACE : un rapport n'est écrit sur disque que sur demande explicite (-ReportPath)
    if ($ReportPath -and $Mode -ne 'Purge') {
        $rep = Export-OTHReport -Results $results -BasePath ($ReportPath -replace '\.(html|json|csv)$', '') -Mode $Mode
        Write-Host "`nRapport : $rep (+ .json, .csv)" -ForegroundColor Cyan
    } elseif ($Mode -ne 'Purge') {
        Write-Host "`n(Aucun fichier rapport écrit. Utilisez -ReportPath <chemin> pour en conserver un.)" -ForegroundColor DarkGray
    }
    $errors = @($results | Where-Object Status -eq 'Error').Count
    Write-OTHLog INFO "Terminé (mode $Mode, $errors erreur(s))"
    if ($errors) { $exitCode = 2 }
} catch {
    Write-OTHLog ERROR $_.Exception.Message
    Write-Host "ERREUR : $($_.Exception.Message)" -ForegroundColor Red
    $exitCode = 1
} finally {
    Remove-OTHTemp
}
exit $exitCode

# SIG # Begin signature block
# MIIHMAYJKoZIhvcNAQcCoIIHITCCBx0CAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBSFn6aeNMmTv4z
# K+e/bXS/z/rbGIymTFawYnk6h+ccUKCCBBowggQWMIICfqADAgECAggu82AR12MU
# 5DANBgkqhkiG9w0BAQsFADAuMSwwKgYDVQQDEyNXZXJiT1RIYXJkZW4gLSBXZXJi
# SGF0IFdlcmJPVEhhcmRlbjAeFw0yNjEyMTIwNTU0MjRaFw0yOTA5MDYwNTU5MjRa
# MC4xLDAqBgNVBAMTI1dlcmJPVEhhcmRlbiAtIFdlcmJIYXQgV2VyYk9USGFyZGVu
# MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEAuumYGR4B9y6CS2U5KEoF
# 19wFnRC5sPebbvCvfVsfFbyi0huTzVvQSxSVtVKrK56NmvZJ/tgtFRzrLa7cK2bY
# lO5QDKcFKndfKrPZb1b6xz7YT4pMqZc+243ECnn+thAKqYbz+01jKFr9bR2f+mtA
# oLPQGjB/DM5o1QWIa4vnUc9VTmLrTmLCaER8GJj6+wHhiJwxOFORno57X23DqFiZ
# tJUysAL9dYzPfYi9kA4NYdwv37vNNQSktqzLHcNAqt7wDnDyXXcygAkyidYm8uih
# FkN+0lcoDmbtnwX1zGUXRyJSGF9py4yyXZmXLNFhEUJZAf92XRMb/+niIYoPVMyX
# fpCo2AL2twRsFZf0t0eApvf86EhMn3cUimkUfX/SnjSBWHr0X0O0oTOgQQrKGWMv
# IStvALWhpZelNE/Qi0/lLClAGy9Jp2v24lE3Fts3lImOlkW8xTlKqqRhXNKfeYgc
# 5yYt0s+ldrvkvmdE9VJOt5miPV524om9H6xo00JkTVUhAgMBAAGjODA2MAwGA1Ud
# EwEB/wQCMAAwDgYDVR0PAQH/BAQDAgeAMBYGA1UdJQEB/wQMMAoGCCsGAQUFBwMD
# MA0GCSqGSIb3DQEBCwUAA4IBgQA7t5GqnDy1I3dIbdXY0+C74zQA8yYTsHQZOgAK
# p02Y+ZEYEQKZ2HpwnUoFgv6ev3QXhqApi1Gc/O8yuN2EIDNpKJpFaM9kz3KqQD24
# 6t24Yrxeukg6r26kg5YUU5SX7mrvbTBPsVlgQd7QKA3BEzlVYOS4a8CovArJYH0x
# /n+J6M9lanqovEByGk4HNNNH5uvZA8EO6ilrHoM181EcNyqB4oyNgK2zUnk1/O7/
# MVu1rKoSZBGdJ5Lp0bpjoc6VpfOaV6F0tuq4+YzAen9u+ahfwwlumy412pOulGT1
# Hu8oUNdKoshrrfzAXv0JQw0f+3TYsisYH2Quco4A7+VBSDNP4H/aLVfWQZMyeVfv
# 8IIwRt/9VVLvSebT7ahl/uezQAiRrt9+9DcL6lCSrNm5UodI+BDTGZY9pnzMaTdK
# TJAyOveDuQDva6Ndiw3dtktOoR15wMD2F2l/0S2KVVMFHhyM2jlSDz0eo+GeE8t3
# f/TRgthuDLdhXZ/hf2v1jbQoN24xggJsMIICaAIBATA6MC4xLDAqBgNVBAMTI1dl
# cmJPVEhhcmRlbiAtIFdlcmJIYXQgV2VyYk9USGFyZGVuAggu82AR12MU5DANBglg
# hkgBZQMEAgEFAKCBhDAYBgorBgEEAYI3AgEMMQowCKACgAChAoAAMBkGCSqGSIb3
# DQEJAzEMBgorBgEEAYI3AgEEMBwGCisGAQQBgjcCAQsxDjAMBgorBgEEAYI3AgEV
# MC8GCSqGSIb3DQEJBDEiBCBXePkpKlR4dNga2nz6Es3hJp3BjcOqlZ2Tgczr8XaF
# CjANBgkqhkiG9w0BAQEFAASCAYBpMmrCb7dGno7kCyT92mCp4aKzyRjcdUdYFTEJ
# GyTOTZGyf23N7XGiPRftTHbsfBDQQxJE36Cx4lmXR4EF4i+m0azadigYnAOh2SWQ
# oqD2gi4yOGssprwu7+ao07TvMb30xg3Ky8h5jOv72rMQTrLWCr671CwpRY0I5zUR
# 6yXiJSaVPInnzBge3JY7sIbZFazu/xWZEfJlqrTp+6XNORYEh/EbSjAiQLxG0RQA
# blB/H+X7Y69VYGmfjPRtjEG80xRLPxd3XUCe7WNQe/WznmmCk51BYXj5HeQtvvQf
# s6G5UP87jNjWbcPfxozgsiZvZtnwUSKswGZPoYRbwxtQ+TR5lJ4Nrl+7ReXLIzrr
# vgxnNoKTTjaYJ+N990wuUENsWZY1+7+aWRT6ms4F0keEmqocbPthzAcMr3iwBeGQ
# drFJHPn3WYZbyPfcPOsKTCPwMIV6vLnacDqcLuqlvkN/Eux9omzSmvh3etcAgtd7
# tV55qKRtdfw6u0X8bGOuIJTSJto=
# SIG # End signature block
