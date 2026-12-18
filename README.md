# FlarialLite (iOS Dylib)

Minimales FPS-Overlay fuer Minecraft Bedrock auf iOS.

## Bauen (Mac mit Xcode)

    chmod +x build.sh
    ./build.sh

Ergebnis: `FlarialLite.dylib`

## Einbinden

**Sideloadly:** IPA auswaehlen, unter "Advanced Options" -> "Inject dylibs/frameworks"
die `FlarialLite.dylib` hinzufuegen, installieren.
(Gratis-Apple-ID: Signatur laeuft nach 7 Tagen ab.)

**TrollStore:** Dylib z. B. mit `insert_dylib` in die IPA einbauen:

    insert_dylib --strip-codesig --inplace @executable_path/Frameworks/FlarialLite.dylib Payload/minecraftpe.app/minecraftpe

Dylib nach `Payload/minecraftpe.app/Frameworks/` kopieren, IPA neu packen, in TrollStore installieren.

## Wie es funktioniert

- `-[CAMetalLayer nextDrawable]` wird per ObjC-Runtime ersetzt und zaehlt Frames.
- Ein NSTimer liest den Zaehler jede Sekunde aus und aktualisiert ein UILabel im Fenster.
- Keine Offsets, keine Binary-Patches: bleibt nach Spiel-Updates lauffaehig.

## Naechste Schritte

- Weitere Module als Labels: CPS (Touch-Zaehler), Uhrzeit, Akku.
- Fuer Features im Spiel selbst (Zoom, Fullbright) braucht es Offsets/Signaturen
  aus Ghidra/IDA und einen Inline-Hook (z. B. Dobby).

Nur fuer kosmetische/Komfort-Features nutzen. Vorteile auf Servern fuehren zu Bans.
