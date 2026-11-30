@echo off
chcp 65001 >nul
title UFMA - Simulador de Memoria RAM (Sistema de Notas)

:: Garante que o diretorio de execucao seja a pasta onde esta o script
cd /d "%~dp0"

echo =================================================================
echo  UFMA • ARQUITETURA DE COMPUTADORES
echo  SISTEMA DE NOTAS COM MEMORIA RAM SIMULADA (4 KB)
echo =================================================================
echo.

:: Encerra qualquer instancia anterior em execucao
taskkill /F /IM sistema_notas_backend.exe >nul 2>&1

:: Verifica compilador disponivel
where gcc >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo [*] Compilando backend em C com GCC (MinGW)...
    gcc -O2 sistema_notas_backend.c -o sistema_notas_backend.exe -lws2_32
    if %ERRORLEVEL% NEQ 0 (
        echo [ERRO] Falha na compilacao com GCC.
        pause
        exit /b 1
    )
    echo [OK] Compilacao concluida com sucesso!
) else (
    where cl >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        echo [*] Compilando backend em C com MSVC...
        cl /O2 sistema_notas_backend.c /Fe:sistema_notas_backend.exe /link ws2_32.lib
        if %ERRORLEVEL% NEQ 0 (
            echo [ERRO] Falha na compilacao com MSVC.
            pause
            exit /b 1
        )
        echo [OK] Compilacao concluida com sucesso!
    ) else (
        if exist sistema_notas_backend.exe (
            echo [AVISO] Compilador GCC/MSVC nao encontrado no PATH.
            echo Executando o executavel binario existente 'sistema_notas_backend.exe'...
        ) else (
            echo [ERRO] Nenhum compilador C (gcc ou cl) foi encontrado no PATH,
            echo e o arquivo 'sistema_notas_backend.exe' ainda nao foi gerado.
            echo Por favor, instale o MinGW (gcc) ou compile o projeto.
            pause
            exit /b 1
        )
    )
)

echo.
echo [*] Iniciando servidor de memoria em segundo plano...
start "UFMA Memory Backend" sistema_notas_backend.exe

:: Aguarda 2 segundos para o servidor inicializar o socket
timeout /t 2 /nobreak >nul 2>&1 || ping -n 3 127.0.0.1 >nul

echo [*] Abrindo Interface Grafica no navegador...
start http://localhost:8080

echo.
echo =================================================================
echo  Sistema ativo em: http://localhost:8080
echo  Para fechar o servidor, feche a janela do 'UFMA Memory Backend'
echo  ou pressione qualquer tecla abaixo para encerrar.
echo =================================================================
pause
taskkill /F /IM sistema_notas_backend.exe >nul 2>&1
