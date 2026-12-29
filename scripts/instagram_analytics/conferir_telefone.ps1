# Verifica artes com telefone antes da publicação. Executar no Windows PowerShell 5.1.
[CmdletBinding()]
param([Parameter(Mandatory, Position=0, ValueFromRemainingArguments)][string[]]$Imagens)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType=WindowsRuntime]
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType=WindowsRuntime]
$null = [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType=WindowsRuntime]
$null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
$null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
$asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() |
    Where-Object { $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
        $_.GetGenericArguments().Count -eq 1 -and $_.GetParameters().Count -eq 1 } |
    Select-Object -First 1
function Wait-ImageOperation($Operation, [type]$Type) {
    $task = $asTask.MakeGenericMethod($Type).Invoke($null, @($Operation))
    $task.GetAwaiter().GetResult()
}
function Read-StoryLines([string]$FileName) {
    $path = (Get-Item -LiteralPath $FileName).FullName
    $file = Wait-ImageOperation ([Windows.Storage.StorageFile]::GetFileFromPathAsync($path)) ([Windows.Storage.StorageFile])
    $stream = Wait-ImageOperation ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
    $bitmap = $null
    try {
        $decoder = Wait-ImageOperation ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
        $bitmap = Wait-ImageOperation ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
        $result = Wait-ImageOperation ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])
        $result.Lines | ForEach-Object { $_.Text }
    } finally {
        if ($bitmap) { $bitmap.Dispose() }
        $stream.Dispose()
    }
}
$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
if (-not $engine) { throw 'Instale o reconhecimento de texto (OCR) do Windows para o idioma do computador.' }

# Aceita o DDI opcional e espaços, parênteses, pontos e hífens na composição.
# Exige DDD. Uma linha que o OCR não conseguiu ler não comprova o contato.
$padrao = '(?<!\d)(?:\+?55[ .-]*)?\(?\d{2}\)?[ .-]*9(?:[ .‐‑–-]*\d){8}(?!\d)'
$falhas = 0
foreach ($imagem in $Imagens) {
    try {
        $texto = (Read-StoryLines $imagem) -join " "
        $numeros = @([regex]::Matches($texto, $padrao) | ForEach-Object {
            ($_.Value -replace '\D', '') -replace '^55(?=\d{11}$)', ''
        })
        if ($numeros.Count -eq 0) {
            throw 'O OCR não identificou um celular completo com DDD. Confira a arte ampliada.'
        }
        if (@($numeros | Where-Object { $_ -ne '85988544274' }).Count) {
            throw 'O OCR leu outro celular. Confira todos os contatos antes de publicar.'
        }
        Write-Output "OK  $imagem  |  (85) 98854-4274  |  $($numeros.Count) ocorrência(s)"
    } catch {
        Write-Warning "$imagem  |  $($_.Exception.Message)"
        $falhas++
    }
}
if ($falhas) { exit 1 }
exit 0
