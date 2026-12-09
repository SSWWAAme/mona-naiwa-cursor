param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'Mona-Naiwa-Cursor-Windows.zip'
    $expected = '291f51d84dfb66bf8812acb5644d21542a84ea4c3bcfdd6a2860334d7ed060df'
    $parts = @(
        ,@('Mona-Naiwa-Cursor-Windows.zip.001','dd95e8c2d1cf54c481988a6340d95e2afa409a91910a863b8ff21482ddafe348')
        ,@('Mona-Naiwa-Cursor-Windows.zip.002','c093978521ded874911bb4cb78b2705347b0973db2f183e042f8d2d75a7e660a')
        ,@('Mona-Naiwa-Cursor-Windows.zip.003','854ceb1eb375fdc33c201b38a93c87c997146bcccbf19039dc090d6b3f096dec')
        ,@('Mona-Naiwa-Cursor-Windows.zip.004','0c85dcf965174fbc4487feb496ff4d9f8783c5529732e59db8d5335f2cd9e6ad')
        ,@('Mona-Naiwa-Cursor-Windows.zip.005','5748e05c2d37f975636be7a2054dc76a2620af66f6acda8c57ad2c4f8ebbe20f')
        ,@('Mona-Naiwa-Cursor-Windows.zip.006','1f3a9906e827bafd836974d17113cdb414140a6cab0759dfe2ca12e17efb8dea')
        ,@('Mona-Naiwa-Cursor-Windows.zip.007','e1e5e2ddcd60fd2fee4f7fde234f400bed947c15403081bb566660c4fbe6d98f')
        ,@('Mona-Naiwa-Cursor-Windows.zip.008','89bdc2c6f339aaf6ea5034cbbffe989a5c359e8a379a68c2ce9813e2c8c7cce4')
        ,@('Mona-Naiwa-Cursor-Windows.zip.009','11bdf41d09ae50b8847b41d2ccd95aadc8810843d9d214ca759f4a92cca0c868')
        ,@('Mona-Naiwa-Cursor-Windows.zip.010','b0fe9660be69c8ab0101465cffc16a9a143c0883817036e0bf2f52c311ca1eee')
        ,@('Mona-Naiwa-Cursor-Windows.zip.011','78f2dd5e57d1e0c549e450a93ecbf5c60abe0cfab7b9d3d032b50c9b54f55ce8')
        ,@('Mona-Naiwa-Cursor-Windows.zip.012','2b71ff0d45589727d1b8c214adcc29e996fe5913bd9dcc50ecfa4d9e2437f44b')
        ,@('Mona-Naiwa-Cursor-Windows.zip.013','947da7adac8515b3b3b55033c55bae0af5fa95854202666d0934c1d3e87365bc')
        ,@('Mona-Naiwa-Cursor-Windows.zip.014','40b30427f87f1a753e2aad247cdb32ddee99b79e1e469ccde8cc292682e99d65')
        ,@('Mona-Naiwa-Cursor-Windows.zip.015','32028e4fcd24d3dc0490e5e81387e75e61b75898328374de7edcfdedd9002ea3')
        ,@('Mona-Naiwa-Cursor-Windows.zip.016','c6452df14d86a6295df99d07eb7e1cab956714a43ca83838897471c483a803f2')
        ,@('Mona-Naiwa-Cursor-Windows.zip.017','3802d15cddce483f48b7a5b12392320886fe7aa72bfca1119a65f76ac2b5726e')
        ,@('Mona-Naiwa-Cursor-Windows.zip.018','1d93fb8ed27cbc5c796555f93520cd8aec1c2c56ad55d2cf138271bbcbd49de5')
        ,@('Mona-Naiwa-Cursor-Windows.zip.019','0f76a285ea9f06880301e533d7641b21032f1ee2231908d169ea54bb440f3285')
        ,@('Mona-Naiwa-Cursor-Windows.zip.020','46b44d8fdda966569e1e089f74875900397836465ca63e8377560bde905b1006')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\mona-naiwa-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/mona-naiwa-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
