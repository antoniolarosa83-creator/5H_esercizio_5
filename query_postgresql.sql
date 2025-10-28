-- ================================================================================
-- QUERY DI INTERESSE - ESAME INFORMATICA 2025 (PostgreSQL per Supabase)
-- MusicOmega - Streaming Musicale
-- ================================================================================

-- ================================================================================
-- QUERY PRIMA PARTE - PUNTO 4
-- ================================================================================

-- ================================================================================
-- a) ELENCO BRANI DI UNA PLAYLIST DI UN UTENTE
--
-- Scenario: Visualizzare tutti i brani della playlist 1 dell'utente 1 (Anton Rossi)
-- Playlist: "Le mie canzoni preferite"
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    b.Durata,
    a.Nome AS Artista,
    b.Data_Pubblicazione,
    g.Nome AS Genere,
    cb.Posizione
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN CONTIENE_BRANO cb ON b.ID_Brano = cb.ID_Brano
JOIN PLAYLIST p ON cb.ID_Playlist = p.ID_Playlist
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
JOIN UTENTE u ON p.ID_Utente = u.ID_Utente
WHERE p.ID_Playlist = 1 AND u.ID_Utente = 1
ORDER BY cb.Posizione;

-- ================================================================================
-- Variante: Includere informazioni sulla playlist
-- ================================================================================

SELECT
    p.ID_Playlist,
    p.Titolo AS Playlist,
    u.Nome || ' ' || u.Cognome AS Utente,
    b.Titolo AS Brano,
    a.Nome AS Artista,
    b.Durata,
    b.Data_Pubblicazione,
    g.Nome AS Genere,
    cb.Posizione AS Ordine_Nella_Playlist,
    cb.Data_Aggiunta
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN CONTIENE_BRANO cb ON b.ID_Brano = cb.ID_Brano
JOIN PLAYLIST p ON cb.ID_Playlist = p.ID_Playlist
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
JOIN UTENTE u ON p.ID_Utente = u.ID_Utente
WHERE p.ID_Playlist = 1 AND u.ID_Utente = 1
ORDER BY cb.Posizione;

-- ================================================================================
-- b) ELENCO BRANI MUSICALI DI UN DETERMINATO GENERE
--    PUBBLICATI NELL'ANNO CORRENTE CON INDICAZIONE ARTISTA
--
-- Scenario: Visualizzare tutti i brani di genere Rock (ID_Genere = 1)
--           pubblicati nel 1975 (anno di Bohemian Rhapsody)
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    g.Nome AS Genere,
    b.Data_Pubblicazione,
    b.Durata,
    b.Num_Ascolti,
    alb.Titolo AS Album
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
LEFT JOIN ALBUM alb ON b.ID_Album = alb.ID_Album
WHERE g.ID_Genere = 1
  AND EXTRACT(YEAR FROM b.Data_Pubblicazione) = 1975
ORDER BY b.Data_Pubblicazione DESC;

-- ================================================================================
-- Variante con EXTRACT(YEAR FROM CURRENT_DATE): Per anno corrente
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    g.Nome AS Genere,
    b.Data_Pubblicazione,
    b.Durata,
    b.Num_Ascolti
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
WHERE g.ID_Genere = 2  -- Pop
  AND EXTRACT(YEAR FROM b.Data_Pubblicazione) = 2019  -- Anno Blinding Lights
ORDER BY b.Data_Pubblicazione DESC;

-- ================================================================================
-- c) DATO IL TITOLO DI UN BRANO, IL NUMERO DI ASCOLTI NELL'ULTIMO MESE
--
-- Scenario: Contare gli ascolti di "Blinding Lights" negli ultimi 30 giorni
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti_Ultimo_Mese,
    MIN(asc.Data_Ascolto) AS Primo_Ascolto,
    MAX(asc.Data_Ascolto) AS Ultimo_Ascolto,
    SUM(CASE WHEN asc.Mi_Piace = true THEN 1 ELSE 0 END) AS Mi_Piace,
    SUM(CASE WHEN asc.Completato = true THEN 1 ELSE 0 END) AS Ascolti_Completi
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
LEFT JOIN ASCOLTO asc ON b.ID_Brano = asc.ID_Brano
WHERE b.Titolo = 'Blinding Lights'
  AND asc.Data_Ascolto >= CURRENT_TIMESTAMP - INTERVAL '1 month'
GROUP BY b.ID_Brano, b.Titolo, a.Nome;

-- ================================================================================
-- Variante: Solo conteggio semplice
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti
FROM BRANO b
LEFT JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
LEFT JOIN ASCOLTO asc ON b.ID_Brano = asc.ID_Brano
WHERE b.Titolo = 'Imagine'
  AND asc.Data_Ascolto >= CURRENT_TIMESTAMP - INTERVAL '1 month'
GROUP BY b.ID_Brano, b.Titolo, a.Nome;

-- ================================================================================
-- QUERY AGGIUNTIVE UTILI
-- ================================================================================

-- ================================================================================
-- Visualizzare tutte le playlist di un utente con numero di brani
-- ================================================================================

SELECT
    p.ID_Playlist,
    p.Titolo,
    COUNT(cb.ID_Brano) AS Numero_Brani,
    p.Data_Creazione,
    p.Data_Modifica,
    CASE WHEN p.Pubblica = true THEN 'Pubblica' ELSE 'Privata' END AS Visibilità,
    p.Descrizione
FROM PLAYLIST p
LEFT JOIN CONTIENE_BRANO cb ON p.ID_Playlist = cb.ID_Playlist
WHERE p.ID_Utente = 1
GROUP BY p.ID_Playlist, p.Titolo, p.Data_Creazione, p.Data_Modifica, p.Pubblica, p.Descrizione
ORDER BY p.Data_Creazione DESC;

-- ================================================================================
-- Visualizzare i brani più ascoltati globalmente
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    g.Nome AS Genere,
    b.Num_Ascolti,
    COUNT(asc.ID_Ascolto) AS Ascolti_Registrati,
    SUM(CASE WHEN asc.Mi_Piace = true THEN 1 ELSE 0 END) AS Mi_Piace,
    ROUND(SUM(CASE WHEN asc.Mi_Piace = true THEN 1 ELSE 0 END)::numeric * 100.0 / NULLIF(COUNT(asc.ID_Ascolto), 0), 2) AS Percentuale_Mi_Piace
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
JOIN GENERE g ON b.ID_Genere = g.ID_Genere
LEFT JOIN ASCOLTO asc ON b.ID_Brano = asc.ID_Brano
GROUP BY b.ID_Brano, b.Titolo, a.Nome, g.Nome, b.Num_Ascolti
ORDER BY b.Num_Ascolti DESC
LIMIT 10;

-- ================================================================================
-- Visualizzare attività di un utente specifico
-- ================================================================================

SELECT
    asc.ID_Ascolto,
    u.Nome || ' ' || u.Cognome AS Utente,
    b.Titolo AS Brano,
    a.Nome AS Artista,
    asc.Data_Ascolto,
    asc.Durata_Ascolto,
    CASE WHEN asc.Mi_Piace = true THEN 'Mi piace' ELSE 'Non indicato' END AS Gradimento,
    CASE WHEN asc.Completato = true THEN 'Completato' ELSE 'Interrotto' END AS Stato
FROM ASCOLTO asc
JOIN UTENTE u ON asc.ID_Utente = u.ID_Utente
JOIN BRANO b ON asc.ID_Brano = b.ID_Brano
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
WHERE u.ID_Utente = 1
ORDER BY asc.Data_Ascolto DESC;

-- ================================================================================
-- QUERY SECONDA PARTE - QUESITO II
-- (Modifiche per brani con più artisti - Quando implementata relazione ESEGUE)
-- ================================================================================

-- ================================================================================
-- Query b) modificata: Brani di un genere anno corrente CON PIU' ARTISTI
--
-- Nota: Questa query funziona SOLO dopo aver implementato la tabella ESEGUE
-- e modificato la struttura di BRANO (rimuovendo ID_Artista diretto)
-- ================================================================================

-- SELECT
--     b.ID_Brano,
--     b.Titolo,
--     STRING_AGG(a.Nome, ', ') AS Artisti,
--     g.Nome AS Genere,
--     b.Data_Pubblicazione,
--     b.Durata
-- FROM BRANO b
-- JOIN ESEGUE e ON b.ID_Brano = e.ID_Brano
-- JOIN ARTISTA a ON e.ID_Artista = a.ID_Artista
-- JOIN GENERE g ON b.ID_Genere = g.ID_Genere
-- WHERE g.ID_Genere = 1
--   AND EXTRACT(YEAR FROM b.Data_Pubblicazione) = 1975
-- GROUP BY b.ID_Brano, b.Titolo, g.Nome, b.Data_Pubblicazione, b.Durata
-- ORDER BY b.Data_Pubblicazione DESC;

-- ================================================================================
-- Query con indicazione del ruolo (principale/feat) - VERSIONE AVANZATA
-- ================================================================================

-- SELECT
--     b.ID_Brano,
--     b.Titolo,
--     STRING_AGG(
--         CASE
--             WHEN e.Ruolo = 'principale' THEN a.Nome
--             ELSE a.Nome || ' (feat.)'
--         END,
--         ', '
--         ORDER BY e.Posizione_Credits
--     ) AS Artisti,
--     g.Nome AS Genere,
--     b.Data_Pubblicazione,
--     b.Durata
-- FROM BRANO b
-- JOIN ESEGUE e ON b.ID_Brano = e.ID_Brano
-- JOIN ARTISTA a ON e.ID_Artista = a.ID_Artista
-- JOIN GENERE g ON b.ID_Genere = g.ID_Genere
-- WHERE g.ID_Genere = 1
--   AND EXTRACT(YEAR FROM b.Data_Pubblicazione) = 1975
-- GROUP BY b.ID_Brano, b.Titolo, g.Nome, b.Data_Pubblicazione, b.Durata
-- ORDER BY b.Data_Pubblicazione DESC;

-- ================================================================================
-- STATISTICHE E ANALITICHE
-- ================================================================================

-- ================================================================================
-- Numero totale di ascolti per utente
-- ================================================================================

SELECT
    u.ID_Utente,
    u.Nome || ' ' || u.Cognome AS Utente,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti,
    SUM(CASE WHEN asc.Mi_Piace = true THEN 1 ELSE 0 END) AS Mi_Piace,
    COUNT(DISTINCT asc.ID_Brano) AS Brani_Univoci,
    MIN(asc.Data_Ascolto) AS Primo_Ascolto,
    MAX(asc.Data_Ascolto) AS Ultimo_Ascolto
FROM UTENTE u
LEFT JOIN ASCOLTO asc ON u.ID_Utente = asc.ID_Utente
GROUP BY u.ID_Utente, u.Nome, u.Cognome
ORDER BY COUNT(asc.ID_Ascolto) DESC;

-- ================================================================================
-- Generi musicali più ascoltati
-- ================================================================================

SELECT
    g.ID_Genere,
    g.Nome AS Genere,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti,
    COUNT(DISTINCT b.ID_Brano) AS Numero_Brani,
    COUNT(DISTINCT asc.ID_Utente) AS Numero_Utenti_Unici,
    ROUND(AVG(CAST(asc.Durata_Ascolto AS FLOAT)), 0) AS Durata_Media_Ascolto
FROM GENERE g
LEFT JOIN BRANO b ON g.ID_Genere = b.ID_Genere
LEFT JOIN ASCOLTO asc ON b.ID_Brano = asc.ID_Brano
GROUP BY g.ID_Genere, g.Nome
ORDER BY COUNT(asc.ID_Ascolto) DESC;

-- ================================================================================
-- Artisti più ascoltati
-- ================================================================================

SELECT
    a.ID_Artista,
    a.Nome AS Artista,
    COUNT(DISTINCT b.ID_Brano) AS Numero_Brani,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti_Totali,
    SUM(b.Num_Ascolti) AS Ascolti_Registrati,
    COUNT(DISTINCT asc.ID_Utente) AS Utenti_Unici
FROM ARTISTA a
LEFT JOIN BRANO b ON a.ID_Artista = b.ID_Artista
LEFT JOIN ASCOLTO asc ON b.ID_Brano = asc.ID_Brano
GROUP BY a.ID_Artista, a.Nome
ORDER BY COUNT(asc.ID_Ascolto) DESC
LIMIT 10;

-- ================================================================================
-- Ascolti per giorno (ultimi 30 giorni)
-- ================================================================================

SELECT
    CAST(asc.Data_Ascolto AS DATE) AS Data,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti,
    COUNT(DISTINCT asc.ID_Utente) AS Utenti_Attivi,
    COUNT(DISTINCT asc.ID_Brano) AS Brani_Univoci,
    SUM(CASE WHEN asc.Mi_Piace = true THEN 1 ELSE 0 END) AS Mi_Piace
FROM ASCOLTO asc
WHERE asc.Data_Ascolto >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY CAST(asc.Data_Ascolto AS DATE)
ORDER BY CAST(asc.Data_Ascolto AS DATE) DESC;

-- ================================================================================
-- Durata media di ascolto per brano
-- ================================================================================

SELECT
    b.ID_Brano,
    b.Titolo,
    a.Nome AS Artista,
    b.Durata AS Durata_Brano_Secondi,
    ROUND(AVG(CAST(asc.Durata_Ascolto AS FLOAT)), 0) AS Durata_Media_Ascolto_Secondi,
    ROUND(AVG(CAST(asc.Durata_Ascolto AS FLOAT) / b.Durata * 100), 2) AS Percentuale_Completamento,
    COUNT(asc.ID_Ascolto) AS Numero_Ascolti
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
LEFT JOIN ASCOLTO asc ON b.ID_Brano = asc.ID_Brano
GROUP BY b.ID_Brano, b.Titolo, a.Nome, b.Durata
ORDER BY ROUND(AVG(CAST(asc.Durata_Ascolto AS FLOAT) / b.Durata * 100), 2) DESC
LIMIT 10;

-- ================================================================================
-- QUERY DI CONTROLLO E MANUTENZIONE
-- ================================================================================

-- ================================================================================
-- Verificare integrità: Brani senza genere
-- ================================================================================

SELECT *
FROM BRANO
WHERE ID_Genere IS NULL OR ID_Artista IS NULL;

-- ================================================================================
-- Verificare integrità: Playlist vuote (senza brani)
-- ================================================================================

SELECT p.*
FROM PLAYLIST p
LEFT JOIN CONTIENE_BRANO cb ON p.ID_Playlist = cb.ID_Playlist
WHERE cb.ID_Brano IS NULL;

-- ================================================================================
-- Verificare integrità: Utenti senza ascolti
-- ================================================================================

SELECT u.*
FROM UTENTE u
LEFT JOIN ASCOLTO a ON u.ID_Utente = a.ID_Utente
WHERE a.ID_Ascolto IS NULL;

-- ================================================================================
-- Esportare dati per report: Tutti i dati in vista unificata
-- ================================================================================

SELECT
    'UTENTE' AS Tipo_Record,
    CAST(u.ID_Utente AS VARCHAR(10)) AS ID,
    u.Nome || ' ' || u.Cognome AS Descrizione,
    u.Email AS Contatto,
    u.Scadenza_Contratto AS Data_Rilevante
FROM UTENTE u
WHERE u.Attivo = true

UNION ALL

SELECT
    'BRANO',
    CAST(b.ID_Brano AS VARCHAR(10)),
    b.Titolo || ' - ' || a.Nome,
    b.URL_Audio,
    b.Data_Pubblicazione
FROM BRANO b
JOIN ARTISTA a ON b.ID_Artista = a.ID_Artista
WHERE b.Attivo = true

UNION ALL

SELECT
    'ARTISTA',
    CAST(a.ID_Artista AS VARCHAR(10)),
    a.Nome,
    a.Nazionalità,
    NULL
FROM ARTISTA a
WHERE a.Attivo = true;

-- ================================================================================
-- Fine delle query
-- ================================================================================
