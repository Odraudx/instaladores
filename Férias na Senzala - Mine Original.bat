@echo off
chcp 65001 >nul
setlocal EnableExtensions
title Ferias na Senzala - Minecraft Original

set "PACK_URL=https://odraudx.github.io/ferias-na-senzala-packwiz/pack.toml"
set "BOOTSTRAP_URL=https://github.com/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar"
set "MC_VERSION=1.21.1"
set "NEOFORGE_VERSION=21.1.266"
set "NEOFORGE_URL=https://maven.neoforged.net/releases/net/neoforged/neoforge/21.1.266/neoforge-21.1.266-installer.jar"
set "NEOFORGE_INSTALLER=%TEMP%\FeriasNaSenzala-neoforge-21.1.266-installer.jar"

set "MC_ROOT=%APPDATA%\.minecraft"

echo.
echo ============================================
echo       FERIAS NA SENZALA - PACKWIZ
echo ============================================
echo.

echo.
echo ============================================
echo   VERIFICANDO JAVA 21 - 64 BITS
echo ============================================
echo.

set "JAVA_PATH_FILE=%TEMP%\FeriasNaSenzala-java21-path.txt"
if exist "%JAVA_PATH_FILE%" del /q "%JAVA_PATH_FILE%" >nul 2>&1

echo Procurando uma instalacao Java 21 de 64 bits...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { function Invoke-JavaProbe([string]$exe){$psi=New-Object System.Diagnostics.ProcessStartInfo; $psi.FileName=$exe; $psi.Arguments='-XshowSettings:properties -version'; $psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true; $psi.CreateNoWindow=$true; $proc=New-Object System.Diagnostics.Process; $proc.StartInfo=$psi; if(!$proc.Start()){throw 'Nao foi possivel iniciar o Java para verificar a versao.'}; $outTask=$proc.StandardOutput.ReadToEndAsync(); $errTask=$proc.StandardError.ReadToEndAsync(); $proc.WaitForExit(); $outText=$outTask.Result; $errText=$errTask.Result; $exit=$proc.ExitCode; $proc.Dispose(); return [pscustomobject]@{Text=($outText+[Environment]::NewLine+$errText); ExitCode=$exit}}; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; if(-not [Environment]::Is64BitOperatingSystem){throw 'Este modpack exige Windows de 64 bits.'}; $pathFile=$env:JAVA_PATH_FILE; $candidates=New-Object 'System.Collections.Generic.List[string]'; if($env:JAVA_HOME){$p=Join-Path $env:JAVA_HOME 'bin\java.exe'; if(Test-Path -LiteralPath $p){$candidates.Add($p)}}; $where=Join-Path $env:SystemRoot 'System32\where.exe'; if(Test-Path -LiteralPath $where){& $where java.exe 2>$null | ForEach-Object {if($_){$candidates.Add($_.Trim())}}}; $target=Join-Path $env:LOCALAPPDATA 'FeriasNaSenzala\Java21'; $roots=@((Join-Path $env:ProgramFiles 'Eclipse Adoptium'),(Join-Path $env:ProgramFiles 'Java'),(Join-Path $env:ProgramFiles 'Microsoft'),(Join-Path $env:LOCALAPPDATA 'Programs\Eclipse Adoptium'),$target); foreach($root in $roots){if(Test-Path -LiteralPath $root){$direct=Join-Path $root 'bin\java.exe'; if(Test-Path -LiteralPath $direct){$candidates.Add($direct)}; Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue | ForEach-Object {$p=Join-Path $_.FullName 'bin\java.exe'; if(Test-Path -LiteralPath $p){$candidates.Add($p)}}}}; $valid=$null; $validHome=$null; foreach($candidate in ($candidates | Select-Object -Unique)){if(Test-Path -LiteralPath $candidate){$probe=Invoke-JavaProbe -exe $candidate; $info=$probe.Text; $code=$probe.ExitCode; $homeMatch=[regex]::Match($info,'(?m)^\s*java\.home\s*=\s*(.+?)\s*$'); if($code -eq 0 -and $info -match 'java.specification.version\s*=\s*21(\s|$)' -and $info -match 'sun.arch.data.model\s*=\s*64' -and $homeMatch.Success){$valid=$candidate; $validHome=$homeMatch.Groups[1].Value.Trim(); break}}}; if(!$valid){Write-Host 'Java 21 x64 nao encontrado. Baixando Eclipse Temurin JRE 21 x64...'; $api='https://api.adoptium.net/v3/assets/latest/21/hotspot?architecture=x64&image_type=jre&os=windows&vendor=eclipse'; $assets=@(Invoke-RestMethod -Uri $api -ErrorAction Stop); if($assets.Count -eq 0 -or !$assets[0].binary.package.link){throw 'A API oficial do Adoptium nao retornou um pacote Java 21 JRE para Windows x64.'}; $pkg=$assets[0].binary.package; if($pkg.link -notmatch '\.zip($|\?)'){throw 'O Adoptium nao retornou o pacote ZIP esperado.'}; $zip=Join-Path $env:TEMP 'FeriasNaSenzala-Temurin21-x64-jre.zip'; $stage=Join-Path $env:TEMP 'FeriasNaSenzala-Temurin21-stage'; if(Test-Path -LiteralPath $stage){Remove-Item -LiteralPath $stage -Recurse -Force}; if(Test-Path -LiteralPath $zip){Remove-Item -LiteralPath $zip -Force}; $javaZipOk=$false; for($attempt=1; $attempt -le 3; $attempt++){ try { if(Test-Path -LiteralPath $zip){Remove-Item -LiteralPath $zip -Force -ErrorAction Stop}; Invoke-WebRequest -UseBasicParsing -TimeoutSec 180 -Uri $pkg.link -OutFile $zip -ErrorAction Stop; if(!(Test-Path -LiteralPath $zip) -or (Get-Item -LiteralPath $zip).Length -lt 10000000){throw 'O pacote Java baixado esta vazio ou incompleto.'}; $javaZipOk=$true; break } catch { Write-Host ('Download do Java, tentativa '+$attempt+'/3: '+$_.Exception.Message) -ForegroundColor Yellow; if(Test-Path -LiteralPath $zip){Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue}; if($attempt -lt 3){Start-Sleep -Seconds (3*$attempt)} } }; if(!$javaZipOk){throw 'Nao foi possivel baixar o Java 21 apos tres tentativas.'}; if($pkg.checksum){$actual=(Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant(); if($actual -ne $pkg.checksum.ToLowerInvariant()){throw 'A verificacao SHA-256 do pacote Java falhou. O arquivo baixado foi rejeitado.'}}; Expand-Archive -LiteralPath $zip -DestinationPath $stage -Force; $javaFile=Get-ChildItem -LiteralPath $stage -Filter java.exe -File -Recurse -ErrorAction Stop | Where-Object {$_.Directory.Name -eq 'bin'} | Select-Object -First 1; if(!$javaFile){throw 'O pacote Java foi extraido, mas java.exe nao foi encontrado.'}; $javaHome=$javaFile.Directory.Parent.FullName; $probe=Invoke-JavaProbe -exe $javaFile.FullName; $test=$probe.Text; $testCode=$probe.ExitCode; if($testCode -ne 0 -or $test -notmatch 'java.specification.version\s*=\s*21(\s|$)' -or $test -notmatch 'sun.arch.data.model\s*=\s*64'){throw 'O runtime baixado nao passou na validacao Java 21 x64.'}; if(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target -Recurse -Force}; New-Item -ItemType Directory -Path $target -Force | Out-Null; Get-ChildItem -LiteralPath $javaHome -Force | Move-Item -Destination $target -Force; Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue; $valid=Join-Path $target 'bin\java.exe'; $validHome=$target}; if(!(Test-Path -LiteralPath $valid)){throw 'O caminho do Java 21 selecionado nao existe.'}; $probe=Invoke-JavaProbe -exe $valid; $finalInfo=$probe.Text; $finalCode=$probe.ExitCode; $finalHomeMatch=[regex]::Match($finalInfo,'(?m)^\s*java\.home\s*=\s*(.+?)\s*$'); if($finalCode -ne 0 -or $finalInfo -notmatch 'java.specification.version\s*=\s*21(\s|$)' -or $finalInfo -notmatch 'sun.arch.data.model\s*=\s*64' -or !$finalHomeMatch.Success){throw 'O Java selecionado nao e Java 21 de 64 bits.'}; $validHome=$finalHomeMatch.Groups[1].Value.Trim(); [IO.File]::WriteAllText($pathFile,($valid+[Environment]::NewLine+$validHome),(New-Object System.Text.UTF8Encoding($false))); Write-Host 'Java 21 de 64 bits pronto para uso.'; exit 0 } catch { Write-Host ('ERRO ao preparar Java 21: '+$_.Exception.Message) -ForegroundColor Red; exit 1 }"
if errorlevel 1 (
    echo.
    echo ERRO: Nao foi possivel localizar ou instalar Java 21 de 64 bits.
    echo Verifique sua conexao com a internet e tente novamente.
    pause
    exit /b 1
)

if not exist "%JAVA_PATH_FILE%" (
    echo ERRO: O caminho do Java 21 nao foi retornado pelo instalador.
    pause
    exit /b 1
)
set /p "JAVA_EXE="<"%JAVA_PATH_FILE%"
for /f "usebackq skip=1 delims=" %%H in ("%JAVA_PATH_FILE%") do set "JAVA_HOME=%%H"
del /q "%JAVA_PATH_FILE%" >nul 2>&1
if not exist "%JAVA_EXE%" (
    echo ERRO: O executavel Java 21 nao foi encontrado:
    echo %JAVA_EXE%
    pause
    exit /b 1
)
if not exist "%JAVA_HOME%\bin\javaw.exe" (
    echo ERRO: O diretorio Java nao possui javaw.exe:
    echo %JAVA_HOME%
    pause
    exit /b 1
)
set "JAVA_BIN=%JAVA_HOME%\bin"
set "PATH=%JAVA_BIN%;%PATH%"

echo.
echo Java selecionado:
"%JAVA_EXE%" -version
echo.


set "GAME_DIR_SAVE_FILE=%LOCALAPPDATA%\FeriasNaSenzala\game-directory-mine-original.txt"
set "GAME_DIR_OUTPUT_FILE=%TEMP%\FeriasNaSenzala-game-dir-%RANDOM%-%RANDOM%.txt"
if exist "%GAME_DIR_OUTPUT_FILE%" del /q "%GAME_DIR_OUTPUT_FILE%" >nul 2>&1

echo.
echo ============================================
echo   DIRETORIO DE JOGO
echo ============================================
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $saveFile=$env:GAME_DIR_SAVE_FILE; $outputFile=$env:GAME_DIR_OUTPUT_FILE; $saved=''; if (Test-Path -LiteralPath $saveFile) { $saved=[IO.File]::ReadAllText($saveFile).TrimEnd([char[]]@([char]13,[char]10)) }; if ([string]::IsNullOrWhiteSpace($saved)) { $buffer=Read-Host 'Digite o diretorio de jogo configurado no Minecraft Launcher' } else { Write-Host 'Diretorio salvo anteriormente para o Minecraft Launcher:'; Write-Host 'Pressione ENTER para confirmar ou use BACKSPACE para apagar e editar o caminho.'; [Console]::Write('Diretorio: '); $buffer=$saved; [Console]::Write($buffer); while ($true) { $key=[Console]::ReadKey($true); if ($key.Key -eq [ConsoleKey]::Enter) { [Console]::WriteLine(); break }; if ($key.Key -eq [ConsoleKey]::Backspace) { if ($buffer.Length -gt 0) { $buffer=$buffer.Substring(0,$buffer.Length-1); [Console]::Write([char]8); [Console]::Write(' '); [Console]::Write([char]8) }; continue }; if (-not [char]::IsControl($key.KeyChar)) { $buffer += $key.KeyChar; [Console]::Write($key.KeyChar) } } }; $buffer=$buffer.Trim().Trim([char]34); $buffer=[Environment]::ExpandEnvironmentVariables($buffer); if ([string]::IsNullOrWhiteSpace($buffer)) { throw 'Nenhum diretorio foi informado.' }; if ($buffer.IndexOf([char]37) -ge 0) { throw 'O caminho contem uma variavel de ambiente que nao foi reconhecida.' }; $resolved=[IO.Path]::GetFullPath($buffer); if (!(Test-Path -LiteralPath $resolved -PathType Container)) { New-Item -ItemType Directory -Path $resolved -Force -ErrorAction Stop | Out-Null }; if (!(Test-Path -LiteralPath $resolved -PathType Container)) { throw 'O diretorio nao existe e nao foi possivel cria-lo.' }; $parent=Split-Path -Parent $saveFile; if (!(Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }; [IO.File]::WriteAllText($saveFile,$resolved,(New-Object System.Text.UTF8Encoding($false))); [IO.File]::WriteAllText($outputFile,$resolved,(New-Object System.Text.UTF8Encoding($false))); Write-Host ('Diretorio salvo para as proximas execucoes: '+$resolved); exit 0 } catch { Write-Host ('ERRO ao selecionar o diretorio: '+$_.Exception.Message) -ForegroundColor Red; exit 1 }"
if errorlevel 1 (
    echo.
    echo ERRO: Nao foi possivel selecionar ou salvar o diretorio do jogo.
    pause
    exit /b 1
)
if not exist "%GAME_DIR_OUTPUT_FILE%" (
    echo ERRO: O diretorio selecionado nao foi retornado corretamente.
    pause
    exit /b 1
)
set /p "GAME_DIR="<"%GAME_DIR_OUTPUT_FILE%"
del /q "%GAME_DIR_OUTPUT_FILE%" >nul 2>&1
if not defined GAME_DIR (
    echo ERRO: Nenhum diretorio foi informado.
    pause
    exit /b 1
)

if not exist "%GAME_DIR%\." mkdir "%GAME_DIR%"
if errorlevel 1 (
    echo ERRO: Nao foi possivel criar o diretorio.
    pause
    exit /b 1
)

rem O NeoForge fica na pasta-base do Launcher oficial; mods/config ficam em GAME_DIR.
if not exist "%MC_ROOT%\." (
    echo ERRO: A pasta-base do Minecraft oficial nao foi encontrada:
    echo %MC_ROOT%
    echo Abra o Minecraft Launcher oficial, entre na sua conta e execute Minecraft 1.21.1 uma vez.
    echo Depois feche o launcher e execute este BAT novamente.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $a=Join-Path $env:APPDATA '.minecraft\launcher_profiles.json'; $b=Join-Path $env:APPDATA '.minecraft\launcher_profiles_microsoft_store.json'; if (!(Test-Path -LiteralPath $a) -and !(Test-Path -LiteralPath $b)) { Write-Host 'O Launcher oficial ainda nao criou seus arquivos de perfil. Abra-o uma vez, entre na conta e feche-o.'; exit 1 }; if (Get-Process -Name 'MinecraftLauncher','Minecraft' -ErrorAction SilentlyContinue) { Write-Host 'Feche completamente o Minecraft Launcher e o jogo antes de continuar.'; exit 1 }; exit 0"
if errorlevel 1 (
    echo.
    echo ERRO: Prepare o Launcher oficial conforme a mensagem acima e tente novamente.
    pause
    exit /b 1
)

echo.
echo ============================================
echo   VERIFICANDO / INSTALANDO NEOFORGE 21.1.266
echo ============================================
echo.

if not exist "%MC_ROOT%\versions\neoforge-21.1.266\neoforge-21.1.266.json" (
    echo Baixando o instalador oficial do NeoForge...
    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $url='%NEOFORGE_URL%'; $out='%NEOFORGE_INSTALLER%'; $ok=$false; for($attempt=1; $attempt -le 3; $attempt++){ try { if(Test-Path -LiteralPath $out){Remove-Item -LiteralPath $out -Force -ErrorAction Stop}; Invoke-WebRequest -UseBasicParsing -ErrorAction Stop -TimeoutSec 120 -Uri $url -OutFile $out; if(!(Test-Path -LiteralPath $out) -or (Get-Item -LiteralPath $out).Length -lt 100000){throw 'O arquivo baixado esta vazio ou incompleto.'}; $ok=$true; break } catch { Write-Host ('Tentativa '+$attempt+'/3 falhou: '+$_.Exception.Message) -ForegroundColor Yellow; if(Test-Path -LiteralPath $out){Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue}; if($attempt -lt 3){Start-Sleep -Seconds (2*$attempt)} } }; if(!$ok){throw 'O download falhou apos tres tentativas. Verifique sua conexao e tente novamente.'}; Write-Host 'Download concluido e arquivo validado.'; exit 0 } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
    if errorlevel 1 (
        echo ERRO: Nao foi possivel baixar o instalador do NeoForge.
        pause
        exit /b 1
    )
    if not exist "%NEOFORGE_INSTALLER%" (
        echo ERRO: O instalador do NeoForge nao foi encontrado apos o download.
        pause
        exit /b 1
    )
    echo Instalando NeoForge no Minecraft Launcher oficial...
    pushd "%TEMP%"
    "%JAVA_EXE%" -Djava.awt.headless=true -jar "%NEOFORGE_INSTALLER%" --installClient "%MC_ROOT%"
    set "NEOFORGE_EXIT=%ERRORLEVEL%"
    popd
    if not "%NEOFORGE_EXIT%"=="0" (
        echo ERRO: A instalacao automatica do NeoForge falhou.
        echo Codigo de saida: %NEOFORGE_EXIT%
        pause
        exit /b %NEOFORGE_EXIT%
    )
) else (
    echo NeoForge 21.1.266 ja esta instalado. Pulando a reinstalacao.
)

if not exist "%MC_ROOT%\versions\neoforge-21.1.266\neoforge-21.1.266.json" (
    echo ERRO: O arquivo da versao NeoForge nao foi criado.
    pause
    exit /b 1
)

echo.
echo Configurando o perfil Ferias na Senzala, a memoria de 8 GB e a versao selecionada...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $root=Join-Path $env:APPDATA '.minecraft'; $files=@((Join-Path $root 'launcher_profiles_microsoft_store.json'),(Join-Path $root 'launcher_profiles.json')); $file=$files | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1; if (!$file) { throw 'Arquivo de perfis do Minecraft Launcher nao encontrado.' }; $data=Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json; if (!$data.profiles) { $data | Add-Member -MemberType NoteProperty -Name profiles -Value (New-Object PSObject) -Force }; $id='ferias-na-senzala-neoforge-21-1-266'; $profileName='Ferias na Senzala - NeoForge 21.1.266'; $n=1; while ($true) { $found=$data.profiles.PSObject.Properties[$id]; if (!$found -or [string]$found.Value.name -eq $profileName) { break }; $n++; $id='ferias-na-senzala-neoforge-21-1-266-'+$n }; $now=[DateTime]::UtcNow.ToString('o'); $newProfile=New-Object PSObject; $newProfile | Add-Member -MemberType NoteProperty -Name name -Value $profileName; $newProfile | Add-Member -MemberType NoteProperty -Name type -Value 'custom'; $newProfile | Add-Member -MemberType NoteProperty -Name created -Value $now; $newProfile | Add-Member -MemberType NoteProperty -Name lastUsed -Value $now; $newProfile | Add-Member -MemberType NoteProperty -Name lastVersionId -Value 'neoforge-21.1.266'; $newProfile | Add-Member -MemberType NoteProperty -Name gameDir -Value $env:GAME_DIR; $newProfile | Add-Member -MemberType NoteProperty -Name javaDir -Value (Join-Path $env:JAVA_HOME 'bin\javaw.exe'); $newProfile | Add-Member -MemberType NoteProperty -Name javaArgs -Value '-Xmx8G'; $data.profiles | Add-Member -MemberType NoteProperty -Name $id -Value $newProfile -Force; $data | Add-Member -MemberType NoteProperty -Name selectedProfile -Value $id -Force; $backup=$file+'.backup-'+(Get-Date -Format 'yyyyMMdd-HHmmss'); Copy-Item -LiteralPath $file -Destination $backup -ErrorAction Stop; $json=ConvertTo-Json -InputObject $data -Depth 100; [IO.File]::WriteAllText($file,$json,(New-Object System.Text.UTF8Encoding($false))); Write-Host ('Perfil selecionado: '+$profileName); Write-Host 'Memoria configurada: 8 GB ( -Xmx8G ).'; try { $ramGB=[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB); if ($ramGB -lt 16) { Write-Warning ('Este computador possui '+$ramGB+' GB de RAM fisica. Alocar 8 GB ao Minecraft pode deixar pouca memoria para o Windows.') } } catch {}; Write-Host ('Backup das configuracoes: '+$backup); exit 0 } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
if errorlevel 1 (
    echo ERRO: Nao foi possivel configurar automaticamente o perfil do Minecraft Launcher.
    echo Nenhuma sincronizacao do modpack sera iniciada.
    pause
    exit /b 1
)

echo.
echo ============================================
echo   SINCRONIZANDO O MODPACK COM PACKWIZ
echo ============================================
echo.

set "BOOTSTRAP=%GAME_DIR%\packwiz-installer-bootstrap.jar"
echo Baixando o Packwiz Installer Bootstrap...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $url='%BOOTSTRAP_URL%'; $out='%BOOTSTRAP%'; $ok=$false; for($attempt=1; $attempt -le 3; $attempt++){ try { if(Test-Path -LiteralPath $out){Remove-Item -LiteralPath $out -Force -ErrorAction Stop}; Invoke-WebRequest -UseBasicParsing -ErrorAction Stop -TimeoutSec 120 -Uri $url -OutFile $out; if(!(Test-Path -LiteralPath $out) -or (Get-Item -LiteralPath $out).Length -lt 10000){throw 'O arquivo baixado esta vazio ou incompleto.'}; $ok=$true; break } catch { Write-Host ('Tentativa '+$attempt+'/3 falhou: '+$_.Exception.Message) -ForegroundColor Yellow; if(Test-Path -LiteralPath $out){Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue}; if($attempt -lt 3){Start-Sleep -Seconds (2*$attempt)} } }; if(!$ok){throw 'O download falhou apos tres tentativas. Verifique sua conexao e tente novamente.'}; Write-Host 'Download concluido e arquivo validado.'; exit 0 } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
if errorlevel 1 (
    echo ERRO: Falha ao baixar o instalador Packwiz.
    pause
    exit /b 1
)
if not exist "%BOOTSTRAP%" (
    echo ERRO: O arquivo Bootstrap nao foi encontrado.
    pause
    exit /b 1
)

echo.
echo Iniciando sincronizacao do modpack...
echo.
pushd "%GAME_DIR%"
"%JAVA_EXE%" -jar "packwiz-installer-bootstrap.jar" "%PACK_URL%"
set "INSTALL_EXIT=%ERRORLEVEL%"
popd

if not "%INSTALL_EXIT%"=="0" (
    echo.
    echo ERRO: A instalacao ou atualizacao do modpack falhou.
    echo Codigo de saida: %INSTALL_EXIT%
    pause
    exit /b %INSTALL_EXIT%
)

echo.
echo ============================================
echo   MODPACK SINCRONIZADO COM SUCESSO!
echo ============================================
echo.
echo Abrindo o Minecraft Launcher oficial com o perfil NeoForge selecionado...
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $app=Get-StartApps | Where-Object { $_.Name -like '*Minecraft Launcher*' -and $_.AppID -like '*!*' } | Select-Object -First 1; if ($app) { Start-Process -FilePath explorer.exe -ArgumentList ('shell:AppsFolder\' + $app.AppID); exit 0 }; $paths=@((Join-Path ${env:ProgramFiles(x86)} 'Minecraft Launcher\MinecraftLauncher.exe'),(Join-Path $env:ProgramFiles 'Minecraft Launcher\MinecraftLauncher.exe')); $exe=$paths | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1; if ($exe) { Start-Process -FilePath $exe; exit 0 }; exit 1"
if errorlevel 1 (
    echo ERRO: Nao foi possivel localizar ou abrir o Minecraft Launcher oficial.
    echo O perfil NeoForge foi configurado e o modpack foi sincronizado.
    pause
    exit /b 1
)

exit /b 0
