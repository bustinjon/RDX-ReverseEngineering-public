## Build USB Helper APK — combines usb-helper/source/ + src/ (helper takes precedence on dupes)
## Package: com.rdx.fullscreen.usbhelper
## Usage: .\scripts\Build-RdxUsbHelper.ps1 [-Version "v6h"]
## Hackura Builder (per-owner) may override the car-derived inputs and the signing key. All of these are OPTIONAL;
## when none are passed the build is byte-for-byte the existing one (car-bundle builds are unaffected).
param(
    [string]$Version,
    [string]$CredsFile = '',       # a prebuilt platform.creds (from the owner's car) instead of the decompiled source
    [string]$NativeLibPath = '',   # the owner's libautoreceiver_jni.so instead of the pinned evidence copy (hash check skipped)
    [string]$Keystore = '',        # a per-owner signing keystore (PKCS12) instead of the shared development key
    [string]$KeystorePass = '',
    [string]$KeyAlias = '',
    [string]$KeyDname = '',
    [string]$OutApk = ''           # if set, the signed APK is also copied here
)

$ErrorActionPreference = 'Stop'
$exe = if ($IsLinux -or $IsMacOS) { '' } else { '.exe' }
$project = (Resolve-Path './analysis/parallel-aa-receiver').Path
$javaHome = if ($env:JAVA_HOME) { $env:JAVA_HOME } else { 'C:/Program Files/Eclipse Adoptium/jdk-17.0.20.101-hotspot' }
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { 'C:/Program Files (x86)/Android/android-sdk' }
$tools = "$sdk/build-tools/32.0.0"
$android = "$sdk/platforms/android-33/android.jar"

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$buildDir = "$project/usb-helper/build/$timestamp"
foreach ($part in "$buildDir/classes", "$buildDir/dex", "$project/libs/armeabi-v7a",
         "$project/assets/private-test-material", "$project/signing") {
    [IO.Directory]::CreateDirectory($part) | Out-Null
}

function Check-Exit([string]$operation) {
    if ($LASTEXITCODE -ne 0) { throw "$operation failed (exit $LASTEXITCODE)" }
}

Write-Host "=== USB Helper Build ===" -ForegroundColor Cyan

# --- Credentials (same as receiver build) ---
$credsAsset = "$project/assets/private-test-material/platform.creds"
if ($CredsFile) {
    # Per-owner build: use the platform.creds the Hackura Builder already packed from the owner's car.
    if (-not (Test-Path -LiteralPath $CredsFile)) { throw "CredsFile not found: $CredsFile" }
    Copy-Item -LiteralPath $CredsFile -Destination $credsAsset -Force
    Write-Host "  Credentials supplied (per-owner platform.creds)" -ForegroundColor Green
} else {
    $source = './decompiled/AndroidAuto-current/sources/com/honda/androidauto/projection/sink/common/PlatformCertKeysImpl.java'
    $text = Get-Content -LiteralPath $source -Raw
    $creds = @(foreach ($field in 'ROOT_CERTIFICATE', 'CLIENT_CERTIFICATE', 'PRIVATE_KEY') {
        $match = [regex]::Match($text, '\b' + $field + '\s*=\s*new String\(Base64.decode\("([^"\r\n]+)"\s*,\s*0\)\)')
        if (-not $match.Success) { throw "Credential field $field not found" }
        $encoded = $match.Groups[1].Value.Replace('\n', "`n").Replace('\r', "`r")
        , [Convert]::FromBase64String($encoded)
    })
    $asset = [IO.File]::Create($credsAsset)
    try {
        foreach ($cred in $creds) {
            $length = [BitConverter]::GetBytes([int]$cred.Length)
            [Array]::Reverse($length)
            $asset.Write($length, 0, 4)
            $asset.Write($cred, 0, $cred.Length)
        }
    } finally { $asset.Dispose() }
    Write-Host "  Credentials packed" -ForegroundColor Green
}

# --- Native library ---
if ($NativeLibPath) {
    # Per-owner build: the library pulled from the owner's own car (its hash differs from the pinned evidence copy).
    if (-not (Test-Path -LiteralPath $NativeLibPath)) { throw "NativeLibPath not found: $NativeLibPath" }
    $native = $NativeLibPath
    $nativeHash = (Get-FileHash -LiteralPath $native).Hash
    Write-Host "  Native lib supplied (per-owner)" -ForegroundColor Green
} else {
    $native = "$project/evidence/device/libautoreceiver_jni.so"
    $nativeHash = (Get-FileHash -LiteralPath $native).Hash
    if ($nativeHash -ne '031797DD4B0AECCA007A3AD7AF31C365BA3D47BEBDA8C94BFF13C5289F464C50') {
        throw "Unexpected native library hash: $nativeHash"
    }
    Write-Host "  Native lib copied" -ForegroundColor Green
}
Copy-Item -LiteralPath $native -Destination "$project/libs/armeabi-v7a/libautoreceiver_jni.so" -Force

# --- Gather sources: usb-helper/source/ takes precedence over src/ ---
$helperSources = @(Get-ChildItem "$project/usb-helper/source" -Recurse -Filter '*.java' |
    ForEach-Object { $_.FullName })
$helperNames = @(Get-ChildItem "$project/usb-helper/source" -Recurse -Filter '*.java' |
    ForEach-Object { $_.Name })
$sharedSources = @(Get-ChildItem "$project/src" -Recurse -Filter '*.java' |
    Where-Object { $helperNames -notcontains $_.Name } |
    ForEach-Object { $_.FullName })
$allSources = $helperSources + $sharedSources
$sourceHashes = @($allSources | ForEach-Object { Get-FileHash -LiteralPath $_ -Algorithm SHA256 })
Write-Host "  Sources: $($helperSources.Count) helper + $($sharedSources.Count) shared = $($allSources.Count) total" -ForegroundColor Green

# --- Compile ---
& "$javaHome/bin/javac$exe" -encoding UTF-8 -source 7 -target 7 `
    -bootclasspath $android -d "$buildDir/classes" @allSources *> "$buildDir/javac.log"
Check-Exit 'javac'
Write-Host "  Compiled" -ForegroundColor Green

# --- DEX ---
& "$javaHome/bin/jar$exe" cf "$buildDir/classes.jar" -C "$buildDir/classes" .
Check-Exit 'jar'
& "$javaHome/bin/java$exe" -cp "$tools/lib/d8.jar" com.android.tools.r8.D8 `
    --min-api 21 --lib $android --output "$buildDir/dex" "$buildDir/classes.jar" *> "$buildDir/d8.log"
Check-Exit 'D8'
Write-Host "  DEXed" -ForegroundColor Green

# --- Package (uses usb-helper manifest + resources) ---
& "$tools/aapt$exe" package -f `
    -M "$project/usb-helper/AndroidManifest.xml" `
    -I $android `
    -S "$project/usb-helper/res" `
    -A "$project/assets" `
    -F "$buildDir/base.apk" *> "$buildDir/aapt.log"
Check-Exit 'aapt'

# --- Assemble APK ---
Add-Type -AssemblyName System.IO.Compression.FileSystem
$unsigned = "$buildDir/unsigned.apk"
Copy-Item -LiteralPath "$buildDir/base.apk" -Destination $unsigned
$zip = [IO.Compression.ZipFile]::Open($unsigned, [IO.Compression.ZipArchiveMode]::Update)
try {
    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
        $zip, "$buildDir/dex/classes.dex", 'classes.dex',
        [IO.Compression.CompressionLevel]::Optimal) | Out-Null
    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
        $zip, "$project/libs/armeabi-v7a/libautoreceiver_jni.so",
        'lib/armeabi-v7a/libautoreceiver_jni.so',
        [IO.Compression.CompressionLevel]::Optimal) | Out-Null
} finally { $zip.Dispose() }

# --- Align ---
$aligned = "$buildDir/aligned.apk"
& "$tools/zipalign$exe" -f 4 $unsigned $aligned *> "$buildDir/zipalign.log"
Check-Exit 'zipalign'

# --- Sign ---
# Per-owner build: a local key made on the owner's laptop; otherwise the shared development key.
# Note: PowerShell variable names are case-insensitive, so the local must NOT be named $keystore (it would alias the
# $Keystore parameter and flip the per-owner checks below). $ksFile is a distinct name.
$ksFile = if ($Keystore) { $Keystore } else { "$project/signing/rdx-parallel-development.p12" }
$password = if ($Keystore) { $KeystorePass } else { $env:RDX_SIGNING_PASSWORD }
$alias = if ($Keystore) { $KeyAlias } else { $env:RDX_SIGNING_PASSWORD }
$dname = if ($KeyDname) { $KeyDname } else { 'CN=RDX Parallel Receiver DEVELOPMENT ONLY, OU=Local research, O=RDX Test' }
if (-not (Test-Path -LiteralPath $ksFile)) {
    & "$javaHome/bin/keytool$exe" -genkeypair -alias $alias `
        -keyalg RSA -keysize 2048 -validity 3650 -storetype PKCS12 `
        -keystore $ksFile -storepass $password -keypass $password `
        -dname $dname `
        *> "$buildDir/keytool.log"
    Check-Exit 'keytool'
}

$apkName = if ($Version) { "rdx-usb-helper-$Version.apk" } else {
    "rdx-usb-helper-0.1.0-usb-helper-development.apk"
}
$signed = "$buildDir/$apkName"
& "$javaHome/bin/java$exe" -jar "$tools/lib/apksigner.jar" sign `
    --ks $ksFile --ks-key-alias $alias `
    --ks-pass "env:RDX_SIGNING_PASSWORD" --min-sdk-version 21 `
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled false `
    --out $signed $aligned *> "$buildDir/sign.log"
Check-Exit 'apksigner sign'

# --- Verify ---
& "$javaHome/bin/java$exe" -jar "$tools/lib/apksigner.jar" verify `
    --min-sdk-version 22 --max-sdk-version 22 --verbose --print-certs $signed `
    *> "$buildDir/signature-verification.txt"
Check-Exit 'API22 signature verify'
& "$tools/zipalign$exe" -c 4 $signed *> "$buildDir/alignment-verification.txt"
Check-Exit 'signed APK alignment verify'

# --- Report ---
$apkInfo = Get-Item -LiteralPath $signed
$apkHash = (Get-FileHash -LiteralPath $signed).Hash
foreach ($inputHash in $sourceHashes) {
    if ((Get-FileHash -LiteralPath $inputHash.Path -Algorithm SHA256).Hash -ne $inputHash.Hash) {
        throw 'Java input changed during build; candidate provenance rejected'
    }
}
[ordered]@{
    harness = 'usb-helper'
    version = '0.1.0-usb-helper'
    versionCode = '1'
    candidateLabel = $Version
    utc = [DateTime]::UtcNow.ToString('o')
    apk = $signed
    sha256 = $apkHash
    build = $buildDir
    minSdk = 21
    targetSdk = 22
    signatureVerifiedAPI22 = $true
    alignmentVerified = $true
    staticAudit = 'PENDING'
    sourceHashes = $sourceHashes
    manifestSHA256 = (Get-FileHash -LiteralPath "$project/usb-helper/AndroidManifest.xml").Hash
    nativeSHA256 = $nativeHash
    provenanceScope = 'Recorded Java inputs, manifest and native library; not a complete reproducible-build audit'
} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath "$buildDir/build-report.json" -Encoding utf8
"$buildDir" | Set-Content "$project/usb-helper/latest-build.txt"
if ($OutApk) {
    $outDir = Split-Path -Parent $OutApk
    if ($outDir -and -not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
    Copy-Item -LiteralPath $signed -Destination $OutApk -Force
    Write-Host "  Copied signed APK to $OutApk"
}

Write-Host "`n=== BUILD COMPLETE ===" -ForegroundColor Green
Write-Host "  APK: $signed"
Write-Host "  Size: $($apkInfo.Length) bytes"
Write-Host "  SHA256: $apkHash"
Write-Host "  Sources: $($allSources.Count) Java files"
Write-Host "  latest-build.txt updated"
