@echo off
rem Uruchamia wersję przeglądarkową z folderu web pod adresem http://localhost:8080 (wymaga Pythona).
cd /d "%~dp0\..\web"
start "" http://localhost:8080
python -m http.server 8080
