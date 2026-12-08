@echo off
chcp 65001 >nul
rem Tworzy klucz podpisu aplikacji (release.jks) i jego zapis Base64 do wklejenia w sekrety GitHub.
rem Wymaga Javy (np. Eclipse Temurin JDK 17 z adoptium.net). KLUCZ I HASŁO PRZECHOWUJ BEZPIECZNIE – bez nich nie wydasz aktualizacji.
where keytool >nul 2>nul || (echo Brak programu keytool - zainstaluj Java JDK 17 z https://adoptium.net & pause & exit /b 1)
set /p PASS=Wpisz haslo do klucza (min. 6 znakow, zapamietaj je): 
keytool -genkeypair -v -keystore release.jks -alias elektroplan -keyalg RSA -keysize 2048 -validity 10000 -storepass "%PASS%" -keypass "%PASS%" -dname "CN=ElektroPlan, O=ElektroPlan, C=PL"
powershell -NoProfile -Command "[Convert]::ToBase64String([IO.File]::ReadAllBytes('release.jks')) | Set-Content -NoNewline release.jks.base64.txt"
echo.
echo Gotowe: release.jks (kopia zapasowa!) oraz release.jks.base64.txt (zawartosc wklej jako sekret KEYSTORE_BASE64).
pause
