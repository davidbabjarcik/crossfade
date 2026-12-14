# Changelog

## 1.2.2 – 2026-12-14

### Opravené
- Názvy súborov s pokazenou diakritikou, napríklad „S╠îtedry╠ü vec╠îer“, appka zobrazí správne ako „Štedrý večer“. Takto ich pokazí program, ktorý pri rozbaľovaní ZIP archívu nesprávne prečíta kódovanie. Súbory na disku zostanú bez zmeny.

## 1.2.1 – 2026-12-14

### Opravené
- Tracklisty sú uložené v UTF-8 so značkou BOM a s riadkami pre Windows, takže diakritika sa v Poznámkovom bloku, prehliadači aj iných programoch zobrazí správne.

### Pridané
- Exportované MP3 majú tag s názvom mixu, číslom časti a albumom, aj s diakritikou. Prehrávače aj Windows tak namiesto prázdneho názvu ukážu, čo to je.

## 1.2.0 – 2026-12-14

### Pridané
- Export mixu sa dá rozdeliť na viac súborov podľa dĺžky, napríklad hodinové mixy. Delí sa vždy medzi skladbami, takže žiadna skladba nie je odstrihnutá. Každá časť je samostatný mix: posledná skladba v nej dohrá do konca a ďalšia časť začína novou skladbou.
- Každá časť má vlastný tracklist s časmi od začiatku tej časti.
- Časti sa uložia rovno do priečinka, ktorý vyberieš.
- Pred exportom appka ukáže odhad dĺžky mixu a počtu častí.

## 1.1.0 – 2026-12-14

### Zmenené
- Export mixu do MP3 je zhruba 8-krát rýchlejší. Kódovanie beží naraz na viacerých jadrách procesora a ďalšia skladba sa načítava, kým sa mixuje predošlá. Hodinový mix trvá asi minútu.
- Export sa nespomalí, keď je okno appky v pozadí alebo minimalizované.

## 1.0.1 – 2026-12-14

### Opravené
- Export mixu už nezlyhá, keď sa niektorá skladba medzitým presunula, premenovala alebo zmizla z disku. Prehrávač ju skúsi načítať znova, a ak sa to nepodarí, vynechá ju a mix dokončí. Koľko skladieb vynechal, napíše pri hotovom mixe.

## 1.0.0 – 2026-12-13

### Pridané
- Automatické prelínanie skladieb. Prehrávač nájde, kde hudba naozaj začína a kde sa začína stišovať, takže preskočí ticho na začiatku aj dlhé doznievanie na konci. Tiché pasáže v strede skladby prechod nespustia.
- Vyrovnanie hlasitosti medzi skladbami.
- Výmena basov počas prelínania.
- Fronta, ktorá sa posúva. Hore je vždy to, čo práve hrá, a pod tým, čo príde na rad.
- Playlisty s pridávaním súborov aj celých priečinkov a s presúvaním skladieb.
- História prehratých skladieb rozdelená po dňoch.
- Vyhľadávanie v každom zozname.
- Export mixu z playlistu do jednej MP3 (320 kbps) s tracklistom.
- Logo, ikona a podpis autora naspodku.
