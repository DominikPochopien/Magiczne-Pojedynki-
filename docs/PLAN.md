# Pojedynek Czarodziejów: plan i architektura

Gra przeglądarkowa 1 na 1. Klient i serwer gry w Godocie 4.7. Konta, złoto i sklep trzyma
serwer gry w bazie SQLite. Serwer działa w Dockerze na tanim VPS. Zasady gry są w `docs/ZASADY.md`.

---

## 1. Zakres MVP (to musi działać, żeby wydać grę na itch.io)

- [ ] Konto gościa (nick + token od serwera)
- [ ] Wybór trybu: walka z graczem (kolejka) albo z botem
- [ ] Wybór 2 czarów przed rundą, mecz do 3 wygranych rund (maks. 5), strefa, brak remisów
- [ ] 2 czary startowe + 2 do kupienia w sklepie
- [ ] Złoto za mecz zapisane w bazie
- [ ] Działa w przeglądarce na telefonie i komputerze, przez internet

Poza MVP (dopiero po wydaniu, zapisuj w `docs/POMYSLY.md`): ranking, przeszkody,
skórki, logowanie e-mailem, gra ze znajomym przez kod pokoju.

---

## 2. Technologie

| Element | Technologia | Dlaczego |
| --- | --- | --- |
| Klient gry | Godot 4.7, eksport Web (jednowątkowy, Compatibility) | Znam Godota, jeden link działa na każdym urządzeniu |
| Serwer gry | Godot 4.7 headless (ten sam projekt, flaga `--server`) | Ten sam kod walki co w kliencie |
| Transport | `WebSocketPeer` + `TCPServer`, wiadomości JSON | Przeglądarka nie ma UDP, WebSocket działa wszędzie |
| Baza | SQLite przez addon godot-sqlite (tylko na serwerze), tryb WAL | Jeden plik, bez osobnej usługi, działa lokalnie bez internetu |
| HTTPS / wss | Caddy (automatyczny certyfikat) | Mniej konfiguracji niż Nginx + certbot |
| Uruchamianie | Docker Compose (serwer gry + Caddy), baza na wolumenie | Ta sama komenda lokalnie i na VPS |
| Kopie zapasowe | Skrypt `backup.sh` z cron (`sqlite3 .backup`) | Codzienna kopia, kilka ostatnich |
| Hosting klienta | itch.io (gra HTML5) | Darmowe, gracze klikają i grają |
| Testy | GUT (Godot), GitHub Actions | Sprawdzanie przy każdym pushu |

Dlaczego nie inne:
- **Unity:** nowy silnik i C#, cięższe buildy WebGL na telefonie.
- **Phaser + Colyseus:** najlepsza alternatywa dla czystego weba, ale zaczynałbym od zera.
- **Nakama:** gotowiec, za mało widać własnej pracy w portfolio.
- **Supabase:** dałby gotowe logowanie, ale to druga usługa do ogarnięcia, wymaga internetu przy pracy lokalnej, a darmowy projekt usypia po tygodniu bez ruchu. SQLite w serwerze gry daje jedno miejsce, które działa zawsze, gdy działa gra.
- **P2P (WebRTC):** gracz mógłby oszukiwać, a część sieci komórkowych blokuje takie połączenia.

---

## 3. Architektura

```
 itch.io (pliki gry HTML5)
        │ pobiera grę
        ▼
 Telefon / komputer (przeglądarka, klient Godot Web)
        │
        │ wss://domena/ws   (walka, konto, profil, sklep: wszystko jednym połączeniem)
        ▼
 VPS: Docker Compose
 ┌───────────────────────────────────────────────┐
 │ Caddy (HTTPS, wss)                            │
 │   └─ /ws → serwer gry                         │
 │ Serwer gry (Godot headless)                   │
 │   pokoje meczów, boty, 30 ticków/s, strefa    │
 │   konta, złoto, sklep  ──►  game.db (SQLite)  │
 └───────────────────────────────────────────────┘
        wolumen: data/game.db  +  data/backups/
```

- Przy pierwszym wejściu klient wysyła `register` z nickiem. Serwer tworzy konto, generuje losowy token (32 bajty), zapisuje w bazie jego hash SHA-256 i oddaje token klientowi. Klient trzyma token w `user://`.
- Przy każdym kolejnym połączeniu klient wysyła `hello` z tokenem. Serwer liczy hash, szuka konta i odsyła profil.
- Złoto zmienia tylko serwer: po meczu (dodaje) i przy zakupie (odejmuje). Wszystko w transakcjach.
- Lokalnie to samo działa na Twoim komputerze: serwer gry z plikiem `data/game.db`, bez internetu.

---

## 4. Jak działa sieć

1. Klient wysyła wejście 30 razy na sekundę: `seq`, ruch, celowanie, `cast1`, `cast2`, `dash`.
2. Serwer liczy świat w stałym kroku 1/30 s: ruch, czary, kolizje, strefa, HP.
3. Serwer wysyła snapshot 20 razy na sekundę: tick, pozycje, HP, odnowienia, promień strefy, `ack_seq`.
4. Czar to jedno zdarzenie `spell_cast` (typ, start, kierunek, tick). Tor lotu liczy ta sama funkcja z `shared/` u klienta i na serwerze. O trafieniu decyduje serwer (`hit`).
5. Przeciwnik jest rysowany ok. 100 ms w przeszłości (interpolacja między snapshotami).
6. Własna postać rusza się od razu (przewidywanie i poprawka po snapshocie). To etap P12.
7. Zapytania do bazy są małe i szybkie, ale nigdy nie mogą zatrzymać pętli walki: zapis wyniku meczu i zakupy wykonuj poza krokiem symulacji.

---

## 5. Stany meczu (serwer, `match_room.gd`)

| Stan | Co się dzieje | Przejście |
| --- | --- | --- |
| `QUEUE` | Czekanie w kolejce (tylko walka z graczem) | Jest drugi gracz → `PICK` |
| `PICK` | Wybór 2 czarów (15 s, przy 2 posiadanych 3 s) | Obaj wybrali albo czas minął → `COUNTDOWN` |
| `COUNTDOWN` | 3, 2, 1 | Po 3 s → `FIGHT` |
| `FIGHT` | Walka; od 90 s strefa, od 120 s nagła śmierć | HP jednego gracza = 0 → `ROUND_END` |
| `ROUND_END` | Wynik rundy (3 s) | Ktoś ma 3 wygrane → `MATCH_END`, inaczej → `PICK` |
| `MATCH_END` | Zapis meczu i złota w bazie, ekran wyniku | Gracze wracają do menu |

---

## 6. Protokół (JSON przez WebSocket)

Konto i sklep:

| Kierunek | Typ | Pola |
| --- | --- | --- |
| klient → serwer | `register` | `nick` |
| klient → serwer | `hello` | `token` |
| klient → serwer | `profile_get` | brak |
| klient → serwer | `shop_get` | brak |
| klient → serwer | `buy` | `spell_id`, `request_id` |
| serwer → klient | `registered` | `token`, `profile` |
| serwer → klient | `welcome` / `profile` | `player_id`, `nick`, `gold`, `owned_spells` |
| serwer → klient | `shop` | lista czarów z cenami i informacją, czy posiadany |
| serwer → klient | `buy_result` | `request_id`, `ok`, `gold`, `owned_spells` albo `error` |

Mecz:

| Kierunek | Typ | Pola |
| --- | --- | --- |
| klient → serwer | `queue_join` / `queue_leave` | `mode`: `pvp` albo `bot` |
| klient → serwer | `pick` | `spell_ids` (2 czary) |
| klient → serwer | `input` | `seq`, `move [x,y]`, `aim [x,y]`, `cast1`, `cast2`, `dash` |
| klient → serwer | `ping` | `t` |
| serwer → klient | `match_found` | `match_id`, `opponent`, `side` |
| serwer → klient | `pick_phase` | `owned_spells`, `deadline` |
| serwer → klient | `round_start` | `round`, `spells` obu graczy, `countdown` |
| serwer → klient | `snapshot` | `tick`, `players [{id, pos, hp, cd1, cd2, cd_dash}]`, `zone_radius`, `ack_seq` |
| serwer → klient | `spell_cast` | `id`, `type`, `owner`, `origin`, `dir`, `tick` |
| serwer → klient | `hit` | `target`, `dmg`, `source` (`spell` albo `zone`) |
| serwer → klient | `round_end` / `match_end` | `winner`, `score`, `gold` |
| serwer → klient | `pong` | `t` |
| serwer → klient | `error` | `code`, `message` |

Każda wiadomość od klienta przed `hello` lub `register`, poza `ping`, kończy się błędem `not_authenticated`.

---

## 7. Baza (SQLite, `game/server/db/`)

Plik bazy: ścieżka ze zmiennej `DB_PATH`. Przy starcie: `PRAGMA journal_mode=WAL`,
`PRAGMA foreign_keys=ON`, `PRAGMA busy_timeout=5000`.

| Tabela | Kolumny |
| --- | --- |
| `schema_version` | `version` |
| `players` | `id` (INTEGER PK), `nick`, `token_hash` (UNIQUE), `gold` (CHECK ≥ 0), `created_at`, `last_seen_at` |
| `owned_spells` | `player_id`, `spell_id`, `acquired_at`, PK (`player_id`, `spell_id`) |
| `matches` | `id`, `mode`, `player_a`, `player_b` (NULL przy bocie), `winner`, `score`, `duration_s`, `created_at` |
| `gold_ledger` | `id`, `player_id`, `amount`, `reason` (`match`, `purchase`), `match_id`, `created_at` |

Ceny i dane czarów są w `game/data/spells.json`, nie w bazie.

Funkcje w `game/server/db/db.gd` (jedyne miejsce z SQL):
- `create_player(nick) -> {id, token}`: tworzy gracza z 0 złota i 2 czarami startowymi.
- `find_player_by_token(token)`: hash SHA-256 i wyszukanie.
- `get_profile(player_id)`: nick, złoto, posiadane czary.
- `buy_spell(player_id, spell_id)`: `BEGIN IMMEDIATE`, sprawdzenie złota i posiadania, odjęcie złota, dopisanie czaru, wpis w `gold_ledger`, `COMMIT`. Przy błędzie `ROLLBACK`.
- `record_match(...)`: zapis meczu i złota według `docs/ZASADY.md` sekcja 7, z limitami dziennymi liczonymi z `gold_ledger`. Jedna transakcja.

Migracje: pliki `game/server/db/migrations/001_init.sql`, `002_...sql`, uruchamiane przy starcie według `schema_version`.

---

## 8. Struktura repozytorium

```
wizard-duel/
├── CLAUDE.md
├── docs/            ZASADY.md, PLAN.md, PROMPTY.md, POMYSLY.md
├── game/            projekt Godot 4.7
│   ├── shared/      logika bez grafiki: sim.gd, spells/, zone.gd, protocol.gd
│   ├── client/      sceny, UI, joysticki, net_client.gd, session.gd
│   ├── server/      server_main.gd, matchmaker.gd, match_room.gd, bot.gd, accounts.gd
│   │   └── db/      db.gd, migrations/
│   ├── data/        spells.json, player.json, zone.json
│   ├── addons/      gut/ (testy), godot-sqlite/ (tylko serwer)
│   └── tests/       testy GUT dla shared/, server/ i db/
├── deploy/          docker-compose.yml, Caddyfile, game-server.Dockerfile, backup.sh, .env.example
├── data/            game.db lokalnie (w .gitignore)
└── .github/workflows/ci.yml
```

---

## 9. Etapy (każdy to jeden prompt z `docs/PROMPTY.md`)

| Etap | Co powstaje | Gotowe, gdy |
| --- | --- | --- |
| P01 | Szkielet repo, projekt Godota, GUT, eksport Web | Pusty projekt otwiera się w przeglądarce telefonu |
| P02 | Arena offline: ruch, joysticki, unik, Pocisk, manekin | Na telefonie da się biegać i trafiać manekina |
| P03 | Logika w `shared/`, 2 czary, testy | Testy torów, kolizji i obrażeń przechodzą |
| P04 | Strefa, rundy, rozstrzyganie remisów (offline) | Pełny mecz do 3 wygranych z manekinem |
| P05 | Serwer headless, WebSocket, dwóch graczy | Telefon i komputer walczą przez serwer w domowym Wi-Fi |
| P06 | Kolejka, stany meczu, wybór czarów, rozłączenie, limity | Pełny mecz online, walkower po 15 s |
| P07 | Bot | Pełny mecz z botem |
| P08 | Baza SQLite na serwerze: tabele, migracje, funkcje, testy | Testy: podwójny zakup i limity złota działają poprawnie |
| P09 | Konta w grze, token, złoto po meczu | Złoto rośnie i zostaje po restarcie serwera i odświeżeniu strony |
| P10 | Sklep + Zygzak i Wir | Kupiony czar jest w wyborze, podwójny klik nie pobiera 2 razy |
| P11 | Docker, wolumen, kopie zapasowe, Caddy, VPS, itch.io | Znajomy gra z telefonu na danych komórkowych |
| P12 | Przewidywanie ruchu, płynność | Brak odczuwalnego opóźnienia własnej postaci |
| P13 | Efekty, dźwięk, ekran startowy, ładowanie | Gra wygląda na skończoną |
| P14 | CI, README, wydanie | Link w CV, testy przy każdym pushu |

---

## 10. Testowanie i ryzyka

- Kilka instancji naraz: w Godocie Debug → Customize Run Instances (serwer + 2 klientów).
- Telefon w domu: eksport Web, `python -m http.server`, telefon w tym samym Wi-Fi, serwer `ws://IP-komputera:9080`.
- Słaby internet: w serwerze przełącznik sztucznego opóźnienia (np. 150 ms) i gubienia wiadomości.
- Ryzyko nr 1: Godot Web na iPhonie. Sprawdzić już w P01 na prawdziwym iPhonie. Trzymać małe tekstury i mało efektów.
- Ryzyko nr 2: utrata pliku bazy. Baza na wolumenie Dockera, codzienna kopia, kopia także poza VPS.
- Ryzyko nr 3: addon godot-sqlite musi działać z Godotem 4.7 na Windows (lokalnie) i Linux (serwer). Sprawdzić na początku P08.
- Zbyt duży zakres: wszystko spoza MVP do `docs/POMYSLY.md`.
