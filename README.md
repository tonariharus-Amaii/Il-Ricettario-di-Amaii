# Il Ricettario di Amaii — prima versione

Questa è una prima versione navigabile dell'interfaccia.

## Avvio rapido
- Estrai lo ZIP.
- Apri `index.html` in un browser moderno per provarla.
- Per installarla come PWA e usare il manifest, pubblicala su un hosting HTTPS (ad esempio GitHub Pages).

## Funzioni presenti
- Home con conteggi e ricette recenti
- Ricettario con ricerca e filtro per categoria
- Creazione, modifica ed eliminazione delle ricette
- Fotografia caricata dal dispositivo
- Preferiti
- Archivio semplice di bacche e ingredienti

## Importante: salvataggio e sincronizzazione
Questa versione iniziale salva i dati nel browser del dispositivo (`localStorage`). Quindi i dati non sono ancora sincronizzati tra telefono e PC e non vanno considerati un backup.
Il passo successivo è collegare un progetto Supabase: tabelle, autenticazione, regole RLS e storage privato per le immagini. Non inserire mai chiavi segrete o `service_role` nel codice frontend. La chiave anon/publishable può essere usata nel client solo con RLS configurato correttamente.

## Categorie iniziali
Dolci, Salati, Bevande, Snack Pokémon, Preparazioni per Pokémon.

## Schema cloud predisposto
Il file `supabase_schema.sql` contiene una base di schema per ricette, bacche, ingredienti, componenti delle ricette e storage privato, con Row Level Security. Va eseguito nel progetto Supabase dopo averlo creato. Il frontend della prima versione non è ancora collegato a questo schema: il collegamento e il login sono il prossimo passaggio.
