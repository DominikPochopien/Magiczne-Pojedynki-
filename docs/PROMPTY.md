# Prompty do Claude Code: Pojedynek Czarodziejów

Wklejaj prompty po kolei, jeden etap na raz. Każdy prompt jest kompletny, więc nie musisz nic dopisywać.

---

## Jak pracować (przeczytaj raz)

**Effort (jak mocno Claude myśli).** Domyślny poziom to `medium`. Zmieniasz go komendą
`/effort` w sesji, przed wklejeniem promptu:

| Effort | Kiedy | W tym projekcie |
| --- | --- | --- |
| `low` | Szybkie poprawki, które i tak oglądasz: kolory, teksty, drobne zmiany | Wygląd, poprawki UI |
| `medium` | Zwykła praca z jasnym zakresem | Większość etapów gry |
| `high` | Łatwo przeoczyć przypadek brzegowy: sieć, stany meczu, rozłączenia, trudne błędy | Serwer, mecz, logowanie, wdrożenie |
| `xhigh` | Jeszcze więcej sprawdzania: bezpieczeństwo, pieniądze/złoto, synchronizacja | Baza i konta, przewidywanie ruchu |
| `max` | Trudny problem do rozwiązania bez Ciebie, np. szukanie dziur w zabezpieczeniach. Na zwykłych zadaniach przekombinowuje i kosztuje więcej | Tylko audyt bezpieczeństwa na końcu |

Jedno trudne pytanie w środku zwykłej pracy: dopisz w prompcie słowo `ultrathink` zamiast zmieniać effort.

**Model:** zostaw domyślny (Opus 5.5). Do bardzo prostych rzeczy możesz przełączyć na tańszy Sonnet (`/model sonnet`).

**Rytm każdego etapu:**
1. `/clear` (czysta rozmowa, nowy etap nie płaci za historię poprzedniego).
2. `/effort ...` według tabeli przy prompcie.
3. Wklej prompt. Przy etapach oznaczonych „najpierw plan” Claude pokaże plan i poczeka na Twoje „ok”.
4. Sprawdź sam punkt „Jak sprawdzić”. Jeśli coś nie działa, opisz dokładnie, co widzisz.
5. Gdy działa, napisz: `Zrób commit tego etapu`.

**Gdy coś idzie źle:** jeśli po dwóch poprawkach dalej jest źle, zrób `/clear` i wklej prompt jeszcze raz,
dopisując na początku, co poszło nie tak. Trzecia poprawka w tej samej rozmowie zwykle nie pomaga.

**Rozumiej swój kod:** po każdym etapie zadaj pytanie z sekcji „Pytanie do nauki”. Na rozmowie o pracę zapytają o to samo.

---

## Krok 0: przygotowanie (bez Claude)

1. Zainstaluj **Godot 4.7** (wersja standardowa, nie .NET) i w edytorze pobierz **Export Templates**
   (Editor → Manage Export Templates → Download).
2. Ustaw zmienną środowiskową `GODOT` na ścieżkę do `Godot_v4.7-stable_win64_console.exe`
   (Windows: Ustawienia systemu → Zmienne środowiskowe).
3. Zainstaluj **Git**, **Claude Code** i (później, od P11) **Docker Desktop**.
   Przyda się też **DB Browser for SQLite**, żeby zajrzeć do bazy (od P08).
4. Załóż konto na **itch.io**.
5. Utwórz folder `wizard-duel`, wrzuć do niego `CLAUDE.md` i folder `docs/` z tej paczki.
6. W folderze: `git init`, potem `claude`.
7. Utwórz puste repo na GitHubie (od P14 będzie potrzebne do CI).

---

## P01: szkielet projektu i test telefonu
**Effort:** `medium`

```
Przeczytaj CLAUDE.md, docs/ZASADY.md i docs/PLAN.md.

Zadanie (etap P01 z docs/PLAN.md): przygotuj szkielet repozytorium.
1. Utwórz strukturę folderów z PLAN.md sekcja 8 (puste foldery z .gitkeep tam, gdzie trzeba).
2. W game/ utwórz projekt Godot 4.7: renderer Compatibility, okno 1280x720, stretch mode
   canvas_items, aspect expand, orientacja pozioma.
3. Dodaj addon GUT (wersja dla Godot 4.x) do game/addons/gut i jeden przykładowy test w game/tests/,
   który przechodzi.
4. Utwórz export_presets.cfg z presetem "Web": jednowątkowy (bez thread support), wyjście
   build/web/index.html. Dodaj do head include meta apple-mobile-web-app-capable.
5. Scena startowa: ciemne tło, napis "Pojedynek Czarodziejów", przycisk "Dotknij, aby zacząć",
   który po kliknięciu pokazuje FPS i rozdzielczość okna.
6. .gitignore dla Godota, build/, .env.
7. Uruchom testy i eksport Web komendami z CLAUDE.md. Pokaż mi wynik.

Na końcu napisz mi krok po kroku, jak otworzyć ten eksport na telefonie w domowym Wi-Fi.
```

**Jak sprawdzić:** testy przechodzą. Strona otwiera się na Twoim telefonie (`http://IP-komputera:8000`), a jeśli się da, także na czyimś iPhonie. Ten test decyduje, czy zostajemy przy Godocie Web.
**Pytanie do nauki:** „Dlaczego eksport jednowątkowy, a nie wielowątkowy?”

---

## P02: arena offline (prototyp)
**Effort:** `medium`

```
Przeczytaj CLAUDE.md, docs/ZASADY.md (sekcje 4, 5, 6) i docs/PLAN.md.

Zadanie (etap P02): grywalny prototyp offline, na razie bez sieci i bez shared/.
1. Scena areny 1280x720, ściany na krawędziach. Grafika z _draw(): gracz to czerwone koło
   z kreską kierunku celowania (jak w szkicu), manekin to niebieskie koło z paskiem HP.
2. Sterowanie z ZASADY.md sekcja 5:
   - telefon: lewy joystick (ruch), duży joystick po prawej (Czar 1: przeciągnij i puść,
     krótkie stuknięcie = rzut w stronę przeciwnika), przycisk uniku obok lewego joysticka.
     Joysticki mają działać multitouch (ruch i celowanie naraz).
   - komputer: WASD, mysz, LPM, Spacja.
3. Postać: prędkość, promień i unik z ZASADY.md sekcja 4.
4. Jeden czar: Magiczny Pocisk z wartościami z ZASADY.md sekcja 6. Odnowienie widoczne na przycisku.
5. Manekin stoi albo chodzi w lewo i prawo, ma 100 HP, po 0 HP odradza się po 2 s.
6. Liczby wpisz na razie do game/data/player.json i game/data/spells.json.

Nie rób jeszcze drugiego czaru, sieci ani rund. Po zakończeniu zrób eksport Web.
```

**Jak sprawdzić:** na telefonie biegasz lewym kciukiem i strzelasz prawym jednocześnie. Gra jest przyjemna już w tej formie.
**Pytanie do nauki:** „Jak działa multitouch w Godocie i jak joystick rozróżnia dwa palce?”

---

## P03: logika w shared/, dwa czary i testy
**Effort:** `high`, najpierw plan

```
Przeczytaj CLAUDE.md, docs/ZASADY.md i docs/PLAN.md (sekcje 4 i 8).

Zadanie (etap P03): przenieś logikę walki do game/shared/, bo w P05 użyje jej serwer.
Najpierw pokaż mi plan klas i poczekaj na moje "ok".

Wymagania:
1. game/shared/sim.gd: stan świata (gracze, pociski) i funkcja step(inputs) robiąca jeden krok
   1/30 s. Bez Node, bez rysowania, bez Time ani losowości bez ziarna. Wejście gracza to słownik
   {seq, move, aim, cast1, cast2, dash}.
2. game/shared/spells/: tor lotu każdego czaru jako czysta funkcja pozycji od czasu
   (Magiczny Pocisk: prosto, Fala: sinusoida). Dane z spells.json.
3. Kolizje pocisk–gracz (koło–koło), ściany, nietykalność podczas uniku.
4. Scena areny tylko rysuje stan z sim.gd i zbiera wejścia.
5. Drugi przycisk czaru (Czar 2) i czar Fala. Na razie gracz ma zawsze Pocisk i Falę.
6. Testy GUT w game/tests/: tor Pocisku i Fali w kilku punktach czasu, trafienie i pudło,
   obrażenia, odnowienie, unik z nietykalnością, przycinanie wektora ruchu do długości 1.

Uruchom testy i pokaż wynik. Gra ma działać tak samo jak przed zmianą.
```

**Jak sprawdzić:** wszystkie testy przechodzą, gra działa jak wcześniej, a Fala leci po sinusoidzie.
**Pytanie do nauki:** „Dlaczego symulacja musi mieć stały krok czasu i być deterministyczna?”

---

## P04: strefa, rundy i zawsze zwycięzca (offline)
**Effort:** `high`

```
Przeczytaj CLAUDE.md i docs/ZASADY.md (sekcje 3.2–3.6, 4).

Zadanie (etap P04), nadal offline z manekinem:
1. game/shared/zone.gd: strefa dokładnie według ZASADY.md 3.5 (start w 90 s, kurczenie do 120 s,
   nagła śmierć od 120 s, obrażenia poza i wewnątrz). Dane w game/data/zone.json.
2. Rundy: HP i odnowienia resetują się, mecz do 3 wygranych z maks. 5, ekran wyniku rundy i meczu.
3. Rozstrzyganie jednoczesnej śmierci według ZASADY.md 3.4 (kolejne kryteria, na końcu
   losowanie z ziarnem przekazanym do symulacji).
4. Na arenie: świecący okrąg strefy, przyciemnienie poza nią, ostrzeżenie w 85 s,
   zegar rundy i wynik meczu na górze.
5. Przełącznik debug (np. klawisz F2), który przyspiesza czas walki x10, żeby testować strefę.
6. Testy GUT: promień strefy w 90, 105, 120 i 130 s, obrażenia strefy, wszystkie kryteria
   rozstrzygania remisu, koniec meczu przy 3:0, 3:1 i 3:2.
```

**Jak sprawdzić:** przyspieszony mecz z manekinem zawsze kończy się zwycięzcą, a strefa wygląda czytelnie na telefonie.
**Pytanie do nauki:** „Co się stanie, jeśli obaj gracze zginą w tym samym kroku i nikt nikogo nie trafił?”

---

## P05: serwer i dwóch graczy przez sieć
**Effort:** `high`, najpierw plan

```
Przeczytaj CLAUDE.md i docs/PLAN.md (sekcje 3, 4, 6).

Zadanie (etap P05): pierwszy multiplayer. Najpierw pokaż plan i poczekaj na "ok".
1. Tryb serwera: gdy w argumentach jest --server, gra startuje game/server/server_main.gd zamiast
   menu. TCPServer + WebSocketPeer.accept_stream na porcie z zmiennej PORT (domyślnie 9080).
2. game/shared/protocol.gd: kodowanie i dekodowanie wiadomości z PLAN.md sekcja 6 (JSON) oraz
   walidacja pól (złe dane = błąd, nie crash).
3. Na razie bez kolejki: dwóch pierwszych połączonych graczy od razu dostaje mecz (jedna runda
   wystarczy). Serwer liczy sim.gd 30 razy na sekundę, wysyła snapshot 20 razy na sekundę,
   zdarzenia spell_cast i hit.
4. game/client/net_client.gd: łączy się z adresem z konfiguracji (debug: ws://localhost:9080,
   da się wpisać IP na ekranie startowym), wysyła input 30 razy na sekundę, rysuje przeciwnika
   z interpolacją ok. 100 ms, pociski rysuje lokalnie z funkcji toru z shared/.
5. Własna postać na razie też z serwera (przewidywanie będzie w P12).
6. Serwer: limit 60 wiadomości na sekundę od klienta, przycinanie wektorów, odrzucanie rzutu
   w trakcie odnowienia.
7. Przełącznik sztucznego opóźnienia na serwerze (zmienna FAKE_LAG_MS).
8. Testy GUT dla protocol.gd.

Napisz mi, jak uruchomić serwer i dwóch klientów na jednym komputerze oraz jak wejść z telefonu.
```

**Jak sprawdzić:** telefon i komputer walczą ze sobą, trafienia liczy tylko serwer. Przy `FAKE_LAG_MS=150` przeciwnik nadal porusza się płynnie.
**Pytanie do nauki:** „Dlaczego klient nie wysyła swojej pozycji, tylko wejścia?”

---

## P06: pełny mecz online
**Effort:** `high`

```
Przeczytaj CLAUDE.md, docs/ZASADY.md (sekcje 3.1–3.8) i docs/PLAN.md (sekcja 5).

Zadanie (etap P06):
1. game/server/matchmaker.gd: kolejka pvp, łączenie w pary, propozycja bota po 30 s
   (na razie tylko komunikat, bot będzie w P07).
2. game/server/match_room.gd: maszyna stanów z PLAN.md sekcja 5, z czasami z ZASADY.md.
   Każdy mecz to osobny pokój, serwer obsługuje wiele pokoi naraz.
3. Wybór 2 czarów (ZASADY.md 3.3): na razie wszyscy mają Pocisk i Falę, więc faza trwa 3 s
   i pozwala zamienić czary miejscami. Wybory ujawniane naraz.
4. Rozłączenie i powrót w 15 s z tym samym identyfikatorem, potem walkower (ZASADY.md 3.7).
5. Limity z ZASADY.md 3.8: maks. 50 meczów, 15 minut na mecz, AFK 30 s, 200 w kolejce,
   komunikat "Serwer pełny".
6. Ekrany klienta: menu (Walcz i zwyciężaj → wybór trybu), kolejka z licznikiem czasu,
   wybór czarów, arena, wynik rundy, wynik meczu.
7. Testy GUT dla match_room.gd: przejścia stanów, koniec meczu, walkower, limit czasu meczu.
```

**Jak sprawdzić:** dwa okna i telefon. Pełny mecz do 3 wygranych działa, a zamknięcie karty u jednego gracza daje walkower po 15 s.
**Pytanie do nauki:** „Jak serwer obsługuje wiele meczów naraz w jednym procesie?”

---

## P07: bot
**Effort:** `medium`

```
Przeczytaj CLAUDE.md i docs/ZASADY.md (sekcja 3.1, Walka z botem).

Zadanie (etap P07): game/server/bot.gd.
1. Bot to "gracz" w match_room, który co tick tworzy takie same wejścia jak człowiek
   (move, aim, cast1, cast2, dash). Żadnych skrótów w symulacji.
2. Zachowanie z ZASADY.md: średni dystans, celowanie z wyprzedzeniem z losowym błędem,
   unik przed częścią pocisków, ucieczka do środka, gdy działa strefa.
3. Tryb "Walka z botem" w menu oraz przejście z kolejki po 30 s.
4. Skrypt testu obciążenia: uruchamia N meczów bot kontra bot na serwerze i co 5 s wypisuje
   liczbę meczów, czas jednego ticku i zużycie pamięci.

Na końcu uruchom test obciążenia dla 10 i 50 meczów i pokaż mi wyniki.
```

**Jak sprawdzić:** walka z botem jest wygrywalna, ale nie za łatwa. Test obciążenia pokazuje, czy limit 50 meczów ma zapas.
**Pytanie do nauki:** „Dlaczego bot wysyła wejścia, zamiast od razu zmieniać swoją pozycję?”

---

## P08: baza SQLite na serwerze
**Effort:** `xhigh`, najpierw plan

```
Przeczytaj CLAUDE.md, docs/ZASADY.md (sekcje 2, 7, 8) i docs/PLAN.md (sekcje 7 i 8).

Zadanie (etap P08): warstwa bazy danych na serwerze, na razie bez podłączania do gry.
Najpierw pokaż mi plan i poczekaj na "ok".

1. Dodaj addon godot-sqlite w wersji zgodnej z Godot 4.7. Sprawdź, że działa na Windows
   (u mnie) i na Linuksie (serwer w Dockerze). Wyłącz addon z presetu eksportu Web.
2. game/server/db/migrations/001_init.sql: tabele z PLAN.md sekcja 7 (z CHECK gold >= 0,
   kluczami obcymi i indeksami na token_hash i gold_ledger(player_id, created_at)).
   Migracje uruchamiane przy starcie serwera według schema_version.
3. game/server/db/db.gd: jedyne miejsce z SQL. Funkcje create_player, find_player_by_token,
   get_profile, buy_spell, record_match z PLAN.md sekcja 7. PRAGMA z PLAN.md. Tylko zapytania
   z parametrami. buy_spell i record_match w BEGIN IMMEDIATE ... COMMIT, ROLLBACK przy błędzie.
4. Token: 32 losowe bajty z Crypto, do bazy tylko hash SHA-256. Walidacja nicku
   (3–16 znaków, litery, cyfry, _).
5. record_match liczy złoto według ZASADY.md 7: kwoty pvp i bot, +za rundy, mecz < 20 s = 0,
   limit 1000 dziennie, z tego maks. 300 z botów (dzień liczony od północy czasu polskiego).
6. Testy GUT na tymczasowym pliku bazy: nowe konto ma 0 złota i 2 czary, zły token nie
   znajduje gracza, zakup bez złota się nie udaje, ten sam czar 2 razy nie pobiera złota 2 razy,
   złoto nie spada poniżej 0, limity dzienne i limit z botów działają, migracje uruchomione
   drugi raz nic nie psują.
```

**Jak sprawdzić:** wszystkie testy przechodzą. Otwórz plik bazy z testu w DB Browser for SQLite i obejrzyj tabele.
**Pytanie do nauki:** „Po co transakcja przy zakupie i dlaczego w bazie trzymamy hash tokenu, a nie sam token?”

---

## P09: konta w grze i złoto po meczu
**Effort:** `high`

```
Przeczytaj CLAUDE.md, docs/ZASADY.md (sekcja 2) i docs/PLAN.md (sekcje 3, 6, 7).

Zadanie (etap P09): podłącz bazę z P08 do gry.
1. game/server/accounts.gd: obsługa register, hello, profile_get z PLAN.md sekcja 6.
   Przed hello/register serwer przyjmuje tylko ping. Limit nowych kont z ZASADY.md 2
   (adres IP z nagłówka X-Forwarded-For od Caddy, jeśli da się go odczytać, inaczej z połączenia).
2. game/client/session.gd: przy pierwszym wejściu ekran z polem na nick i register,
   zapis tokenu w user:// (w przeglądarce to trwała pamięć strony), potem zawsze hello.
   Zły albo usunięty token: komunikat i propozycja nowego konta.
3. Menu: nick i złoto w rogu.
4. Wybór czarów na serwerze sprawdza, czy gracz ma te czary.
5. Po MATCH_END serwer wywołuje record_match poza krokiem symulacji, a klient pokazuje
   zdobyte złoto na ekranie wyniku.
6. Ścieżka bazy ze zmiennej DB_PATH (domyślnie data/game.db). Folder data/ w .gitignore.
7. Testy GUT dla accounts.gd: wiadomość przed hello jest odrzucona, register + hello działa,
   zły token jest odrzucony.
```

**Jak sprawdzić:** po meczu złoto rośnie i zostaje po restarcie serwera i po odświeżeniu strony.
**Pytanie do nauki:** „Skąd serwer wie, który gracz się łączy, i co się stanie, gdy ktoś zgadnie token?”

---

## P10: sklep i dwa nowe czary
**Effort:** `medium`

```
Przeczytaj CLAUDE.md i docs/ZASADY.md (sekcje 3.3, 6, 8).

Zadanie (etap P10):
1. Czary Zygzak i Wir w game/shared/spells/ (Wir: łuk i wybuch w promieniu), dane w spells.json,
   testy GUT torów i wybuchu.
2. Ekran "Sklep Magicznych Ataków" jak w szkicu: 4 kafelki z rysunkiem toru lotu (_draw),
   panel z opisem i statystykami po prawej, przycisk Kup (aktywny tylko gdy stać i nie mam).
3. Zakup przez wiadomości shop_get, buy i buy_result z PLAN.md sekcja 6 (serwer używa
   db.buy_spell). Przycisk blokuje się do odpowiedzi z tym samym request_id.
4. Wybór czarów przed rundą (ZASADY.md 3.3): przy 3+ czarach prawdziwy wybór 2 z kolekcji, 15 s.
5. Zaktualizuj docs/ZASADY.md, jeśli coś zmieniłeś w liczbach.
```

**Jak sprawdzić:** kupiony czar pojawia się w wyborze przed rundą, a szybkie dwukrotne kliknięcie „Kup” nie pobiera złota dwa razy.
**Pytanie do nauki:** „Dlaczego zakup musi być jedną transakcją?”

---

## P11: wdrożenie przez internet
**Effort:** `high`, najpierw plan

```
Przeczytaj CLAUDE.md i docs/PLAN.md (sekcje 2, 3, 8).

Zadanie (etap P11): gra dostępna z internetu. Najpierw plan i poczekaj na "ok".
1. deploy/game-server.Dockerfile: eksport serwera Linux (dedicated server, headless) i obraz,
   który go uruchamia. Konfiguracja tylko przez zmienne środowiskowe.
2. deploy/docker-compose.yml: game-server + Caddy. Baza na wolumenie (data/game.db), żeby
   przetrwała aktualizację kontenera. Caddyfile: domena ze zmiennej, automatyczny
   certyfikat, /ws → game-server:9080 z obsługą WebSocket i nagłówkiem X-Forwarded-For.
3. deploy/backup.sh: kopia bazy przez sqlite3 ".backup" do data/backups/ z datą w nazwie,
   trzyma 14 ostatnich. Instrukcja dodania do cron (codziennie w nocy) i pobierania kopii
   na mój komputer. Instrukcja przywracania bazy z kopii.
4. Klient w eksporcie Web (nie debug) łączy się z wss://DOMENA/ws.
5. Instrukcja krok po kroku dla mnie:
   a) test przez Cloudflare Tunnel z mojego komputera (za darmo),
   b) VPS (mikr.us albo Oracle Cloud Free): instalacja Dockera, firewall tylko 22/80/443,
      darmowa domena (np. DuckDNS) albo własna, uruchomienie compose, logi, restart po awarii,
   c) wrzucenie eksportu Web na itch.io (ustawienia strony gry HTML5, rozmiar okna, telefon).
6. Skrypt deploy/update.sh: robi kopię bazy, pobiera nową wersję i restartuje serwer.
```

**Jak sprawdzić:** znajomy z innego miasta gra z Tobą z telefonu na danych komórkowych przez link z itch.io.
**Pytanie do nauki:** „Po co Caddy, skoro serwer gry sam nasłuchuje na porcie?”

---

## P12: płynność ruchu (przewidywanie)
**Effort:** `xhigh`, najpierw plan

```
Przeczytaj CLAUDE.md i docs/PLAN.md (sekcja 4).

Zadanie (etap P12): własna postać ma reagować natychmiast.
Najpierw wyjaśnij mi prostymi słowami, jak zrobisz przewidywanie i poprawkę, i poczekaj na "ok".
1. Przewidywanie po stronie klienta: lokalnie stosuj własne wejścia na kopii symulacji z shared/,
   trzymaj bufor niepotwierdzonych wejść, po snapshocie z ack_seq ustaw stan z serwera
   i zastosuj ponownie niepotwierdzone wejścia.
2. Płynna korekta małych różnic (bez teleportów), teleport tylko przy dużej różnicy.
3. Dostrajanie interpolacji przeciwnika do zmierzonego pingu.
4. Nakładka debug (F3): ping, liczba poprawek na sekundę, rozmiar bufora.
5. Testy GUT dla bufora wejść i ponownego stosowania.

Sprawdź przy FAKE_LAG_MS=0, 150 i 300.
```

**Jak sprawdzić:** przy 150 ms opóźnienia własna postać rusza się bez odczuwalnej zwłoki, bez szarpania.
**Pytanie do nauki:** „Co to jest client-side prediction i reconciliation?”

---

## P13: wygląd i dopracowanie
**Effort:** `low` (oglądasz każdą zmianę i poprawiasz na bieżąco)

```
Przeczytaj CLAUDE.md.

Zadanie (etap P13): dopracowanie bez zmiany zasad gry.
1. Efekty: błysk przy trafieniu, cząsteczki pocisków, drganie ekranu przy wybuchu Wiru, liczby
   obrażeń nad postacią. Mało cząsteczek, bo gra ma działać na słabszych telefonach.
2. Dźwięki: rzut, trafienie, unik, ostrzeżenie strefy, wygrana i przegrana (darmowe pliki
   z licencją CC0, licencje zapisz w docs/LICENCJE.md). Dźwięk włącza się po pierwszym dotknięciu.
3. Ekran ładowania i ekran startowy w stylu szkicu, przycisk pełnego ekranu.
4. Jedna zmiana na raz. Po każdej zrób eksport, żebym sprawdził na telefonie.
```

---

## P14: CI, README i wydanie
**Effort:** `medium`

```
Przeczytaj CLAUDE.md i docs/PLAN.md.

Zadanie (etap P14):
1. .github/workflows/ci.yml: testy GUT w trybie headless (Godot 4.7 na Linuksie, z addonem
   godot-sqlite) przy każdym pushu.
2. README.md po polsku: link "Zagraj teraz" na górze, miejsce na GIF z walki, opis gry,
   diagram architektury i tabela protokołu z docs/PLAN.md, krótkie wyjaśnienie autorytatywnego
   serwera, interpolacji i przewidywania, jak uruchomić lokalnie, technologie,
   notka o tym, w czym pomagało AI, lista rzeczy na wersję 2.
3. Sprawdź repo pod kątem sekretów i plików bazy (.env, *.db, data/) zanim zrobię push.
```

**Jak sprawdzić:** zielony znaczek CI na GitHubie, a README da się zrozumieć bez czytania kodu.

---

## Prompty pomocnicze

**Błąd, którego nie rozumiesz** (`high`):
```
Mam błąd: [opis, co robię, co widzę, treść błędu z konsoli].
Znajdź przyczynę, zanim cokolwiek zmienisz. Pokaż mi przyczynę i propozycję poprawki,
potem napraw i dodaj test, który by ten błąd złapał.
```

**Przegląd etapu w nowej sesji** (`high`, po `/clear`):
```
Przeczytaj CLAUDE.md i docs/PLAN.md. Zrób przegląd kodu etapu [Pxx] względem planu i zasad:
co jest niezgodne z docs/ZASADY.md, czego brakuje do punktu "Gotowe, gdy", jakie są błędy
brzegowe. Nie zmieniaj kodu, tylko wypisz listę od najważniejszych.
```

**Wytłumacz mi kod** (`medium`):
```
Wytłumacz mi prostymi słowami, jak działa [plik albo system], krok po kroku, z odwołaniami
do konkretnych linii. Potem zadaj mi 3 pytania sprawdzające, czy zrozumiałem.
```

**Audyt bezpieczeństwa przed wydaniem** (`max`, raz, na końcu):
```
Przeczytaj CLAUDE.md, docs/ZASADY.md i docs/PLAN.md. Poszukaj sposobów na oszukiwanie
i dziur w zabezpieczeniach: game/server/db (transakcje, SQL injection, wyścigi przy zakupie),
tokeny i rejestracja kont, walidacja każdej wiadomości w game/server, limity, czy baza lub
addon godot-sqlite trafiły do eksportu Web, pliki bazy i sekrety w repo, kopie zapasowe,
nabijanie złota (boty, walkowery, drugie konto). Dla każdego problemu: jak go wykorzystać,
jak groźny jest, jak naprawić. Nie zmieniaj kodu bez mojej zgody.
```
