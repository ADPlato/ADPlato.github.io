# ElektroPlan – repozytorium aplikacji

> Konto GitHub: **ADPlato** · repozytorium: **`ADPlato.github.io`** · strona i źródło aplikacji: **https://adplato.github.io/**

Jedno źródło, trzy sposoby uruchomienia:

| Co | Skąd | Do czego |
|---|---|---|
| **Wersja przeglądarkowa** | `web/index.html` (otwarta z dysku albo `tools/serwer_lokalny.bat`) | szybkie poprawki i testy na komputerze |
| **Strona / PWA** | `https://adplato.github.io/` (publikuje się sama po każdej zmianie w `web/`) | tablety, telefon, instalacja jako aplikacja z Chrome |
| **Aplikacja Android (APK / AAB)** | zakładka **Actions** → artefakt, albo **Releases** | instalacja jak zwykła aplikacja, później Sklep Play |

Aplikacja Android to tzw. **Trusted Web Activity**: ikona na liście aplikacji, pełny ekran bez paska adresu, a w środku ta sama strona z GitHub Pages w silniku Chrome. Folder roboczy, PDF-y, etykiety i praca offline działają tak samo jak w Chrome.
**Poprawka w `web/index.html` trafia do wszystkich (przeglądarka, PWA, APK) bez budowania nowego APK** – nowe APK jest potrzebne tylko przy zmianie ikony, nazwy albo adresu.

```
web/                  ← CAŁA aplikacja (index.html + manifest + service worker + ikony)
android/              ← projekt aplikacji Android (TWA), nie trzeba go ruszać
.github/workflows/    ← automaty: publikacja strony i budowanie APK/AAB
tools/                ← tworzenie klucza podpisu, assetlinks, serwer lokalny
```

---

## 1. Załóż repozytorium (jednorazowo)

1. Na GitHub utwórz **publiczne** repozytorium o nazwie dokładnie **`ADPlato.github.io`** (github.com/new → Repository name).
   Ta nazwa jest ważna: tylko wtedy strona jest pod głównym adresem `https://adplato.github.io/`, a Android wymaga pliku `/.well-known/assetlinks.json` właśnie w głównym katalogu domeny.
   (Alternatywa: własna domena, np. `elektroplan.pl` – wtedy dowolna nazwa repozytorium, patrz pkt 6.)
2. Wgraj całą zawartość tego folderu (najprościej: **Add file → Upload files**, przeciągnij wszystko, łącznie z ukrytym folderem `.github`; albo GitHub Desktop).
3. **Settings → Pages → Build and deployment → Source: GitHub Actions**.
4. **Actions** → „Strona (GitHub Pages)” → **Run workflow**. Po minucie strona działa pod `https://adplato.github.io/`.

## 2. Wersja na komputer (testy i poprawki)

- Najprościej: otwórz `web/index.html` w Chrome lub Edge (dwuklik). Działa wszystko, łącznie z folderem roboczym.
- Jak na tablecie (z service workerem): `tools/serwer_lokalny.bat` (wymaga Pythona) → `http://localhost:8080`.
- Po poprawce: zapisz `web/index.html` w repozytorium (commit) → strona publikuje się sama, tablety i telefon pobiorą nową wersję przy następnym uruchomieniu (numer pamięci offline zmienia się automatycznie).

## 3. Klucz podpisu aplikacji (jednorazowo – BARDZO WAŻNE)

Każda aplikacja Android musi być podpisana tym samym kluczem przy każdej aktualizacji.

1. Zainstaluj Javę: **Eclipse Temurin JDK 17** z adoptium.net.
2. Uruchom `tools/utworz_klucz.bat` (Windows) albo `tools/utworz_klucz.sh` (Linux/macOS), wpisz hasło.
   Powstaną `release.jks` i `release.jks.base64.txt`.
3. **Zrób kopię `release.jks` i hasła** (np. pendrive + menedżer haseł). Pliki są w `.gitignore` – nie wgrywaj ich do repozytorium.
4. W repozytorium: **Settings → Secrets and variables → Actions**:
   - zakładka **Secrets** → *New repository secret*:
     - `KEYSTORE_BASE64` = cała zawartość `release.jks.base64.txt`
     - `KEYSTORE_PASSWORD` = hasło
   - zakładka **Variables** (opcjonalnie):
     - `APP_HOST` = `adplato.github.io` (ustawione domyślnie, nie musisz dodawać)
     - `APP_ID` = identyfikator aplikacji, domyślnie `pl.elektroplan.app` – **ustal go przed publikacją w Sklepie Play, później nie da się zmienić**
5. Uruchom ponownie „Strona (GitHub Pages)” – wygeneruje `assetlinks.json` z odciskiem Twojego klucza.

## 4. Budowanie APK

- **Actions → „Aplikacja Android (APK + AAB)” → Run workflow** (buduje się też sama po zmianach w `android/`).
- Po ok. 3–5 min: kliknij przebieg → **Artifacts → ElektroPlan-N** (zip z plikami `.apk` i `.aab`).
- Wygodniej na telefon: utwórz tag wersji (**Releases → Draft a new release → tag `v1.0.0` → Publish**). Workflow dołączy APK do wydania – pobierzesz go prosto z telefonu.
- Instalacja na telefonie: otwórz `.apk`, zezwól na instalację z tego źródła.
- Sprawdzenie: jeśli aplikacja startuje **bez paska adresu**, powiązanie ze stroną działa. Pasek adresu na górze oznacza, że `https://adplato.github.io/.well-known/assetlinks.json` nie zawiera odcisku klucza (zob. krok 3.5) – aplikacja i tak działa.

## 5. Sklep Play (gdy testy się skończą)

1. Konto deweloperskie Google Play (jednorazowa opłata). Sprawdź aktualne wymagania dla kont prywatnych – nowe konta muszą zwykle przejść testy zamknięte z grupą testerów, zanim dostaną dostęp do wersji produkcyjnej.
2. W Konsoli Play utwórz aplikację, wyślij plik **`.aab`** z artefaktów (ścieżka testów wewnętrznych/zamkniętych).
3. Włącz **Podpisywanie aplikacji przez Google Play** (domyślne). Potem: **Integralność aplikacji → Podpisywanie aplikacji** → skopiuj odcisk **SHA-256 klucza podpisywania aplikacji** i wpisz go w zmiennej **`PLAY_SHA256`** (Variables). Uruchom „Strona (GitHub Pages)” – aplikacja ze sklepu też będzie bez paska adresu.
4. Projekt ma już ustawiony docelowy poziom API 36 (wymóg Play dla nowych aplikacji od 31.08.2026). Przy kolejnych latach podnosi się go w `android/app/build.gradle` (`compileSdk`, `targetSdk`).
5. Wersja Premium: w aplikacji jest przygotowany moduł licencji (`ElektroPlanLicense` w `web/index.html`, funkcja `checkStoreEntitlement`). W Sklepie Play sprzedaż w aplikacji TWA musi przejść przez **Google Play Billing** (Digital Goods API) – produkt `elektroplan_premium`. Kod testowy `EP-PREMIUM-TEST` usuń przed publikacją.

## 6. Własna domena (opcjonalnie)

Settings → Pages → Custom domain (np. `elektroplan.pl`) + rekordy DNS wg instrukcji GitHub. Potem zmienna `APP_HOST=elektroplan.pl` i nowe APK (adres jest wbudowany w aplikację).

## Najczęstsze problemy

| Objaw | Rozwiązanie |
|---|---|
| Workflow Android: ostrzeżenie „Brak sekretu KEYSTORE_BASE64” | powstał APK testowy (debug); dodaj sekrety z kroku 3 |
| Aplikacja pokazuje pasek adresu | `assetlinks.json` bez właściwego odcisku – krok 3.5 / 5.3; po poprawce odinstaluj i zainstaluj aplikację ponownie |
| Tablet nie widzi nowej wersji | zamknij aplikację całkowicie i otwórz ponownie (aktualizacja pobiera się w tle, działa od następnego uruchomienia) |
| Strona 404 | Settings → Pages → Source musi być „GitHub Actions”; repozytorium musi być publiczne (na darmowym planie) |
