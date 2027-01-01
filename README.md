# 💰 GuildGoldTax – Automated Guild Tax & Gold Contribution Manager

**World of Warcraft: Midnight | Retail**

> Formerly known as **GildenSteuer**. Same addon, same developer, improved features and modernized technology.

---

## 🇬🇧 English

### 📝 About

**GuildGoldTax** brings the classic guild tax system back to World of Warcraft with a modern, flexible and automated contribution manager.

Automatically contribute a configurable percentage of your earned gold to your guild, keep track of your outstanding payments and view the contributions of participating guild members.

Play as usual while GuildGoldTax handles the calculations in the background. Simply visit your guild bank to pay your outstanding contributions manually or automatically.

GuildGoldTax also includes an optional **Warband Auto Deposit** feature, allowing you to automatically transfer excess gold into your Warband Bank while maintaining a configurable gold reserve on each character.

### ✨ Features

- 📊 **Automatic Guild Tax Calculation** – Automatically calculates a configurable percentage of your eligible gold income.
- 💾 **Persistent Balance** – Outstanding contributions and payment history remain saved between sessions.
- 🏦 **Guild Bank Integration** – Pay your outstanding guild contributions directly into the guild bank.
- ⚡ **Automatic Payments** – Automatically pay outstanding contributions when opening the guild bank.
- 💰 **Direct Contribution Tracking** – Optionally include voluntary guild bank deposits in your contribution statistics.
- ✅ **Payment Confirmation** – Detection and confirmation of successful guild bank payments.
- 👥 **Guild-Wide Synchronization** – Exchange contribution statistics with other GuildGoldTax users in your guild.
- 🌐 **Cross-Realm Support** – Character identification and synchronization across different realms.
- 👤 **Alternate Character Synchronization** – Share stored contribution statistics from your known alternate characters, even when they are offline.
- 📅 **Guild Member Statistics** – View outstanding contributions, individual tax rates, recent monthly payments and total contributions.
- 🔔 **Contribution Notifications** – Receive local chat notifications when new contributions from other guild members are synchronized.
- 💬 **Guild Chat Announcements** – Optionally announce confirmed contributions directly in guild chat, subject to Blizzard's chat restrictions.
- ✉️ **Mail Gold Exception** – Optionally exclude gold received through mail.
- 🤝 **Trade Gold Exception** – Optionally exclude gold received through player trades.
- 📜 **Transaction Logging** – Display information about taxable income, payments and synchronization.
- 🗺️ **Minimap Button** – Quickly open or close the GuildGoldTax overview.
- 🏦 **Warband Auto Deposit** – Automatically transfer excess gold into your Warband Bank.
- 💼 **Per-Character Gold Reserve** – Individually configure how much gold each character should keep.
- 🛠️ **Extended Diagnostics** – Easily identify communication, payment and synchronization issues.
- 🌍 **Multiple Languages** – Supports a wide range of World of Warcraft clients.

### 🎮 Installation

#### CurseForge

Install or update **GuildGoldTax** through the CurseForge application.

Existing GuildGoldTax and GildenSteuer users can update normally while retaining their saved settings and contribution history.

#### Manual Installation

1. Download the latest release.
2. Extract the included `GildenSteuer` folder into:

   `World of Warcraft/_retail_/Interface/AddOns/`

3. Restart World of Warcraft or enter `/reload`.
4. Open **Options → AddOns → GuildGoldTax**.
5. Configure the addon according to your preferences.

> The technical addon folder remains named `GildenSteuer` to maintain compatibility with existing installations and saved data.

### 🛠️ How It Works

1. Configure your preferred guild tax percentage.
2. Play normally and earn gold.
3. GuildGoldTax automatically calculates your outstanding guild contribution.
4. Visit your guild bank to pay manually or automatically.
5. Confirmed payments are added to your contribution history.
6. Contribution statistics are synchronized with participating guild members.
7. Optionally receive contribution notifications and enable guild chat announcements.

### ⌨️ Chat Commands

| Command | Description |
|---|---|
| `/ggtax` | Open or close GuildGoldTax |
| `/ggtax status` | Display outstanding contributions |
| `/ggtax sync` | Request guild-wide synchronization |
| `/ggtax diagnose` | Display diagnostic information |
| `/ggtax debug` | Enable or disable debug mode |

All commands are also available using `/guildgoldtax`.

The previous `/gt` command has been replaced to prevent conflicts with other guild tax addons.

### 💬 Contribution Notifications

GuildGoldTax can inform you when other participating guild members make contributions.

**Example local notification:**

> GuildGoldTax: Player-Realm contributed 250 Gold.

**Example optional public guild chat announcement:**

> [GuildGoldTax] Contributed 250 Gold to the guild bank.

Public announcements are disabled by default and can be enabled in the addon settings. Their availability depends on Blizzard's chat restrictions.

### 🏦 Warband Auto Deposit

Automatically manage excess gold across your characters.

Configure how much gold your character should retain, and GuildGoldTax will attempt to deposit the remaining amount into your Warband Bank when it is opened.

**Example:**

| | Amount |
|---|---:|
| Character gold | 150,000 Gold |
| Configured reserve | 25,000 Gold |
| Warband deposit | 125,000 Gold |

This feature is optional and configurable individually for each character.

### 🌍 Supported Languages

- 🇬🇧 English
- 🇩🇪 German
- 🇫🇷 French
- 🇧🇷 Portuguese (Brazil)
- 🇷🇺 Russian
- 🇪🇸 Spanish
- 🇮🇹 Italian
- 🇰🇷 Korean
- 🇨🇳 Simplified Chinese
- 🇹🇼 Traditional Chinese

Some newer features and diagnostic messages may currently use English or German translations.

### ❓ Frequently Asked Questions

**Does every guild member need GuildGoldTax?**

No. Individual tax calculation and payments work independently. Guild-wide synchronization requires the participating members to use a compatible version of GuildGoldTax.

**Can I disable automatic payments?**

Yes. Automatic guild bank payments can be enabled or disabled at any time.

**Can voluntary guild bank deposits be tracked?**

Yes. Enable **Count direct contributions** in the addon settings.

**Does GuildGoldTax support cross-realm guilds?**

Yes. GuildGoldTax supports cross-realm character identification and synchronization.

**Can I see contributions from offline alternate characters?**

Stored statistics from known alternate characters can be synchronized. Alternate characters should be logged into at least once with the current addon release.

**Can I exclude mail and trade income?**

Yes. Both options can be configured independently.

**Why are guild member statistics missing?**

Make sure all participating guild members are using the latest compatible release of GuildGoldTax. You can manually request synchronization using `/ggtax sync`.

**Does GuildGoldTax support WoW Classic?**

GuildGoldTax is developed for modern Retail World of Warcraft. Classic versions are not officially supported unless explicitly listed as compatible.

### 🐛 Bug Reports & Support

If you experience any problems or have suggestions, please use the official GitHub issue tracker:

https://github.com/BloodDragon2580/GuildGoldTax/issues

Please include your addon version, World of Warcraft version, screenshots and the output of:

`/ggtax diagnose`

Detailed reports help identify and resolve compatibility issues more efficiently.

---

## 🇩🇪 Deutsch

### 📝 Über das Addon

**GuildGoldTax** bringt das klassische Gildensteuer-System zurück nach World of Warcraft und kombiniert es mit einer modernen, flexiblen und automatisierten Beitragsverwaltung.

Zahle automatisch einen frei einstellbaren Prozentsatz deiner Gold-Einnahmen an deine Gilde, behalte deine offenen Gildenbeiträge im Überblick und sieh dir die Beiträge anderer teilnehmender Gildenmitglieder an.

Während du ganz normal spielst, übernimmt GuildGoldTax die Berechnungen im Hintergrund. Besuche einfach deine Gildenbank, um deine offenen Beiträge manuell oder automatisch einzuzahlen.

Zusätzlich verfügt GuildGoldTax über eine optionale **Kriegsmeuten-Autoeinzahlung**, mit der überschüssiges Gold automatisch in die Kriegsmeutenbank eingezahlt werden kann. Dabei bleibt eine individuell einstellbare Goldreserve auf deinem Charakter erhalten.

### ✨ Funktionen

- 📊 **Automatische Gildensteuer** – Berechnet automatisch einen einstellbaren Prozentsatz deiner anrechenbaren Gold-Einnahmen.
- 💾 **Dauerhafte Speicherung** – Offene Beiträge und Zahlungshistorien bleiben auch nach Logout und Neustart erhalten.
- 🏦 **Gildenbank-Integration** – Zahle deine offenen Gildenbeiträge direkt in die Gildenbank ein.
- ⚡ **Automatische Zahlungen** – Offene Beiträge werden auf Wunsch beim Öffnen der Gildenbank automatisch eingezahlt.
- 💰 **Freiwillige Beiträge erfassen** – Direkte Einzahlungen in die Gildenbank können optional in der Statistik berücksichtigt werden.
- ✅ **Zahlungsbestätigung** – Erkennung und Bestätigung erfolgreicher Gildenbank-Einzahlungen.
- 👥 **Gildenweite Synchronisierung** – Tausche Beitragsstatistiken mit anderen GuildGoldTax-Nutzern deiner Gilde aus.
- 🌐 **Realmübergreifende Unterstützung** – Charakterzuordnung und Synchronisierung über verschiedene Realms hinweg.
- 👤 **Twink-Synchronisierung** – Gespeicherte Beiträge bekannter Twinks können auch dann übertragen werden, wenn diese offline sind.
- 📅 **Mitgliederstatistik** – Zeigt offene Beiträge, individuelle Steuersätze, monatliche Einzahlungen und Gesamtbeiträge.
- 🔔 **Beitragsbenachrichtigungen** – Erhalte lokale Chat-Nachrichten über neu synchronisierte Beiträge anderer Gildenmitglieder.
- 💬 **Gildenchat-Ankündigungen** – Erfolgreiche Einzahlungen können optional im Gildenchat angekündigt werden, sofern Blizzards Chatbeschränkungen dies zulassen.
- ✉️ **Post-Gold ignorieren** – Gold aus der Post kann von der Steuerberechnung ausgeschlossen werden.
- 🤝 **Handels-Gold ignorieren** – Gold aus Spielerhandel kann separat ausgeschlossen werden.
- 📜 **Transaktions-Log** – Optionale Chat-Ausgaben für Einnahmen, Zahlungen und Synchronisierungen.
- 🗺️ **Minimap-Button** – Schneller Zugriff auf die GuildGoldTax-Übersicht.
- 🏦 **Kriegsmeuten-Autoeinzahlung** – Überschüssiges Gold automatisch in die Kriegsmeutenbank verschieben.
- 💼 **Individuelle Goldreserve** – Lege für jeden Charakter fest, wie viel Gold er behalten soll.
- 🛠️ **Erweiterte Diagnose** – Erleichtert die Fehlersuche bei Zahlungen und Synchronisierungen.
- 🌍 **Mehrsprachigkeit** – Unterstützt zahlreiche World-of-Warcraft-Clients.

### 🎮 Installation

#### CurseForge

Installiere oder aktualisiere **GuildGoldTax** bequem über die CurseForge-App.

Bestehende GuildGoldTax- und GildenSteuer-Nutzer können das Addon aktualisieren und ihre Einstellungen sowie bisherigen Beitragsstatistiken behalten.

#### Manuelle Installation

1. Lade die aktuelle Version herunter.
2. Entpacke den enthaltenen Ordner `GildenSteuer` nach:

   `World of Warcraft/_retail_/Interface/AddOns/`

3. Starte World of Warcraft neu oder verwende `/reload`.
4. Öffne **Optionen → AddOns → GuildGoldTax**.
5. Passe die Einstellungen deinen Wünschen an.

> Der technische Addon-Ordner bleibt aus Kompatibilitätsgründen weiterhin `GildenSteuer`.

### 🛠️ So funktioniert es

1. Lege deinen gewünschten Gildensteuer-Satz fest.
2. Spiele ganz normal und verdiene Gold.
3. GuildGoldTax berechnet automatisch deinen offenen Gildenbeitrag.
4. Besuche die Gildenbank und zahle den Betrag manuell oder automatisch ein.
5. Bestätigte Zahlungen werden in deiner Beitragshistorie gespeichert.
6. Die Beitragsstatistiken werden mit teilnehmenden Gildenmitgliedern synchronisiert.
7. Aktiviere auf Wunsch Beitragsbenachrichtigungen und Gildenchat-Ankündigungen.

### ⌨️ Chatbefehle

| Befehl | Beschreibung |
|---|---|
| `/ggtax` | GuildGoldTax öffnen oder schließen |
| `/ggtax status` | Offene Gildenbeiträge anzeigen |
| `/ggtax sync` | Gildensynchronisierung anfordern |
| `/ggtax diagnose` | Diagnoseinformationen anzeigen |
| `/ggtax debug` | Debug-Modus aktivieren oder deaktivieren |

Alternativ können alle Befehle auch mit `/guildgoldtax` verwendet werden.

Der bisherige Befehl `/gt` wurde ersetzt, um Konflikte mit anderen Gildensteuer-Addons zu vermeiden.

### 💬 Beitragsbenachrichtigungen

GuildGoldTax kann dich über neue Beiträge anderer teilnehmender Gildenmitglieder informieren.

**Beispiel einer lokalen Chat-Nachricht:**

> GuildGoldTax: Spieler-Realm hat beigetragen: 250 Gold.

**Beispiel einer optionalen Gildenchat-Nachricht:**

> [GuildGoldTax] 250 Gold in die Gildenbank eingezahlt.

Öffentliche Gildenchat-Nachrichten sind standardmäßig deaktiviert und können jederzeit in den Addon-Einstellungen aktiviert werden. Ihre Verfügbarkeit hängt von Blizzards Chatbeschränkungen ab.

### 🏦 Kriegsmeuten-Autoeinzahlung

Verwalte überschüssiges Gold deiner Charaktere ganz bequem automatisch.

Lege fest, wie viel Gold dein Charakter behalten soll. Beim Öffnen der Kriegsmeutenbank kann GuildGoldTax den überschüssigen Betrag automatisch einzahlen.

**Beispiel:**

| | Betrag |
|---|---:|
| Charaktergold | 150.000 Gold |
| Eingestellte Goldreserve | 25.000 Gold |
| Kriegsmeuten-Einzahlung | 125.000 Gold |

Diese Funktion ist optional und für jeden Charakter individuell einstellbar.

### 🌍 Unterstützte Sprachen

- 🇬🇧 Englisch
- 🇩🇪 Deutsch
- 🇫🇷 Französisch
- 🇧🇷 Portugiesisch (Brasilien)
- 🇷🇺 Russisch
- 🇪🇸 Spanisch
- 🇮🇹 Italienisch
- 🇰🇷 Koreanisch
- 🇨🇳 Vereinfachtes Chinesisch
- 🇹🇼 Traditionelles Chinesisch

Einige neuere Funktionen und Diagnosemeldungen können aktuell noch englische oder deutsche Übersetzungen verwenden.

### ❓ Häufig gestellte Fragen

**Muss jedes Gildenmitglied GuildGoldTax installiert haben?**

Nein. Die eigene Steuerberechnung und Einzahlung funktionieren unabhängig. Für die gildenweite Synchronisierung benötigen die teilnehmenden Mitglieder eine kompatible Version von GuildGoldTax.

**Kann ich automatische Zahlungen deaktivieren?**

Ja. Automatische Gildenbank-Einzahlungen können jederzeit aktiviert oder deaktiviert werden.

**Können freiwillige Einzahlungen erfasst werden?**

Ja. Aktiviere dazu in den Einstellungen die Option zum Erfassen direkter Beiträge.

**Unterstützt GuildGoldTax realmübergreifende Gilden?**

Ja. GuildGoldTax unterstützt realmübergreifende Charakterzuordnung und Synchronisierung.

**Kann ich Beiträge von Offline-Twinks sehen?**

Gespeicherte Statistiken bekannter Twinks können auch im Offline-Zustand synchronisiert werden. Bestehende Twinks sollten mindestens einmal mit der aktuellen Addon-Version eingeloggt werden.

**Kann ich Gold aus Post und Handel ausschließen?**

Ja. Beide Optionen können unabhängig voneinander eingestellt werden.

**Warum werden keine Beiträge anderer Gildenmitglieder angezeigt?**

Stelle sicher, dass alle teilnehmenden Gildenmitglieder die aktuelle kompatible Version von GuildGoldTax verwenden. Mit `/ggtax sync` kannst du eine Synchronisierung manuell anfordern.

**Funktioniert GuildGoldTax mit WoW Classic?**

GuildGoldTax wird für das moderne Retail World of Warcraft entwickelt. Classic-Versionen werden nur unterstützt, wenn sie ausdrücklich als kompatibel angegeben sind.

### 🐛 Fehlermeldungen & Support

Solltest du Fehler feststellen oder Verbesserungsvorschläge haben, nutze bitte den offiziellen GitHub-Issue-Tracker:

https://github.com/BloodDragon2580/GuildGoldTax/issues

Gib bei Fehlermeldungen möglichst deine Addon-Version, die World-of-Warcraft-Version, Screenshots sowie die Ausgabe des folgenden Befehls an:

`/ggtax diagnose`

Ausführliche Fehlerberichte helfen dabei, Probleme schneller zu identifizieren und zu beheben.

---

## 🔄 Formerly GildenSteuer / Ehemals GildenSteuer

GuildGoldTax is the international successor to GildenSteuer. Existing installations, saved settings and contribution histories remain compatible.

GuildGoldTax ist die internationale Weiterentwicklung von GildenSteuer. Bestehende Installationen, gespeicherte Einstellungen und Beitragsstatistiken bleiben kompatibel.

---

## ❤️ Support the Development / Unterstütze die Entwicklung

GuildGoldTax is developed with passion for the World of Warcraft community.

Feedback, suggestions and bug reports are always welcome!

GuildGoldTax wird mit Leidenschaft für die World-of-Warcraft-Community entwickelt.

Feedback, Verbesserungsvorschläge und Fehlermeldungen sind jederzeit willkommen!

**Developed by BloodDragon2580 | Nexus Gaming**

**Happy gaming & happy guild contributing!**