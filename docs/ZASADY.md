# Pojedynek Czarodziejów: zasady gry

Ten plik jest jedynym źródłem prawdy o zasadach. Jeśli zmieniasz liczbę w grze
(`game/data/spells.json`), zmień ją też tutaj w tym samym commicie.

Wersja zasad: 0.3 (MVP)

---

## 1. W skrócie

- Gra 1 na 1 w czasie rzeczywistym, na telefonie w przeglądarce albo na komputerze.
- Dwa tryby: **Walka z graczem** (online) i **Walka z botem**.
- Do każdej rundy bierzesz **2 czary** na dwóch przyciskach. Na start masz **2 czary**.
- Mecz ma do **5 rund**. Wygrywa ten, kto pierwszy wygra **3 rundy**.
- **Nie ma remisów.** Po 90 s walki arena zaczyna się zmniejszać, aż ktoś przegra.
- Za mecz dostajesz **złoto**, za które kupujesz nowe czary w **Sklepie Magicznych Ataków**.
- O wszystkim (ruch, trafienia, HP, strefa, złoto) decyduje **serwer**. Klient tylko pokazuje wynik.

---

## 2. Konto

- Na start gracz podaje **nick**: 3–16 znaków, litery, cyfry i `_`.
- Serwer gry tworzy **konto gościa** i zwraca losowy token. Token jest zapisany w przeglądarce,
  a w bazie serwera tylko jego hash.
- Nowe konta: najwyżej 5 na minutę z jednego adresu IP (ochrona przed zalewaniem bazy).
- Wyczyszczenie danych przeglądarki oznacza utratę konta gościa (w MVP nie ma odzyskiwania).
- Nowe konto dostaje: **0 złota**, czary **Magiczny Pocisk** i **Fala**.

---

## 3. Mecz

### 3.1 Tryby gry

Po naciśnięciu „Walcz i zwyciężaj” gracz wybiera tryb:

| Tryb | Przeciwnik | Złoto | Gdzie działa |
| --- | --- | --- | --- |
| **Walka z graczem** | Prawdziwy gracz z kolejki | Pełne (sekcja 7) | Na serwerze |
| **Walka z botem** | Bot sterowany przez serwer | Zmniejszone (sekcja 7) | Na serwerze, tymi samymi zasadami |

Walka z graczem:

1. Gracz trafia do kolejki.
2. Serwer łączy w parę dwóch pierwszych graczy z kolejki.
3. Jeśli przez **30 s** nikt nie dołączy, gra proponuje przejście do walki z botem
   (gracz może też dalej czekać).

Walka z botem:

- Bot gra na serwerze i używa tej samej symulacji co gracze, więc nie ma żadnych dodatkowych
  zasad ani przewagi. Wysyła takie same wejścia jak gracz (ruch, celowanie, 2 czary, unik).
- Bot zawsze bierze **2 czary startowe** (Magiczny Pocisk i Fala).
- Zachowanie bota w MVP: trzyma średni dystans, celuje z wyprzedzeniem z losowym błędem,
  robi unik przed część pocisków i ucieka do środka, gdy strefa się zmniejsza.
  Jeden poziom trudności (później: łatwy, średni, trudny).
- Walka z botem nie zmienia statystyk wygranych z graczami.

Gracze dostają kolory: **czerwony** (start po lewej) i **niebieski** (start po prawej).
W walce z botem gracz jest zawsze czerwony.

### 3.2 Przebieg

| Faza | Czas | Co się dzieje |
| --- | --- | --- |
| Wybór czarów | 15 s | Każdy wybiera 2 czary ze swojej kolekcji |
| Odliczanie | 3 s | Pokazanie czarów obu graczy, gracze stoją na pozycjach startowych |
| Walka | 0–90 s | Normalna walka na całej arenie |
| Walka: strefa | 90–120 s | Strefa kurczy się do środka areny (sekcja 3.5) |
| Walka: nagła śmierć | od 120 s | Strefa rani wszystkich, aż ktoś spadnie do 0 HP |
| Koniec rundy | 3 s | Wynik rundy, potem znowu wybór czarów |
| Koniec meczu | - | Ekran wyniku i przyznane złoto |

### 3.3 Wybór czarów

- Do rundy bierzesz **2 różne czary** z tych, które posiadasz. Pierwszy trafia na przycisk
  **Czar 1**, drugi na przycisk **Czar 2**. Każdą rundę możesz wybrać inne.
- Gdy masz tylko 2 czary (na start), wybór jest automatyczny: faza wyboru trwa 3 s
  i pozwala tylko zamienić czary miejscami na przyciskach.
- Wybór naprawdę zaczyna się od 3 posiadanych czarów.
- Obaj gracze mogą mieć te same czary.
- Wybory przeciwnika poznajesz dopiero w fazie odliczania (są ujawniane naraz).
- Jeśli nie wybierzesz w 15 s, dostajesz czary z poprzedniej rundy, a w 1. rundzie
  Magiczny Pocisk i Falę.

### 3.4 Kto wygrywa rundę

Każda runda zawsze ma zwycięzcę.

1. Gracz, którego HP spadło do 0, przegrywa rundę.
2. Jeśli obaj spadną do 0 w tym samym kroku serwera, o zwycięstwie decyduje kolejno:
   1. kto zadał więcej obrażeń czarami w tej rundzie,
   2. kto otrzymał mniej obrażeń od strefy w tej rundzie,
   3. kto jako ostatni trafił przeciwnika czarem,
   4. jeśli nadal jest równo (nikt nikogo nie trafił), serwer losuje zwycięzcę.

### 3.5 Zmniejszająca się arena (strefa)

Strefa to koło na środku areny. Poza kołem gracz traci HP. Pociski latają normalnie
także poza strefą.

| Czas walki | Strefa | Obrażenia poza strefą |
| --- | --- | --- |
| 0–90 s | brak (cała arena bezpieczna) | 0 |
| 90 s | pojawia się koło, które obejmuje całą arenę (promień 740) | 5 HP/s |
| 90–120 s | promień maleje równo z 740 do 90 | 5 HP/s, od 105 s 10 HP/s |
| od 120 s (nagła śmierć) | promień 90, dalej maleje do 0 w ciągu 10 s | 10 HP/s, a wewnątrz strefy też 10 HP/s |

- Gracz widzi granicę strefy jako świecący okrąg, a obszar poza nią jest przyciemniony.
- 5 s przed startem strefy (w 85. sekundzie) pojawia się ostrzeżenie „Arena się zmniejsza!”.
- W nagłej śmierci obrażenia dostają obaj gracze, więc runda kończy się najpóźniej
  po kilku sekundach. Zasady z 3.4 rozstrzygają przypadek, w którym obaj padną naraz.

### 3.6 Kto wygrywa mecz

- Mecz ma najwyżej **5 rund**. Wygrywa ten, kto pierwszy ma **3 wygrane rundy**
  (np. 3:0, 3:1, 3:2). Mecz kończy się od razu, gdy ktoś zdobędzie 3. wygraną.
- Rundy nie kończą się remisem, więc mecz też zawsze ma zwycięzcę.
- Najdłuższy możliwy mecz: 5 × (15 s wyboru + 3 s odliczania + ok. 130 s walki + 3 s przerwy)
  = około **13 minut**.

### 3.7 Rozłączenie

- Walka z graczem: rozłączony gracz ma **15 s** na powrót. W tym czasie runda jest wstrzymana.
  Po 15 s przeciwnik wygrywa mecz **walkowerem**, a gracz, który wyszedł, nie dostaje złota.
- Walka z botem: rozłączenie na dłużej niż 15 s kończy mecz bez złota.

### 3.8 Limity serwera

Obciążenie serwera zależy od tego, **ile meczów trwa naraz**, a nie od długości rundy:
każdy trwający mecz kosztuje tyle samo w każdej sekundzie. Dlatego dłuższe rundy są
bezpieczne, jeśli pilnujemy poniższych limitów.

| Limit | Wartość | Co się dzieje po przekroczeniu |
| --- | --- | --- |
| Mecze trwające naraz (gracze + boty) | 50 (do zmiany w konfiguracji) | Nowy gracz widzi „Serwer pełny, spróbuj za chwilę” |
| Twardy limit długości meczu | 15 minut | Serwer kończy mecz: wygrywa gracz z większą liczbą wygranych rund, przy równej liczbie zasady z 3.4 liczone dla całego meczu |
| Brak wejść od gracza (AFK) | 30 s w fazie walki | Gracz przegrywa rundę |
| Gracze w kolejce | 200 | Kolejne osoby widzą „Serwer pełny” |
| Wiadomości od jednego klienta | maks. 60 na sekundę | Nadmiar jest odrzucany |

Limit 50 meczów jest ustawiony z dużym zapasem na najtańszy VPS i trzeba go zmierzyć
testem obciążenia (boty grające ze sobą), zanim się go podniesie.

---

## 4. Postać i arena

| Parametr | Wartość |
| --- | --- |
| Rozmiar areny (jednostki gry) | 1280 × 720 |
| HP na start rundy | 100 |
| Promień postaci | 24 |
| Prędkość ruchu | 220 jednostek/s |
| Unik: dystans | 160 jednostek w 0,15 s |
| Unik: odnowienie | 3 s |
| Unik: nietykalność | przez czas trwania uniku (0,15 s), nie chroni przed strefą |

- Ściany areny zatrzymują postacie. Czar, który dotknie ściany, znika (Wir wybucha).
- Gracze nie blokują się nawzajem (mogą przez siebie przechodzić).
- HP, odnowienia i strefa resetują się na początku każdej rundy.

---

## 5. Sterowanie

| Akcja | Telefon | Komputer |
| --- | --- | --- |
| Ruch | Lewy joystick | WASD |
| Celowanie | Przeciągnij joystick czaru | Mysz |
| Czar 1 | Duży joystick po prawej: przeciągnij i puść (krótkie stuknięcie = rzut w stronę przeciwnika) | Lewy przycisk myszy |
| Czar 2 | Mniejszy joystick nad dużym, działa tak samo | Prawy przycisk myszy |
| Unik | Przycisk obok lewego joysticka | Spacja |

- Każdy czar ma własne odnowienie. Przyciski pokazują pozostały czas odnowienia.
- Rzut jest możliwy tylko wtedy, gdy dany czar nie jest w trakcie odnowienia.
- Unik idzie w kierunku ruchu, a gdy gracz stoi, w kierunku celowania.

---

## 6. Czary

Każdy czar to pocisk o innym torze lotu. Tor jest liczony tak samo na serwerze i u klienta,
ale o trafieniu decyduje tylko serwer.

| Czar | Tor lotu | Obrażenia | Prędkość | Odnowienie | Zasięg | Jak zdobyć |
| --- | --- | --- | --- | --- | --- | --- |
| Magiczny Pocisk | prosto | 18 | 600 | 0,6 s | 700 | na start |
| Fala | sinusoida, amplituda 40, długość fali 160 | 22 | 450 | 0,9 s | 650 | na start |
| Zygzak | łamana, zmiana kierunku co 80 jednostek, wychylenie 35 | 15 | 750 | 0,5 s | 750 | sklep, 300 złota |
| Wir | łuk (skręca o 60° w trakcie lotu), na końcu wybuch | 28 w promieniu 70 | 350 | 1,6 s | 500 | sklep, 500 złota |

Kafelki w sklepie (wg szkicu): linia prosta = Magiczny Pocisk, zygzak = Zygzak,
fala = Fala, łuk z kółkiem na końcu = Wir.

Zasady wspólne:

- Pocisk znika po trafieniu, po dotknięciu ściany albo po przeleceniu zasięgu.
- **Wir** wybucha przy trafieniu, przy ścianie i na końcu zasięgu. Wybuch rani tylko przeciwnika.
- Pociski nie zderzają się ze sobą.
- Nie da się trafić samego siebie.
- Obrażenia nie mają losowości (żadnych trafień krytycznych w MVP).
- Liczby są startowe i zostaną zbalansowane po pierwszych testach (dwa czary naraz
  mogą wymagać obniżenia obrażeń).

---

## 7. Złoto

Wartości są startowe. Ich celem jest to, żeby od początku dało się grać i kupować czary.
Balans przyjdzie po testach.

| Wynik meczu | Walka z graczem | Walka z botem |
| --- | --- | --- |
| Wygrana | 100 | 30 |
| Wygrana walkowerem | 100 | nie dotyczy |
| Przegrana | 25 | 0 |
| Wyjście z meczu (rozłączenie bez powrotu) | 0 | 0 |
| Każda wygrana runda (także w przegranym meczu) | +10 | +5 |

Ochrona przed nabijaniem złota:

- Mecz krótszy niż **20 s** łącznie nie daje złota (także walkower).
- Limit **1000 złota dziennie** na konto (reset o północy czasu polskiego).
- Z tego limitu najwyżej **300 złota dziennie** może pochodzić z walk z botem.
- Złoto przyznaje wyłącznie serwer gry po zakończonym meczu. Klient nie ma żadnej wiadomości,
  która dodaje złoto. Jedyna wiadomość, która je zmienia, to zakup czaru (odejmuje złoto).

---

## 8. Sklep Magicznych Ataków

- Sklep pokazuje kafelki czarów z rysunkiem toru lotu. Kliknięcie kafelka pokazuje opis
  i statystyki w panelu po prawej.
- Kupno: przycisk „Kup” jest aktywny, gdy masz dość złota i nie masz jeszcze tego czaru.
- Kupiony czar jest Twój na zawsze i od razu pojawia się w wyborze przed rundą.
- Zakup jest jedną transakcją w bazie: sprawdzenie złota, odjęcie złota i dopisanie czaru
  dzieją się razem albo wcale. Podwójne kliknięcie nie może pobrać złota dwa razy.
- W MVP nie ma zwrotów ani sprzedaży czarów.

---

## 9. Uczciwa gra

- Klient wysyła tylko wejścia (ruch, celowanie, czar 1, czar 2, unik). Pozycje, trafienia, HP,
  strefę i złoto liczy serwer.
- Serwer odrzuca wejścia, które przychodzą częściej niż 60 razy na sekundę, i ignoruje rzut,
  gdy czar jest w odnowieniu.
- Kierunek ruchu i celowania jest przycinany do długości 1 (nie da się biegać szybciej).
- Losowanie zwycięzcy (3.4, punkt 4) robi serwer, nigdy klient.

---

## 10. Do zbalansowania po testach

- Obrażenia i odnowienia czarów przy dwóch czarach naraz.
- Złoto za walki z graczem i z botem oraz ceny w sklepie.
- Tempo zmniejszania się strefy i jej obrażenia.
- Na później: ranking (ELO) i osobna kolejka rankingowa.

---

## 11. Historia zmian zasad

| Wersja | Zmiana |
| --- | --- |
| 0.3.2 | Konta i złoto w bazie SQLite na serwerze gry, limit nowych kont |
| 0.3.1 | Konta i złoto w Supabase |
| 0.3 | 2 czary na rundę (Czar 1 i Czar 2). Zmniejszająca się strefa od 90 s i nagła śmierć od 120 s. Brak remisów w rundach i meczach. Złoto do balansu później |
| 0.2 | Tryby: walka z graczem i walka z botem. Mecz do 3 wygranych rund z 5. Runda 120 s zamiast 60 s. Limity serwera. Złoto za walki z botem |
| 0.1 | Pierwsza wersja zasad do MVP |
