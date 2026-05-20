# =============================================================
#  FAILU KARTOTAJS v1.0
#  Parvieto failus no C: uz D: pec to veida (tipa)
# =============================================================

$VERSION = "1.0"

# --- Failu tipu karte ---
$TIPI = [ordered]@{
    "Bildes"     = @(".jpg",".jpeg",".png",".gif",".bmp",".tiff",".tif",".webp",".svg",".ico",".raw",".heic",".cr2",".nef",".arw")
    "Video"      = @(".mp4",".avi",".mkv",".mov",".wmv",".flv",".webm",".m4v",".mpg",".mpeg",".ts",".vob")
    "Muzika"     = @(".mp3",".wav",".flac",".aac",".ogg",".wma",".m4a",".opus",".aiff")
    "Dokumenti"  = @(".pdf",".doc",".docx",".txt",".rtf",".xls",".xlsx",".ppt",".pptx",".odt",".ods",".odp",".csv",".md")
    "Arhivi"     = @(".zip",".rar",".7z",".tar",".gz",".bz2",".xz",".iso")
    "Programmas" = @(".exe",".msi",".bat",".cmd",".ps1",".vbs")
    "Citi"       = @()
}

# --- Paligfunkcijas ---

function Atrast-Kategoriju($paplasina) {
    foreach ($kat in $TIPI.Keys) {
        if ($kat -eq "Citi") { continue }
        if ($TIPI[$kat] -contains $paplasina.ToLower()) {
            return $kat
        }
    }
    return "Citi"
}

function Formatot-Izmers($baiti) {
    if ($baiti -ge 1GB) { return ("{0:F1} GB" -f ($baiti / 1GB)) }
    if ($baiti -ge 1MB) { return ("{0:F1} MB" -f ($baiti / 1MB)) }
    if ($baiti -ge 1KB) { return ("{0:F1} KB" -f ($baiti / 1KB)) }
    return "$baiti B"
}

function Rakstit-Virsraksts {
    Clear-Host
    Write-Host ""
    Write-Host "  ======================================" -ForegroundColor Cyan
    Write-Host "    FAILU KARTOTAJS  v$VERSION" -ForegroundColor Cyan
    Write-Host "    Parvieto failus no C: uz D: pec tipa" -ForegroundColor Cyan
    Write-Host "  ======================================" -ForegroundColor Cyan
    Write-Host ""
}

# =============================================================
#  GALVENAIS
# =============================================================

Rakstit-Virsraksts

# --- 1. Avota mape ---
Write-Host "  [1/3] AVOTA MAPE (C: diska)" -ForegroundColor Yellow
Write-Host "  Noklusejums: C:\Users\$env:USERNAME\Downloads" -ForegroundColor DarkGray
$avots = Read-Host "  Ievadi celu (vai ENTER noklusejumam)"
if ([string]::IsNullOrWhiteSpace($avots)) {
    $avots = "C:\Users\$env:USERNAME\Downloads"
}

if (-not (Test-Path $avots)) {
    Write-Host "  KLUDAS: Mape '$avots' neeksiste!" -ForegroundColor Red
    Read-Host "  Spied ENTER lai izitu"
    exit 1
}

# --- 2. Merkta mape ---
Write-Host ""
Write-Host "  [2/3] MERKTA MAPE (D: diska)" -ForegroundColor Yellow
Write-Host "  Noklusejums: D:\Organizeti" -ForegroundColor DarkGray
$merkis = Read-Host "  Ievadi celu (vai ENTER noklusejumam)"
if ([string]::IsNullOrWhiteSpace($merkis)) {
    $merkis = "D:\Organizeti"
}

$disks = Split-Path -Qualifier $merkis
if (-not (Test-Path $disks)) {
    Write-Host "  KLUDAS: Disks '$disks' nav pieejams!" -ForegroundColor Red
    Read-Host "  Spied ENTER lai izitu"
    exit 1
}

# --- 3. Skanet failus ---
Write-Host ""
Write-Host "  [3/3] SKANESANA..." -ForegroundColor Yellow
Write-Host "  Skaneju: $avots" -ForegroundColor DarkGray

$visi_faili = Get-ChildItem -Path $avots -File -Recurse -ErrorAction SilentlyContinue

if ($visi_faili.Count -eq 0) {
    Write-Host ""
    Write-Host "  Nav atrasts neviens fails mape '$avots'." -ForegroundColor DarkYellow
    Read-Host "  Spied ENTER lai izitu"
    exit 0
}

# Grupet pec kategorijas
$grupas = @{}
$kopejais_izmers = 0

foreach ($fails in $visi_faili) {
    $kat = Atrast-Kategoriju $fails.Extension
    if (-not $grupas.ContainsKey($kat)) {
        $grupas[$kat] = [System.Collections.Generic.List[object]]::new()
    }
    $grupas[$kat].Add($fails)
    $kopejais_izmers += $fails.Length
}

# --- Priekskatijums ---
Rakstit-Virsraksts

Write-Host "  PRIEKSKATIJUMS -- ko bots parvietos:" -ForegroundColor Green
Write-Host "  ----------------------------------------" -ForegroundColor DarkGray
Write-Host ("  {0,-16} {1,6}  {2}" -f "KATEGORIJA", "FAILI", "MERKTA MAPE") -ForegroundColor White
Write-Host "  ----------------------------------------" -ForegroundColor DarkGray

foreach ($kat in $TIPI.Keys) {
    if ($grupas.ContainsKey($kat)) {
        $skaits = $grupas[$kat].Count
        $mmape  = Join-Path $merkis $kat
        Write-Host ("  {0,-16} {1,6}  {2}" -f $kat, $skaits, $mmape) -ForegroundColor Cyan
    }
}

Write-Host "  ----------------------------------------" -ForegroundColor DarkGray
Write-Host ("  {0,-16} {1,6}  {2}" -f "KOPA", $visi_faili.Count, (Formatot-Izmers $kopejais_izmers)) -ForegroundColor White
Write-Host ""
Write-Host "  Avots : $avots" -ForegroundColor DarkGray
Write-Host "  Merkis: $merkis" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  BRINAJUMS: Faili tiks PARVIETO TI (ne kopeti)!" -ForegroundColor DarkYellow
Write-Host ""

$apstiprina = Read-Host "  Turpinat? Ievadi 'j' un spied ENTER"
if ($apstiprina -notmatch '^[jJyY]') {
    Write-Host "  Atcelts. Nekas netika parvietos." -ForegroundColor DarkYellow
    Read-Host "  Spied ENTER lai izitu"
    exit 0
}

# --- Parvietosana ---
Write-Host ""
Write-Host "  PARVIETOSANA NOTIEK..." -ForegroundColor Green
Write-Host ""

$parvieto  = 0
$kludas    = 0
$parsaukti = 0
$kopsavilkums = @{}

foreach ($kat in $grupas.Keys) {
    $mmape = Join-Path $merkis $kat
    New-Item -ItemType Directory -Force -Path $mmape | Out-Null
    $kopsavilkums[$kat] = 0

    foreach ($fails in $grupas[$kat]) {
        $merkta_vieta = Join-Path $mmape $fails.Name

        # Ja eksiste -- pievieno skaitli lai neparrakstitu
        if (Test-Path $merkta_vieta) {
            $vards_bez = [System.IO.Path]::GetFileNameWithoutExtension($fails.Name)
            $plsns     = $fails.Extension
            $n = 1
            do {
                $merkta_vieta = Join-Path $mmape "${vards_bez}_${n}${plsns}"
                $n++
            } while (Test-Path $merkta_vieta)
            $parsaukti++
        }

        try {
            Move-Item -Path $fails.FullName -Destination $merkta_vieta -Force
            $parvieto++
            $kopsavilkums[$kat]++
            Write-Host "  [OK]  $($fails.Name)" -ForegroundColor DarkGreen
        }
        catch {
            $kludas++
            Write-Host "  [!]   $($fails.Name) -- $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

# --- Kopsavilkums ---
Write-Host ""
Write-Host "  ======================================" -ForegroundColor Green
Write-Host "    PABEIGTS!" -ForegroundColor Green
Write-Host "  ======================================" -ForegroundColor Green
Write-Host ""
Write-Host "  REZULTATI:" -ForegroundColor White

foreach ($kat in $kopsavilkums.Keys) {
    if ($kopsavilkums[$kat] -gt 0) {
        Write-Host ("  {0,-16} {1} faili" -f $kat, $kopsavilkums[$kat]) -ForegroundColor Cyan
    }
}

Write-Host ""
Write-Host "  Kopa parvieto : $parvieto" -ForegroundColor Green
if ($parsaukti -gt 0) {
    Write-Host "  Parsaukti     : $parsaukti (duplikati)" -ForegroundColor DarkYellow
}
if ($kludas -gt 0) {
    Write-Host "  Kludas        : $kludas" -ForegroundColor Red
}
Write-Host ""
Write-Host "  Faili atrodas: $merkis" -ForegroundColor DarkGray
Write-Host ""
Read-Host "  Spied ENTER lai aizveru"
