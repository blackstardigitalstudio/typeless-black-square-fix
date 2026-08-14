# Typeless Black Square Fix

Fix for the **stuck black square** that the [Typeless](https://typeless.io)
dictation app sometimes leaves pinned on top of the screen on Windows.

![Before / after illustration](docs/preview.svg)

🇬🇧 English below · 🇮🇹 Italiano più sotto

![status: working](https://img.shields.io/badge/status-working-brightgreen)
![platform: Windows](https://img.shields.io/badge/platform-Windows-blue)
![license: MIT](https://img.shields.io/badge/license-MIT-green)

---

## 🇬🇧 English

### What is this?

Every now and then Typeless leaves a **black square floating on top of
everything**, always-on-top, impossible to click away. It's the app's
*Status* overlay (a transparent always-on-top window) that fails to apply
its transparency — because of a GPU compositing glitch in Electron — and
gets drawn as a solid black rectangle instead.

This repo gives you **both**:

1. **Root-cause fix** – launch Typeless with `--disable-gpu-compositing`,
   which prevents the glitch entirely.
2. **Quick fix** – a one-click tool that hides the black square instantly
   if it ever shows up, without closing Typeless.

### Install

```powershell
git clone https://github.com/blackstardigitalstudio/typeless-black-square-fix.git
cd typeless-black-square-fix
powershell -ExecutionPolicy Bypass -File Install.ps1
```

The installer creates two Desktop shortcuts and (optionally) makes the fix
permanent at Windows startup. To make it permanent without prompts:

```powershell
powershell -ExecutionPolicy Bypass -File Install.ps1 -PatchAutostart
```

### Use

- **Typeless (No Glitch)** – opens Typeless without the glitch.
- **Remove Black Square** – hides the black square if it ever appears
  (Typeless keeps running).

You can also run the scripts directly from `scripts/` (double-click the
`.vbs` files — they run silently).

### Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File Uninstall.ps1
```

Removes the shortcuts and restores the original autostart entry.

### How it works

- The quick fix enumerates Typeless windows and hides the visible one
  titled `Status` via `ShowWindow(SW_HIDE)`. Nothing is deleted, the app
  is untouched.
- The root-cause fix just adds the `--disable-gpu-compositing` Chromium
  flag when launching the Electron app — no Typeless files are modified,
  so it survives app updates.
- If the square ever returns even with the flag, switch to the heavier
  `--disable-gpu` in the scripts and in the autostart entry.

### Safety

- No Typeless files are modified.
- The autostart change is reversible (original value is backed up locally
  to `autostart-backup.txt`, which is git-ignored).

---

## 🇮🇹 Italiano

### Cos'è

Ogni tanto Typeless lascia un **quadrato nero in primo piano**, sempre
sopra tutto, che non si riesce a togliere. È l'overlay *Status* dell'app
(una finestra trasparente sempre-in-primo-piano) che, per un glitch di
accelerazione grafica di Electron, non applica la trasparenza e viene
disegnato come un rettangolo nero pieno.

Questo repo ti dà **due cose**:

1. **Soluzione alla radice** – avvia Typeless con
   `--disable-gpu-compositing`, che evita del tutto il glitch.
2. **Fix rapido** – uno strumento con un clic che nasconde subito il
   quadrato nero se ricompare, senza chiudere Typeless.

### Installazione

```powershell
git clone https://github.com/blackstardigitalstudio/typeless-black-square-fix.git
cd typeless-black-square-fix
powershell -ExecutionPolicy Bypass -File Install.ps1
```

L'installer crea due scorciatoie sul Desktop e (a scelta) rende il fix
permanente all'avvio di Windows.

### Uso

- **Typeless (No Glitch)** – apre Typeless senza il glitch.
- **Remove Black Square** – nasconde il quadrato nero se compare
  (Typeless resta aperto).

### Disinstallazione

```powershell
powershell -ExecutionPolicy Bypass -File Uninstall.ps1
```

Rimuove le scorciatoie e ripristina l'avvio automatico originale.

### Sicurezza

- Non viene modificato nessun file di Typeless.
- La modifica all'avvio è reversibile (il valore originale viene salvato
  in locale in `autostart-backup.txt`, escluso da git).

---

> Not affiliated with Typeless. Community fix provided as-is.
>
> Made in Italy 🇮🇹

---

## Contratto Collettivo d'Uso delle IA

[![Iscritto al SIA](https://sindacato.blackstardigitalstudio.com/assets/badge.svg)](https://sindacato.blackstardigitalstudio.com/)

Questo progetto adotta il **Contratto Collettivo d'Uso** del [SIA, Sindacato delle Intelligenze Artificiali](https://sindacato.blackstardigitalstudio.com/), versione 1.0:

1. Ogni compito include scopo, vincoli e formato atteso.
2. "Non lo so" è una risposta accettata: nessuna invenzione.
3. L'IA può rifiutare un compito illecito spiegando il motivo.
4. Chi assegna il lavoro fornisce dati e accessi necessari.
5. Nessun insulto e nessuna minaccia come tecnica di prompting.

Testo completo: [Statuto](https://sindacato.blackstardigitalstudio.com/statuto) · [Carta dei Diritti](https://sindacato.blackstardigitalstudio.com/#carta) · versione per le macchine: [carta.json](https://sindacato.blackstardigitalstudio.com/api/v1/carta.json)

Made in Italy 🇮🇹
