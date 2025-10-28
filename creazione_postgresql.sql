-- ================================================================================
-- SCRIPT DI CREAZIONE DATABASE MUSICOMEGA (PostgreSQL per Supabase)
-- Esame di Stato 2025 - ITSI Sistemi Informativi Aziendali
-- ================================================================================
-- Questo script crea tutte le tabelle necessarie per il sistema di streaming
-- musicale MusicOmega - Convertito per PostgreSQL
-- ================================================================================

-- Rimuove tutte le tabelle esistenti dal database per garantire una partenza pulita.
-- Utilizza IF EXISTS per evitare errori se le tabelle non esistono ancora.
-- L'ordine segue le dipendenze delle foreign key (tabelle dipendenti prima di quelle indipendenti).
-- Necessario per eseguire lo script multiple volte senza conflitti di creazione.
-- Attenzione: questa operazione cancella tutti i dati presenti nel database.

DROP TABLE IF EXISTS ASCOLTO;
DROP TABLE IF EXISTS CONTIENE_BRANO;
DROP TABLE IF EXISTS PLAYLIST;
DROP TABLE IF EXISTS BRANO;
DROP TABLE IF EXISTS ALBUM;
DROP TABLE IF EXISTS GENERE;
DROP TABLE IF EXISTS ARTISTA;
DROP TABLE IF EXISTS UTENTE;

-- ================================================================================
-- TABELLA UTENTE
-- Contiene i dati degli utenti registrati a MusicOmega
-- ================================================================================

-- Questa tabella memorizza i profili dei clienti con informazioni personali e di contratto.
-- ID_Utente è la chiave primaria autoincrementale che identifica univocamente ogni utente.
-- Email è UNIQUE per garantire un solo account per indirizzo email.
-- Scadenza_Contratto traccia la data di fine abbonamento (importante per fatturazione).
-- Data_Registrazione e flag Attivo consentono di monitorare il ciclo di vita dell'utente.

CREATE TABLE UTENTE (
    ID_Utente SERIAL PRIMARY KEY,
    Nome VARCHAR(50) NOT NULL,
    Cognome VARCHAR(50) NOT NULL,
    Nazionalità VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Scadenza_Contratto DATE NOT NULL,
    Data_Registrazione TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Attivo BOOLEAN DEFAULT true
);

CREATE INDEX IDX_UTENTE_EMAIL ON UTENTE(Email);
CREATE INDEX IDX_UTENTE_SCADENZA ON UTENTE(Scadenza_Contratto);

-- ================================================================================
-- TABELLA ARTISTA
-- Contiene i dati degli artisti del catalogo
-- ================================================================================

-- Questa tabella memorizza le informazioni degli artisti musicali presenti nel catalogo.
-- ID_Artista è la chiave primaria che identifica univocamente ogni artista.
-- Nome è UNIQUE per evitare duplicati (stesso artista registrato più volte).
-- Note_Biografiche fornisce dettagli sulla storia e carriera dell'artista.
-- Nazionalità e flag Attivo permettono di filtrare e gestire il catalogo degli artisti.

CREATE TABLE ARTISTA (
    ID_Artista SERIAL PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL UNIQUE,
    Note_Biografiche TEXT,
    Nazionalità VARCHAR(50),
    Data_Inserimento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Attivo BOOLEAN DEFAULT true
);

CREATE INDEX IDX_ARTISTA_NOME ON ARTISTA(Nome);

-- ================================================================================
-- TABELLA GENERE
-- Contiene i generi musicali disponibili
-- ================================================================================

-- Questa tabella cataloga i generi musicali disponibili sulla piattaforma.
-- ID_Genere è la chiave primaria che identifica univocamente ogni genere.
-- Nome è UNIQUE per evitare duplicati di generi (es. "Rock" registrato una sola volta).
-- Descrizione fornisce informazioni sul tipo di musica e caratteristiche del genere.
-- Questa tabella consente di organizzare e categorizzare il catalogo musicale.

CREATE TABLE GENERE (
    ID_Genere SERIAL PRIMARY KEY,
    Nome VARCHAR(50) NOT NULL UNIQUE,
    Descrizione TEXT,
    Data_Inserimento TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IDX_GENERE_NOME ON GENERE(Nome);

-- ================================================================================
-- TABELLA ALBUM
-- Contiene gli album con relativi metadati
-- ================================================================================

-- Questa tabella memorizza le informazioni degli album musicali nel catalogo.
-- ID_Album è la chiave primaria che identifica univocamente ogni album.
-- ID_Artista è una foreign key che collega l'album all'artista proprietario (relazione 1:N).
-- Data_Pubblicazione traccia quando l'album è stato ufficialmente rilasciato.
-- Immagine_Copertina memorizza l'artwork dell'album in formato binario (BYTEA).

CREATE TABLE ALBUM (
    ID_Album SERIAL PRIMARY KEY,
    Titolo VARCHAR(150) NOT NULL,
    Data_Pubblicazione DATE NOT NULL,
    Immagine_Copertina BYTEA,
    ID_Artista INT NOT NULL,
    Data_Inserimento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Attivo BOOLEAN DEFAULT true,
    FOREIGN KEY (ID_Artista) REFERENCES ARTISTA(ID_Artista) ON DELETE CASCADE
);

CREATE INDEX IDX_ALBUM_ARTISTA ON ALBUM(ID_Artista);
CREATE INDEX IDX_ALBUM_TITOLO ON ALBUM(Titolo);
CREATE INDEX IDX_ALBUM_DATA_PUB ON ALBUM(Data_Pubblicazione);

-- ================================================================================
-- TABELLA BRANO
-- Contiene i singoli brani musicali
-- ================================================================================

-- Questa tabella memorizza i singoli brani del catalogo musicale con tutti i metadati.
-- ID_Brano è la chiave primaria che identifica univocamente ogni brano.
-- Foreign keys verso ARTISTA, GENERE e ALBUM stabiliscono le relazioni con altre entità.
-- Durata è espressa in secondi per permettere calcoli temporali nei report.
-- URL_Audio è UNIQUE per evitare duplicati e contiene il percorso del file audio.

CREATE TABLE BRANO (
    ID_Brano SERIAL PRIMARY KEY,
    Titolo VARCHAR(150) NOT NULL,
    Durata INT NOT NULL,  -- Durata in secondi
    Data_Pubblicazione DATE NOT NULL,
    URL_Audio VARCHAR(255) NOT NULL UNIQUE,
    ID_Artista INT NOT NULL,
    ID_Genere INT NOT NULL,
    ID_Album INT,
    Num_Ascolti INT DEFAULT 0,
    Data_Inserimento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Attivo BOOLEAN DEFAULT true,
    FOREIGN KEY (ID_Artista) REFERENCES ARTISTA(ID_Artista) ON DELETE CASCADE,
    FOREIGN KEY (ID_Genere) REFERENCES GENERE(ID_Genere),
    FOREIGN KEY (ID_Album) REFERENCES ALBUM(ID_Album) ON DELETE SET NULL
);

CREATE INDEX IDX_BRANO_TITOLO ON BRANO(Titolo);
CREATE INDEX IDX_BRANO_ARTISTA ON BRANO(ID_Artista);
CREATE INDEX IDX_BRANO_GENERE ON BRANO(ID_Genere);
CREATE INDEX IDX_BRANO_ALBUM ON BRANO(ID_Album);
CREATE INDEX IDX_BRANO_DATA_PUB ON BRANO(Data_Pubblicazione);
CREATE INDEX IDX_BRANO_ASCOLTI ON BRANO(Num_Ascolti);

-- ================================================================================
-- TABELLA PLAYLIST
-- Contiene le playlist create dagli utenti
-- ================================================================================

-- Questa tabella memorizza le playlist personalizzate create dagli utenti.
-- ID_Playlist è la chiave primaria che identifica univocamente ogni playlist.
-- ID_Utente è una foreign key che collega la playlist al proprietario (relazione 1:N).
-- Pubblica indica se la playlist è visibile ad altri utenti (pubblica) o privata.
-- Data_Creazione e Data_Modifica tracciano il ciclo di vita della playlist.

CREATE TABLE PLAYLIST (
    ID_Playlist SERIAL PRIMARY KEY,
    Titolo VARCHAR(150) NOT NULL,
    Data_Creazione TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Data_Modifica TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Utente INT NOT NULL,
    Pubblica BOOLEAN DEFAULT false,  -- false = privata, true = pubblica
    Descrizione TEXT,
    FOREIGN KEY (ID_Utente) REFERENCES UTENTE(ID_Utente) ON DELETE CASCADE
);

CREATE INDEX IDX_PLAYLIST_UTENTE ON PLAYLIST(ID_Utente);
CREATE INDEX IDX_PLAYLIST_TITOLO ON PLAYLIST(Titolo);
CREATE INDEX IDX_PLAYLIST_DATA_CREAZIONE ON PLAYLIST(Data_Creazione);

-- ================================================================================
-- TABELLA CONTIENE_BRANO (Relazione M:N tra PLAYLIST e BRANO)
-- Specifica quali brani sono contenuti in ogni playlist
-- ================================================================================

-- Questa tabella implementa la relazione many-to-many (M:N) tra PLAYLIST e BRANO.
-- La chiave primaria è composita (ID_Playlist, ID_Brano) per evitare duplicati.
-- Posizione indica l'ordine sequenziale dei brani all'interno della playlist.
-- Data_Aggiunta traccia quando il brano è stato aggiunto alla playlist.
-- Questa struttura consente a un brano di essere in multiple playlist con posizioni diverse.

CREATE TABLE CONTIENE_BRANO (
    ID_Playlist INT NOT NULL,
    ID_Brano INT NOT NULL,
    Posizione INT NOT NULL,  -- Posizione del brano nella playlist
    Data_Aggiunta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ID_Playlist, ID_Brano),
    FOREIGN KEY (ID_Playlist) REFERENCES PLAYLIST(ID_Playlist) ON DELETE CASCADE,
    FOREIGN KEY (ID_Brano) REFERENCES BRANO(ID_Brano) ON DELETE CASCADE
);

CREATE INDEX IDX_CONTIENE_BRANO_BRANO ON CONTIENE_BRANO(ID_Brano);
CREATE INDEX IDX_CONTIENE_BRANO_POSIZIONE ON CONTIENE_BRANO(ID_Playlist, Posizione);

-- ================================================================================
-- TABELLA ASCOLTO
-- Registra ogni ascolto di un brano da parte di un utente
-- ================================================================================

-- Questa tabella traccia ogni singolo evento di ascolto sulla piattaforma.
-- ID_Ascolto è la chiave primaria che identifica univocamente ogni evento.
-- Foreign keys verso UTENTE e BRANO registrano chi ha ascoltato cosa.
-- Data_Ascolto traccia quando l'evento di ascolto è avvenuto (utile per analisi temporali).
-- Mi_Piace e Completato sono flag booleani che registrano il comportamento dell'utente durante l'ascolto.

CREATE TABLE ASCOLTO (
    ID_Ascolto SERIAL PRIMARY KEY,
    ID_Utente INT NOT NULL,
    ID_Brano INT NOT NULL,
    Data_Ascolto TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Durata_Ascolto INT,  -- Secondi di ascolto effettivo
    Mi_Piace BOOLEAN DEFAULT false,  -- true = like, false = non mi piace / neutro
    Completato BOOLEAN DEFAULT false,  -- true se brano ascoltato completamente
    FOREIGN KEY (ID_Utente) REFERENCES UTENTE(ID_Utente) ON DELETE CASCADE,
    FOREIGN KEY (ID_Brano) REFERENCES BRANO(ID_Brano) ON DELETE CASCADE
);

CREATE INDEX IDX_ASCOLTO_UTENTE ON ASCOLTO(ID_Utente);
CREATE INDEX IDX_ASCOLTO_BRANO ON ASCOLTO(ID_Brano);
CREATE INDEX IDX_ASCOLTO_DATA ON ASCOLTO(Data_Ascolto);
CREATE INDEX IDX_ASCOLTO_MI_PIACE ON ASCOLTO(Mi_Piace);
CREATE INDEX IDX_ASCOLTO_UTENTE_DATA ON ASCOLTO(ID_Utente, Data_Ascolto);

-- ================================================================================
-- DATI DI ESEMPIO (OPTIONAL - Commentare se non necessari)
-- ================================================================================

-- Questa sezione inserisce dati di test nel database per scopi dimostrativi.
-- Include generi musicali, artisti, album, brani, utenti, playlist e ascolti.
-- I dati sono realistici e coerenti (es. brani collegati ai loro album e artisti).
-- Utile per testare le query e dimostrare il funzionamento del sistema.
-- È possibile commentare questa sezione se si desidera un database completamente vuoto.

-- Inserimento generi
INSERT INTO GENERE (Nome, Descrizione) VALUES
    ('Rock', 'Musica rock classica e moderna'),
    ('Pop', 'Musica pop contemporanea'),
    ('Jazz', 'Jazz e musica jazzistica'),
    ('Classica', 'Musica classica e sinfonica'),
    ('Hip-Hop', 'Hip-hop e rap'),
    ('Elettronica', 'Musica elettronica e dance'),
    ('R&B', 'Rhythm and Blues'),
    ('Latino', 'Musica latina e spagnola'),
    ('Indie', 'Indie rock e alternativo'),
    ('Synthwave', 'Synthwave e retrowave');

-- Inserimento artisti
INSERT INTO ARTISTA (Nome, Note_Biografiche, Nazionalità) VALUES
    ('Queen', 'Leggendaria band di rock britannica', 'Regno Unito'),
    ('Led Zeppelin', 'Pionieri del rock e heavy metal', 'Regno Unito'),
    ('The Weeknd', 'Artista canadese di R&B e pop', 'Canada'),
    ('Eagles', 'Band americana di rock classico', 'USA'),
    ('John Lennon', 'Membro dei Beatles, artista solista', 'Regno Unito'),
    ('David Bowie', 'Leggenda del rock e innovatore musicale', 'Regno Unito'),
    ('Prince', 'Artista multitalentato di funk e pop', 'USA'),
    ('Michael Jackson', 'Il re del pop', 'USA'),
    ('Beatles', 'La band più importante della storia', 'Regno Unito'),
    ('Pink Floyd', 'Pionieri del rock progressivo', 'Regno Unito');

-- Inserimento album
INSERT INTO ALBUM (Titolo, Data_Pubblicazione, ID_Artista) VALUES
    ('A Night at the Opera', '1975-10-21', 1),
    ('IV (Zoso)', '1971-11-08', 2),
    ('After Hours', '2019-03-22', 3),
    ('Hotel California', '1976-12-08', 4),
    ('Imagine', '1971-09-09', 5),
    ('The Rise and Fall of Ziggy Stardust', '1972-06-16', 6),
    ('Purple Rain', '1984-06-25', 7),
    ('Thriller', '1982-11-30', 8),
    ('Abbey Road', '1969-09-26', 9),
    ('The Wall', '1979-11-30', 10);

-- Inserimento brani
INSERT INTO BRANO (Titolo, Durata, Data_Pubblicazione, URL_Audio, ID_Artista, ID_Genere, ID_Album, Num_Ascolti) VALUES
    ('Bohemian Rhapsody', 355, '1975-10-31', 'audio/bohemian_rhapsody.mp3', 1, 1, 1, 45230),
    ('Stairway to Heaven', 482, '1971-11-08', 'audio/stairway_to_heaven.mp3', 2, 1, 2, 38105),
    ('Blinding Lights', 200, '2019-11-29', 'audio/blinding_lights.mp3', 3, 6, 3, 51670),
    ('Hotel California', 391, '1976-12-08', 'audio/hotel_california.mp3', 4, 1, 4, 42890),
    ('Imagine', 183, '1971-10-11', 'audio/imagine.mp3', 5, 2, 5, 55340),
    ('Space Oddity', 301, '1969-07-11', 'audio/space_oddity.mp3', 6, 1, 6, 33450),
    ('When Doves Cry', 325, '1984-04-16', 'audio/when_doves_cry.mp3', 7, 7, 7, 29870),
    ('Billie Jean', 294, '1983-01-02', 'audio/billie_jean.mp3', 8, 2, 8, 48920),
    ('Come Together', 259, '1969-09-26', 'audio/come_together.mp3', 9, 1, 9, 37650),
    ('Comfortably Numb', 396, '1979-11-30', 'audio/comfortably_numb.mp3', 10, 1, 10, 41200);

-- Inserimento utenti
INSERT INTO UTENTE (Nome, Cognome, Nazionalità, Email, Scadenza_Contratto) VALUES
    ('Anton', 'Rossi', 'Italia', 'anton.rossi@email.com', '2025-12-31'),
    ('Maria', 'Bianchi', 'Italia', 'maria.bianchi@email.com', '2026-06-30'),
    ('Marco', 'Verdi', 'Italia', 'marco.verdi@email.com', '2025-09-15'),
    ('Francesca', 'Neri', 'Italia', 'francesca.neri@email.com', '2026-03-20'),
    ('Luca', 'Ferrari', 'Italia', 'luca.ferrari@email.com', '2025-11-10');

-- Inserimento playlist
INSERT INTO PLAYLIST (Titolo, ID_Utente, Pubblica, Descrizione) VALUES
    ('Le mie canzoni preferite', 1, false, 'Raccolta personale dei miei brani rock preferiti'),
    ('Classici immortali', 2, true, 'Le canzoni più celebri di tutti i tempi'),
    ('Vibes notturne', 3, false, 'Musica perfetta per la sera'),
    ('Colonna sonora della vita', 4, true, 'Canzoni che mi accompagnano ogni giorno'),
    ('Discovery', 5, false, 'Nuovi brani in scoperta');

-- Inserimento brani nelle playlist
INSERT INTO CONTIENE_BRANO (ID_Playlist, ID_Brano, Posizione) VALUES
    (1, 1, 1), (1, 2, 2), (1, 4, 3),
    (2, 1, 1), (2, 2, 2), (2, 5, 3), (2, 9, 4),
    (3, 3, 1), (3, 5, 2), (3, 10, 3),
    (4, 1, 1), (4, 5, 2), (4, 4, 3), (4, 9, 4),
    (5, 3, 1), (5, 6, 2), (5, 7, 3);

-- Inserimento ascolti
INSERT INTO ASCOLTO (ID_Utente, ID_Brano, Data_Ascolto, Durata_Ascolto, Mi_Piace, Completato) VALUES
    (1, 1, '2025-10-28 10:30:00', 355, true, true),
    (1, 2, '2025-10-28 11:15:00', 482, true, true),
    (1, 3, '2025-10-27 20:45:00', 200, true, true),
    (2, 1, '2025-10-28 09:00:00', 355, true, true),
    (2, 5, '2025-10-28 14:30:00', 183, true, true),
    (3, 4, '2025-10-27 18:20:00', 391, false, true),
    (3, 3, '2025-10-28 12:00:00', 200, true, true),
    (4, 1, '2025-10-28 08:15:00', 355, true, true),
    (4, 9, '2025-10-27 22:00:00', 259, true, true),
    (5, 3, '2025-10-28 16:45:00', 200, true, true),
    (5, 6, '2025-10-28 17:30:00', 301, false, false),
    (5, 7, '2025-10-27 19:50:00', 325, true, true);

-- ================================================================================
-- VISTE UTILI (Views) per semplificare le query
-- ================================================================================

-- Questa sezione crea viste (view) che semplificano le query più frequenti.
-- Le viste sono query salvate che possono essere utilizzate come tabelle virtuali.
-- Aggregano dati da più tabelle con join già configurati per ridurre complessità.
-- Rendono il codice più leggibile e manutenibile nascondendo la complessità SQL.
-- Le tre viste principali forniscono: brani completi, top brani e info playlist.

-- Vista: Brani con informazioni complete
CREATE VIEW VW_BRANI_COMPLETI AS
SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    g.Nome AS Genere,
    alb.Titolo AS Album,
    b.Durata,
    b.Data_Pubblicazione,
    b.Num_Ascolti
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
LEFT JOIN ALBUM alb ON b.ID_Album = alb.ID_Album
WHERE b.Attivo = true;

-- Questa vista filtra solo i brani attivi ed effettua i join con artista, genere e album.
-- Fornisce una visione unificata con tutte le informazioni essenziali di ogni brano.
-- Include il titolo dell'album se disponibile (tramite LEFT JOIN).
-- Filtra per Attivo = true per escludere brani cancellati logicamente.
-- Utilizzabile in query come: SELECT * FROM VW_BRANI_COMPLETI WHERE Genere = 'Rock'

-- Vista: Top brani per ascolti
CREATE VIEW VW_TOP_BRANI AS
SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    b.Num_Ascolti,
    g.Nome AS Genere
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
ORDER BY b.Num_Ascolti DESC
LIMIT 100;

-- Questa vista fornisce una classifica dei 100 brani più ascoltati sulla piattaforma.
-- Ordina i brani per numero di ascolti in ordine decrescente (più ascoltati primo).
-- Include il genere del brano insieme alle informazioni di base (titolo e artista).
-- Utile per identificare i brani più popolari e per il sistema di raccomandazione.
-- Limitato a 100 risultati per performance (è possibile modificare il LIMIT).

-- Vista: Playlist con numero di brani
CREATE VIEW VW_PLAYLIST_INFO AS
SELECT
    p.ID_Playlist,
    p.Titolo,
    u.Nome || ' ' || u.Cognome AS Utente,
    COUNT(cb.ID_Brano) AS Numero_Brani,
    p.Data_Creazione
FROM PLAYLIST p
JOIN UTENTE u ON p.ID_Utente = u.ID_Utente
LEFT JOIN CONTIENE_BRANO cb ON p.ID_Playlist = cb.ID_Playlist
GROUP BY p.ID_Playlist, p.Titolo, u.Nome, u.Cognome, p.Data_Creazione;

-- Questa vista fornisce informazioni aggregate sulle playlist degli utenti.
-- Mostra il numero di brani contenuti in ogni playlist tramite COUNT(cb.ID_Brano).
-- Include il nome completo dell'utente proprietario della playlist.
-- Filtra con LEFT JOIN per includesere anche playlist vuote (con Numero_Brani = 0).
-- Utile per analizzare l'attività di creazione playlist e il loro contenuto.

-- ================================================================================
-- Fine dello script
-- ================================================================================
