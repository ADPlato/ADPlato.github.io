#!/usr/bin/env bash
# Tworzy klucz podpisu (release.jks) i plik Base64 dla sekretu KEYSTORE_BASE64. Wymaga Java JDK 17 (keytool).
set -e
read -rsp "Hasło do klucza (min. 6 znaków): " PASS; echo
keytool -genkeypair -v -keystore release.jks -alias elektroplan -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$PASS" -keypass "$PASS" -dname "CN=ElektroPlan, O=ElektroPlan, C=PL"
base64 -w0 release.jks > release.jks.base64.txt 2>/dev/null || base64 release.jks | tr -d '\n' > release.jks.base64.txt
echo "Gotowe: release.jks (zrób kopię!) i release.jks.base64.txt (wklej jako sekret KEYSTORE_BASE64)."
