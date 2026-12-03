# Weihnachtsmarkt-Kasse

Tablet-Kasse für den Weihnachtsmarkt: Produktbilder antippen, Summe und Rückgeld sehen, Auswertung nach Hersteller und Kategorie.

- `index.html` – die App (Quelle)
- `build.sh` – baut die installierbare Offline-Version nach `app/`
- Veröffentlicht wird `app/` über GitHub Pages (Workflow in `.github/workflows/pages.yml`).

Nach Änderungen an `index.html`: in `sw.js` die `VERSION` hochzählen, dann `./build.sh` ausführen.
