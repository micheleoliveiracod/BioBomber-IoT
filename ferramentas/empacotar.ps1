# ferramentas/empacotar.ps1: gera o BioBomber.exe para Windows, que abre sem instalar o LÖVE.
#
# Como funciona: o LÖVE aceita um jogo "fundido" (fused). Junta-se o love.exe com um .love
# (um .zip com os arquivos do jogo) num arquivo só, e ele abre o jogo direto.
# As DLLs do LÖVE precisam ir junto, na mesma pasta, e também a licença do LÖVE (zlib).
#
# Uso:  .\empacotar.bat            (procura o LÖVE em C:\Program Files\LOVE)
#       .\empacotar.bat "D:\LOVE"  (outro lugar)
# Resultado: dist\BioBomber\ (pasta para rodar) e dist\BioBomber-windows.zip (para enviar).

param([string]$Love = "C:\Program Files\LOVE")

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$raiz = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $raiz "dist"
$pasta = Join-Path $dist "BioBomber"
$loveExe = Join-Path $Love "love.exe"

if (-not (Test-Path $loveExe)) {
    throw "Não achei o love.exe em '$Love'. Instale o LÖVE 11.5 ou passe o caminho: .\empacotar.bat ""C:\caminho\LOVE"""
}

if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
New-Item -ItemType Directory -Force $pasta | Out-Null

# 1) O .love: um zip com o que o jogo precisa para rodar.
#    Os caminhos dentro do zip precisam usar "/" (o LÖVE não entende "\"), por isso o zip é
#    montado entrada por entrada em vez de usar o Compress-Archive.
$itens = @("conf.lua", "main.lua", "jogo", "niveis", "testes")
$arquivoLove = Join-Path $dist "BioBomber.love"
$zip = [System.IO.Compression.ZipFile]::Open($arquivoLove, "Create")
try {
    foreach ($item in $itens) {
        $origem = Join-Path $raiz $item
        $arquivos = if (Test-Path $origem -PathType Container) { Get-ChildItem $origem -Recurse -File } else { Get-Item $origem }
        foreach ($f in $arquivos) {
            $nome = $f.FullName.Substring($raiz.Length + 1).Replace("\", "/")
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $nome) | Out-Null
        }
    }
} finally {
    $zip.Dispose()
}

# 2) love.exe + BioBomber.love = BioBomber.exe
$exe = Join-Path $pasta "BioBomber.exe"
$saida = [System.IO.File]::Create($exe)
try {
    foreach ($parte in @($loveExe, $arquivoLove)) {
        $bytes = [System.IO.File]::ReadAllBytes($parte)
        $saida.Write($bytes, 0, $bytes.Length)
    }
} finally {
    $saida.Dispose()
}

# 3) DLLs e licença do LÖVE
Copy-Item (Join-Path $Love "*.dll") $pasta
Copy-Item (Join-Path $Love "license.txt") (Join-Path $pasta "LOVE-license.txt")
Copy-Item (Join-Path $raiz "LICENSE") (Join-Path $pasta "LICENSE.txt")

# 4) Zip da pasta, para mandar por e-mail ou pendrive
Remove-Item $arquivoLove
[System.IO.Compression.ZipFile]::CreateFromDirectory($pasta, (Join-Path $dist "BioBomber-windows.zip"))

$tamanho = [math]::Round((Get-Item (Join-Path $dist "BioBomber-windows.zip")).Length / 1MB, 1)
Write-Host "Pronto: dist\BioBomber\BioBomber.exe  (zip para enviar: dist\BioBomber-windows.zip, $tamanho MB)"
