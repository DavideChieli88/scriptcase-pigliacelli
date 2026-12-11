# Mail Marcoccia — dichiarazioni, Allegato L (09/12/2026)

Due messaggi dello stesso giorno, oggetto «modelli dichiarazioni».

1. **09/12 12:12**, Da: Davide Marcoccia (`marcoccia.davide@pigliacelli.it`). Chiede di sostituire il modello dichiarazioni con il PDF che include l’Allegato L, e di rimandare il link del portale.
2. **09/12 16:17**, oggetto «R: modelli dichiarazioni». Risposta di Marcoccia a Erik Capoccetta (cc Davide Chieli, Flavia Pigliacelli). Conferma i tre punti sull’Allegato L.

Riguarda solo il file dichiarazioni che il subvettore compila e firma, e il link di accesso al portale. Non tocca contratti, appendici, PEC o OTP.

File ricevuto: `docs/dichiarazioni_con_allegato_L_2026-12-09.pdf` (11 pagine).

---

## Testo

Buongiorno,

in merito al file “dichiarazioni” che il sub-vettore dovrà compilare e firmare, comunichiamo che per motivi inerenti la normativa privacy abbiamo dovuto aggiungere l’allegato L, che trovate in coda al file allegato.

Vi chiediamo pertanto di procedere cortesemente alla sostituzione del file allegato a quello utilizzato finora sul portale.

Vi segnaliamo, inoltre, che abbiamo problemi ad accedere al portale dal link che inizialmente ci avete fornito.

Chiediamo, se possibile, di rimandarci il link di accesso.

Grazie.

Saluti.

MArcoccia

---

## Cosa c’è nel PDF

Il generatore attuale (`dichiarazioni_pdf`, ridisegno, non il PDF statico) chiude con l’Allegato I. Il file nuovo ha le stesse dieci pagine (Allegati C, D, E, F, G, H, I: non ci sono J e K) e una pagina in più.

**Allegato L** (pagina 11) — «Dichiarazione sostitutiva di certificazione (D.P.R. n. 445 del 28.12.2000)». Stessa intestazione anagrafica degli altri allegati, poi quattro punti:

- l’impresa ha nominato il Medico Competente (nome da compilare: Dott./Dott.ssa ______);
- il personale è sottoposto al protocollo di sorveglianza sanitaria per i rischi della mansione;
- i lavoratori hanno il giudizio di idoneità alla mansione in corso di validità, art. 41 D.Lgs. 81/2008, senza prescrizioni o limitazioni incompatibili;
- l’impresa monitora le scadenze delle visite periodiche e fa le visite straordinarie al rientro da assenze prolungate quando il Medico Competente le ritiene necessarie (art. 41 D.Lgs. 81/2008 e L. 203/2024).

Chiusura: luogo e data, timbro e firma, copia del documento di identità. Nel testo della mail è «normativa privacy»; la pagina è sorveglianza sanitaria, non un’informativa privacy.

---

## Risposta del 09/12, 16:17

Marcoccia risponde «in rosso» alle domande di Erik (mail delle 15:03).

- I dati personali sono quelli del rappresentante legale del subvettore, come negli altri allegati. **Sì.**
- Il campo «nella sua qualità di» si compila con **Rappresentante Legale**. **Sì.**
- Il Medico Competente è **nome e cognome** del medico. **Sì.**

Nella stessa mail Erik ricorda che restano da ricevere, per l’onboarding, Modello 231, codice etico e informativa privacy, e riporta il link demo `http://uat.workspace.pigliacelli.it/`. Marcoccia non risponde su questi punti. Il link di prova non va usato come link cliente.

---

## Cosa fare

1. **Sostituire il modello sul portale.** Non è un file caricato: il PDF lo disegna `dichiarazioni_pdf` (blank onExecute). Va aggiunta una pagina Allegato L dopo l’Allegato I, stesso schema dell’Allegato G (anagrafica già nota + testo fisso + firma).
2. **Un solo campo nuovo.** Nome e cognome del Medico Competente. L’anagrafica è quella del rappresentante legale già usata negli altri allegati. «Nella sua qualità di» è il testo fisso Rappresentante Legale, non un campo. Senza una colonna su `subvettori_dichiarazioni` e un campo su `form_subvettori_dichiarazioni`, la riga del medico resta vuota: il subvettore firma su EasyGN e non compila a penna.
3. **Dichiarazioni già firmate.** La mail chiede di sostituire il file usato finora, cioè il modello. Non chiede di invalidare i PDF già firmati. Quelli restano com’erano; l’Allegato L entra sulle compilazioni nuove.
4. **Link di accesso.** Non è sviluppo. Il link non è in questo repo: va rimandato da chi lo aveva inviato (Erik). Non usare l’host di prova al posto di quello.
