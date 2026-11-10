# Mede o FalaTEA em um celular Android conectado por USB, com a depuração ativa.
# Não cria conta nem grava dados: só abre o app até a primeira tela.
#
# Antes de rodar (na raiz do projeto):
#   flutter build apk --release
#   adb install -r build\app\outputs\flutter-apk\app-release.apk
#
# Uso:  powershell -ExecutionPolicy Bypass -File tool\medir_desempenho.ps1 [-Repeticoes 10]

param([int]$Repeticoes = 10)

$conteudoGradle = Get-Content 'android\app\build.gradle.kts' -Raw
if ($conteudoGradle -notmatch 'applicationId\s*=\s*"([^"]+)"') {
    Write-Error 'applicationId não encontrado em android\app\build.gradle.kts.'
    exit 1
}
$pacote = $Matches[1]

$dispositivos = @(adb devices | Select-String "`tdevice$")
if ($dispositivos.Count -ne 1) {
    Write-Error "Conecte exatamente um aparelho (encontrados: $($dispositivos.Count))."
    exit 1
}
if (-not (adb shell pm list packages $pacote | Select-String $pacote)) {
    Write-Error "App $pacote não instalado. Veja as instruções no início do script."
    exit 1
}

$atividade = (adb shell cmd package resolve-activity --brief $pacote | Select-Object -Last 1).Trim()

$modelo = (adb shell getprop ro.product.model).Trim()
$android = (adb shell getprop ro.build.version.release).Trim()
$ram = (adb shell cat /proc/meminfo | Select-String 'MemTotal').ToString().Trim()
Write-Output "Aparelho: $modelo | Android $android | $ram"
Write-Output "Pacote: $pacote"
Write-Output ""

$tempos = @()
for ($i = 1; $i -le $Repeticoes; $i++) {
    adb shell am force-stop $pacote | Out-Null
    Start-Sleep -Seconds 2
    $saida = adb shell am start -W -S $atividade
    $linha = $saida | Select-String 'TotalTime'
    if ($linha) {
        $ms = [int](($linha.ToString() -split ':')[1].Trim())
        $tempos += $ms
        Write-Output "Abertura a frio ${i}: $ms ms"
    }
    Start-Sleep -Seconds 3
}

if ($tempos.Count -gt 0) {
    $ordenados = $tempos | Sort-Object
    $media = ($tempos | Measure-Object -Average).Average
    $mediana = $ordenados[[int][math]::Floor($ordenados.Count / 2)]
    Write-Output ""
    Write-Output ("Abertura a frio: média {0:N0} ms | mediana {1} ms | mín {2} ms | máx {3} ms" -f $media, $mediana, $ordenados[0], $ordenados[-1])
    Write-Output "Observação: a tela de abertura fica mais 1500 ms fixos em splash_page.dart."
}

Write-Output ""
Write-Output "Memória em uso (PSS):"
adb shell dumpsys meminfo $pacote | Select-String 'TOTAL PSS|TOTAL RSS|TOTAL:' | Select-Object -First 2

Write-Output ""
Write-Output "Vozes e idioma: confira em Configurações > Testar Voz, com e sem internet."
Write-Output "Fluidez: use o app por 1 minuto e rode:"
Write-Output "  adb shell dumpsys gfxinfo $pacote | Select-String 'Total frames|Janky|percentile'"
