# Smashterpiece na Macu (eksperymentalnie)

Nie ma osobnej wersji na Maca. Uruchamiasz tę samą paczkę co na Windowsie przez program CrossOver.

**Stan testów:** sprawdziliśmy tylko, że plik gry wstaje na Macu z chipem Apple (sama symulacja, bez obrazu). Grafiki, płynności, dźwięku i pada nikt jeszcze na Macu nie sprawdził. Może nie zadziałać.

## Czego potrzebujesz

- Mac z chipem Apple (M1 lub nowszy) i aktualnym macOS. Najlepiej 16 GB pamięci.
- Około 5 GB wolnego miejsca.
- [CrossOver](https://www.codeweavers.com/crossover/download-now) ze strony producenta. Ma 14 dni za darmo, potem jest płatny. Nie pobieraj go z innych stron.

## Uruchomienie

1. Zainstaluj CrossOver, otwórz go i kliknij **Try Now**. Jeśli poprosi o Rosettę, zgódź się.
2. Pobierz [Smashterpiece-0.1.1-Win64.zip](https://github.com/KubaCh7/Smashterpiece-Download/releases/download/v0.1.1/Smashterpiece-0.1.1-Win64.zip) i rozpakuj, np. do folderu domowego. Potem nie przenoś tego folderu.
3. W CrossOver wybierz **Bottle > New Bottle**, nazwij ją `Smashterpiece`, wybierz typ Windows 11 (albo Windows 10 64-bit) i kliknij **Create**.
4. Zaznacz tę butelkę i kliknij **Run Command**. Przez **Browse** wskaż `Smashterpiece.exe` z głównego folderu gry i kliknij **Save Command as Launcher**.
5. Zaznacz nową ikonę gry, wybierz **Run with Options**, w opcjach wpisz `-dx11` i uruchom.

Pierwsze wczytanie może trwać kilka minut i przycinać.

`-dx11` jest ważne: inne gry na nowym Unreal Engine wywalają się w CrossOver na DirectX 12 zaraz po starcie.

## Jeśli nie działa

- W ustawieniach butelki (**Advanced Settings > Graphics**) zmień **Auto** na **D3DMetal**, a potem na **DXMT**. Po każdej zmianie uruchom grę od nowa.
- Błąd o brakującej bibliotece (DLL): przez **Run Command** uruchom `Engine\Extras\Redist\en-us\vc_redist.x64.exe` z folderu gry.
- Nadal nic: zrób zrzut ekranu błędu i napisz, jaki masz chip i wersję macOS.

## Sterowanie

| | Klawiatura | Pad |
|---|---|---|
| Gaz / hamulec | W / S | RT / LT |
| Skręt | A / D | lewa gałka |
| Ręczny | Spacja | A |
| Biegi w górę / w dół | E / Q | B / X |
| Kamera | C | Y |
| Reset auta | R | |
| Menu | M lub Tab | Start |

Kierownicy z force feedbackiem na Macu nie wspieramy.

Dane mapy: © OpenStreetMap contributors, ODbL.
