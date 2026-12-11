# Pojedynek Czarodziejów

Przeglądarkowa gra 1 na 1 w czasie rzeczywistym. Godot 4.7, GDScript.
- Zasady i wszystkie liczby: `docs/ZASADY.md` (jedyne źródło prawdy).
- Architektura, protokół, baza, etapy: `docs/PLAN.md`.

# Komendy
- Godot jest w zmiennej środowiskowej `GODOT` (wersja *console* na Windows). Jeśli nie jest ustawiona, zapytaj mnie o ścieżkę, nie zgaduj.
- Testy (GUT): `"$GODOT" --headless --path game -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Serwer lokalnie: `"$GODOT" --headless --path game -- --server` (baza w pliku ze zmiennej `DB_PATH`, domyślnie `data/game.db` obok projektu)
- Klient: `"$GODOT" --path game`
- Eksport Web: `"$GODOT" --headless --path game --export-release "Web" ../build/web/index.html`
- Podgląd eksportu: `python -m http.server 8000 -d build/web`

# Zasady w kodzie
- Logika walki tylko w `game/shared/`: klasy `RefCounted`, bez rysowania, bez sieci, stały krok 1/30 s, deterministyczne. Klient i serwer używają tych samych klas.
- Serwer jest autorytatywny: klient wysyła tylko wejścia, nigdy pozycji, trafień ani złota.
- Liczby czarów, postaci i strefy czytaj z `game/data/*.json`, nie wpisuj ich w kod. Zmiana liczby = zmiana w JSON i w `docs/ZASADY.md` w tym samym commicie.
- Nazwy w kodzie po angielsku. Teksty w grze, komentarze i commity po polsku.
- Grafika na razie z `_draw()` (koła i linie jak w szkicu), bez plików graficznych.
- Eksport Web: jednowątkowy, renderer Compatibility. Gra ma działać w przeglądarce telefonu.
- Baza SQLite (addon godot-sqlite) jest używana tylko w `game/server/`. Klient nigdy jej nie dotyka, a addon jest wyłączony z eksportu Web. Konta, złoto i sklep idą przez wiadomości WebSocket do serwera.
- Każda zmiana złota i czarów w bazie to jedna transakcja (`BEGIN IMMEDIATE ... COMMIT`). Zapytania tylko z parametrami, nigdy przez sklejanie tekstu.
- Tokeny graczy trzymamy w bazie tylko jako hash SHA-256. Pliki `*.db`, `data/` i `.env` są w `.gitignore`.
- Po każdej zmianie w `game/shared/` uruchom testy i napraw błędy przed końcem odpowiedzi.
- Rób tylko etap, o który proszę. Pomysły na później dopisuj do `docs/POMYSLY.md`.
