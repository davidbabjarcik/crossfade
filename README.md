# Prelínač

Prehrávač hudby, ktorý sám prelína skladby. Každú skladbu si najprv zanalyzuje: kde začína hudba, kedy sa začne stišovať a kde naozaj končí. Ďalšia skladba tak nenastupuje do ticha.

## Spustenie

Otvor `index.html` v Chrome alebo Edge. Ako samostatné okno ho spustíš takto:

```
chrome.exe --app="file:///<cesta k priečinku>/index.html"
```

## Čo vie

- Fronta: hore je vždy skladba, ktorá hrá, a pod ňou tie, ktoré prídu na rad.
- Playlisty, ktoré sa ukladajú v prehliadači.
- História prehrávania s dátumom a časom.
- Preskakovanie ticha na začiatku a doznievania na konci skladby.
- Výmena basov pri prelínaní.
- Vyrovnanie hlasitosti medzi skladbami.
- Export playlistu do MP3 s tracklistom: ako jeden súbor alebo rozdelený na časti, napríklad hodinové. Delí sa vždy medzi skladbami a každá časť je samostatný mix. Časti sa uložia do priečinka, ktorý vyberieš.

Po znovuotvorení appky treba skladbám znova povoliť prístup alebo vybrať priečinok s hudbou, lebo prehliadač si súbory sám nepamätá.

## Zmeny

Zoznam zmien po verziách je v [CHANGELOG.md](CHANGELOG.md).

## Knižnice

Export do MP3 používa [LAME](https://lame.sourceforge.io/) v podobe [lamejs](https://github.com/zhuker/lamejs) (súbor `lame.min.js`, licencia LGPL-3.0, bez úprav).
Made by **DejvoLD** © 2026
