@echo off
rem Gera dist\BioBomber\BioBomber.exe, que abre sem instalar o LOVE. Exemplo: "empacotar.bat" ou "empacotar.bat D:\LOVE"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ferramentas\empacotar.ps1" %*
