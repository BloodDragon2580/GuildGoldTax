# 💰 GuildGoldTax – Automated Guild Tax & Gold Contribution Manager

**World of Warcraft: Midnight | Retail**

> Formerly known as **GildenSteuer**. Same addon, same developer, improved features and modernized technology.

---

## 🇬🇧 English

### 📝 About

**GuildGoldTax** brings the classic guild tax system back to World of Warcraft with a modern, flexible and automated contribution manager.

Automatically calculate a configurable percentage of your earned gold as a guild contribution, keep track of outstanding payments and view the contributions of participating guild members.

Play as usual while GuildGoldTax handles the calculations in the background. Pay your outstanding contributions directly through the guild bank or alternatively send your guild taxes by mail to a designated guild bank character.

GuildGoldTax also includes an optional **Warband Auto Deposit** feature, allowing you to automatically transfer excess gold into your Warband Bank while maintaining a configurable gold reserve on each character.

The integrated **Finance Dashboard** adds a shared, manually maintained guild ledger with income, expenses, booking history, reversals and guild-rank permissions.

Most features can be accessed directly through the user interface without using chat commands.

### ✨ Features

- 📊 **Automatic Guild Tax Calculation** – Automatically calculates a configurable percentage of your eligible gold income.
- 🎚️ **Flexible Tax Rates** – Configure your personal guild tax rate from 0% to 100% in individual 1% increments.
- 🎛️ **Tax Rate Slider** – Change your personal tax rate directly in the main window using the slider or its numeric input.
- 💾 **Persistent Balance** – Outstanding contributions, payment history and pending mail payments remain saved between sessions.
- 🏦 **Guild Bank Integration** – Pay outstanding guild contributions directly into the guild bank.
- ⚡ **Automatic Payments** – Automatically pay outstanding contributions when opening the guild bank.
- 💰 **Direct Contribution Tracking** – Optionally include voluntary guild bank deposits in your contribution statistics.
- 📬 **Guild Tax by Mail** – Pay outstanding guild taxes through the mailbox without requiring direct access to the guild bank.
- 👤 **Bank Character Configuration** – Configure a trusted guild bank character as the recipient of mail payments.
- 🖥️ **Integrated Mailbox Interface** – Prepare payments, collect tax mail and manage confirmations directly through dedicated mailbox buttons.
- ✅ **Payment Confirmation** – Contributions are recorded after successful guild bank payments or confirmed mail payments.
- 🔄 **Payment Recovery** – Request missing confirmations and manually reconcile previously collected tax mail.
- 🛡️ **Duplicate Payment Protection** – Unique payment references help prevent the same mail payment from being credited multiple times.
- 👥 **Guild-Wide Synchronization** – Exchange contribution statistics with other GuildGoldTax users in your guild.
- 🌐 **Cross-Realm Support** – Character identification and synchronization across different realms.
- 👤 **Alternate Character Statistics** – View previously synchronized contributions from alternate characters, including those currently offline.
- 🔐 **Sender Verification** – Incoming contribution records are checked against the actual sender to prevent unauthorized changes to other characters' statistics.
- 🔄 **Automatic Login Synchronization** – Automatically requests guild data after login, including additional synchronization attempts.
- 📅 **Guild Member Statistics** – View outstanding contributions, individual tax rates, recent monthly payments and total contributions.
- 🧮 **Guild Contribution Total** – Displays the combined contributions of all known participating guild members.
- 🔍 **Addon User Filter** – Optionally display only characters known to use GuildGoldTax.
- ↕️ **Sortable Member List** – Sort character names, ranks, outstanding taxes, monthly contributions and total contributions in either direction.
- 🪙 **Detailed Currency Display** – Gold, silver and copper amounts, with tooltips to view full values in compact table cells.
- 📈 **Finance Dashboard** – View recorded income, expenses, net balance and known guild contributions in a dedicated window.
- 📒 **Shared Guild Ledger** – Manually record and synchronize income and expenses separately for each guild.
- 🧾 **Booking History & Reversals** – Track the booking character, date, amount and description. Correct entries with linked reversal bookings instead of deleting them.
- 🔍 **Ledger Audit** – Check stored entries for inconsistencies and review recent reversals.
- 👑 **Guild Rank Permissions** – The guild master determines which ranks may create and reverse entries; other participating members have read-only access.
- 🔄 **Guild Finance Synchronization** – The guild master validates and distributes bookings and permissions.
- 🗃️ **Local Archive** – View earlier local ledger entries, if available, without automatically adding them to the shared ledger.
- 🔔 **Contribution Notifications** – Receive local chat notifications when new contributions from other guild members are synchronized.
- 💬 **Guild Chat Announcements** – Optionally announce confirmed guild bank payments and mail payments.
- 📥 **Bank Character Notifications** – Display the sender and amount of received guild tax mail.
- 🛒 **Merchant Transaction Summary** – Combines taxable merchant income into a single chat message when closing the merchant window.
- 📢 **Login Tax Reminder** – Displays your currently outstanding guild taxes when logging in.
- ✉️ **Mail Gold Exception** – Optionally exclude ordinary gold received through mail from taxation.
- 🤝 **Trade Gold Exception** – Optionally exclude gold received through player trades.
- 📜 **Transaction Logging** – Display information about taxable income, payments and synchronization.
- 🗺️ **Minimap Button** – Quickly open or close the GuildGoldTax overview.
- 🏦 **Warband Auto Deposit** – Automatically transfer excess gold into your Warband Bank.
- 💼 **Per-Character Gold Reserve** – Individually configure how much gold each character should keep.
- 🛠️ **Extended Diagnostics** – Identify communication, payment, security and synchronization issues.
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
4. Pay your outstanding taxes through the guild bank or by mail.
5. Confirmed payments are added to your contribution history.
6. Contribution statistics are synchronized with participating guild members.
7. Optionally receive contribution notifications and enable guild chat announcements.

---

### 📬 Guild Tax Payments by Mail

GuildGoldTax provides an alternative payment method for guild members who cannot access the guild bank or prefer to pay through the mailbox.

#### Initial Configuration

1. Open the GuildGoldTax addon settings.
2. Enable **Mail Payments**.
3. Enter the trusted bank character using the full character name and realm.

    Example: `Guildbanker-Blackrock`

4. Make sure the bank character is also using the latest compatible GuildGoldTax release and has mail payments configured.

Mail payment settings are stored per character and guild.

#### Paying Guild Taxes

1. Open a mailbox.
2. Locate the additional GuildGoldTax panel.
3. Check your outstanding guild taxes.
4. Click **Pay Guild Tax by Mail**.
5. Open the mail form if necessary.
6. Verify the recipient, unique payment reference and exact gold amount.
7. Send the letter using Blizzard's normal Send button.

The payment remains reserved until the bank character confirms receipt.

Once confirmed, the outstanding contribution is reduced, the payment is added to your statistics and another mail payment can be prepared.

**Important:** Do not send the same payment twice while waiting for confirmation. Mail postage is additional and is not counted as a guild contribution.

#### Receiving Payments as a Bank Character

The designated bank character receives a dedicated interface when opening the mailbox.

Available functions include:

- Display incoming guild tax letters.
- View the sender, gold amount and payment reference.
- Switch between available tax letters.
- Collect and confirm payments.
- Manage missing payment confirmations.
- Reconcile previously collected tax mail.

Whenever possible, use the GuildGoldTax **Collect & Confirm** button instead of Blizzard's Open All function.

Received payments are recorded and confirmations can be requested again if the original confirmation was missed.

The bank character should manually transfer the collected gold to the guild bank. Disable direct contribution tracking on the bank character to prevent these transfers from being counted as additional personal contributions.

#### Missing Payment Confirmations

If a payment has already been sent and collected but is still shown as reserved:

1. Open the mailbox with the paying character.
2. Click **Request Confirmation**.
3. Check the GuildGoldTax mailbox panel with the bank character.
4. If necessary, manually reconcile the previously collected payment.
5. Verify the sender, payment reference and amount before confirming.

Only confirm payments that have actually been received.

A reservation should only be cancelled if the letter has not been sent or the gold has been returned.

> Mail payments are subject to Blizzard's restrictions regarding realms, factions, mail delivery and gold transfers.

---

### 💬 Contribution Notifications & Guild Chat Announcements

GuildGoldTax can inform you about new contributions made by participating guild members.

**Example local notification:**

> GuildGoldTax: Player-Realm contributed 250 Gold.

**Example guild bank announcement:**

> \[GuildGoldTax\] Contributed 250 Gold to the guild bank.

#### Mail Payment Announcement Modes

For mail payments, you can choose between three announcement modes:

| Mode                     | Description                                                                   |
|---|---|
| Payer after confirmation | The paying character announces the contribution after receiving confirmation. |
| Banker on receipt        | The bank character announces the sender and received amount.                  |
| Off for mail payments    | No public announcements for mail payments.                                    |

**Example bank character announcement:**

> \[GuildGoldTax\] Received guild tax by mail from Player-Realm: 250 Gold.

Public guild chat announcements are disabled by default and can be enabled in the addon settings.

All participating characters should use the same mail announcement mode to avoid duplicate announcements.

Public announcements are subject to Blizzard's chat API restrictions.

### 📊 Guild Statistics & Overview

The GuildGoldTax overview provides information about participating guild members.

Available information includes:

- Character name and guild rank.
- Individual guild tax rate.
- Outstanding guild taxes.
- Contributions for the current month.
- Contributions for previous months.
- Total confirmed contributions per character.
- Combined contributions of all known participating guild members.

Enable **Only GuildGoldTax Users** to hide characters without known addon status information.

Previously synchronized offline characters remain visible. The combined contribution total is calculated independently of the visible filter.

Click a column header to sort by character name, rank, outstanding tax, one of the three displayed months or total contributions. Click the same header again to reverse the sort order. Unknown values remain at the end rather than being treated as zero. Hover over a cell to view its full value.

The tax rate slider above the member list lets you adjust your personal rate directly, in 1% steps. The regular addon settings remain available. Your changed rate is saved and shared with participating guild members.

### 🛒 Merchant Transaction Summary

Selling multiple items to a merchant can generate numerous individual gold transactions.

GuildGoldTax combines taxable merchant income into a single message when you close the merchant window.

**Example:**

> GuildGoldTax: Merchant visit: received 100 Gold (tax 10 Gold).

Taxes are still calculated during the merchant visit. Only the chat output is summarized to keep your chat window clean.

### 📢 Outstanding Taxes on Login

When logging into your character, GuildGoldTax displays your configured tax rate and currently outstanding contributions.

**Example:**

> GuildGoldTax: Your guild contribution rate is 10%. Outstanding tax: 125 Gold, 50 Silver.

### 🔐 Synchronization & Data Integrity

GuildGoldTax includes several checks designed to protect contribution statistics:

- Verification of incoming character identities.
- Binding contribution records to the actual sender.
- Validation of timestamps and gold amounts.
- Protection against unauthorized updates to other characters' records.
- Matching mail confirmations to the configured bank character.
- Unique mail payment references and duplicate credit protection.
- Automatic synchronization attempts after login.

Previously synchronized alternate character statistics remain available while those characters are offline. Each character must log in individually to transmit updated contribution records.

GuildGoldTax is a decentralized addon. Its statistics are not independently verified financial records, and it cannot guarantee protection against players modifying their own local addon data.

### 💰 Finance Dashboard & Shared Guild Ledger

Open GuildGoldTax using the minimap button and click **Finances** in the main window. The separate dashboard has a sidebar with the following sections:

| Section | Function |
|---|---|
| Overview | Recorded income, expenses, net ledger balance and known guild contributions. |
| Ledger | View booking history; authorized characters can record income, expenses and reversals. |
| Audit | Local consistency checks, invalid entry count and the last five reversals. |
| Permissions | The guild master grants or revokes booking and reversal rights for individual guild ranks. |
| Local Archive | Read-only access to earlier local bookkeeping entries, if available. |

#### Recording Income and Expenses

1. Open **Finances → Ledger**.
2. Enter a description, such as a guild material sale or a raid supply purchase (up to 70 UTF-8 bytes).
3. Enter the amount using the gold, silver and copper fields.
4. Click **Add income** or **Add expense**.
5. Wait for the booking to be confirmed and synchronized. Do not submit the same booking again while it is pending.

Each confirmed entry includes a unique sequential ID, timestamp, booking character, amount, description and transaction type.

To correct a booking, select the entry and click the reversal button twice to confirm. The original entry remains visible, and a linked reversal offsets its amount. The same booking cannot be reversed twice through the normal interface.

#### Permissions and Guild Ranks

By default, only the guild master can create and reverse bookings. The guild master can grant additional ranks these rights using the checkboxes in **Finances → Permissions**.

| Permission | Guild master | Authorized ranks | Other guild members |
|---|:---:|:---:|:---:|
| View finance overview and ledger | Yes | Yes | Yes |
| View audit | Yes | Yes | Yes |
| Record income and expenses | Yes | Yes | No |
| Reverse bookings | Yes | Yes | No |
| Manage rank permissions | Yes | No | No |

Permissions refer to the current in-game guild ranks. All participating GuildGoldTax users in the guild can read the shared ledger; it is not a private officer-only ledger.

#### Synchronization and Security

The guild master is the central authority for the shared ledger. Authorized members send booking requests, which the guild master's addon validates against the guild roster and granted ranks before committing and distributing them. No manual approval of each valid booking is required.

The guild master must be online with GuildGoldTax running, and the ledger and permissions must be synchronized, before other authorized ranks can submit bookings. If the guild master is offline, members can still read their last synchronized entries. Use **Sync now** in the dashboard to request an update.

The ledger is stored separately for each guild. Older local bookings remain in the read-only local archive and are not automatically imported. If the guild master changes or conflicting ledger data is detected, the shared book becomes read-only; automatic leadership transfer is not currently supported.

**Important:** The finance dashboard is a manual bookkeeping tool. It does not move gold, pay taxes or automatically book guild-bank or mail payments. The known contribution total is informational, not the actual guild bank balance. Record real income and expenses deliberately to avoid double counting. The ledger includes sender and rank checks, duplicate protection and consistency checks, but cannot provide cryptographic proof of actual payments or prevent a trusted guild master from manipulating their own local data.

### ⌨️ Chat Commands

Most everyday features are available directly through the user interface. Chat commands are provided as an additional option and for troubleshooting.

| Command | Description |
|---|---|
| `/ggtax` | Open or close GuildGoldTax |
| `/ggtax status` | Display outstanding contributions |
| `/ggtax sync` | Request guild-wide synchronization |
| `/ggtax diagnose` | Display extended diagnostic information |
| `/ggtax debug` | Enable or disable debug mode |
| `/ggtax mail` | Prepare or display a pending mail payment |
| `/ggtax mailinbox` | List eligible tax mail as the bank character |
| `/ggtax mailcollect <number> <subject>` | Collect and confirm a specific tax letter |
| `/ggtax mailcancel` | Display information about cancelling a mail reservation |
| `/ggtax mailcancel CONFIRM` | Explicitly cancel a pending mail reservation |
| `/ggtax finance` | Open the finance overview |
| `/ggtax dashboard` | Alias for the finance overview |
| `/ggtax ledger` | Open the shared ledger |
| `/ggtax ledger audit` | Open the ledger audit |
| `/ggtax finance overview` | Open the finance overview |
| `/ggtax finance ledger` | Open the ledger |
| `/ggtax finance audit` | Open the audit |
| `/ggtax finance rights` | Open guild rank permissions |
| `/ggtax finance archive` | Open the read-only local archive |

All commands are also available using `/guildgoldtax`. The `/ggtax dashboard` alias also accepts the same page names as `/ggtax finance`. The optional `income` and `expense` arguments for `finance`, `dashboard` or `ledger` only open the ledger; they do not create a booking. Use the buttons to record transactions.

The previous `/gt` command has been replaced to prevent conflicts with other guild tax addons.

### 🏦 Warband Auto Deposit

Automatically manage excess gold across your characters.

Configure how much gold your character should retain, and GuildGoldTax will attempt to deposit the remaining amount into your Warband Bank when it is opened.

**Example:**

|                    | Amount       |
|---|---|
| Character gold     | 150,000 Gold |
| Configured reserve | 25,000 Gold  |
| Warband deposit    | 125,000 Gold |

This feature is optional and configurable individually for each character.

### 🌍 Supported Languages

- 🇬🇧 English
- 🇩🇪 German
- 🇫🇷 French
- 🇧🇷 Portuguese (Brazil)
- 🇷🇺 Russian
- 🇪🇸 Spanish (Spain)
- 🇲🇽 Spanish (Mexico)
- 🇮🇹 Italian
- 🇰🇷 Korean
- 🇨🇳 Simplified Chinese
- 🇹🇼 Traditional Chinese

The addon interface, mailbox features, finance dashboard, rank permissions, settings and contribution notifications are localized. Some technical diagnostic messages remain in English to make troubleshooting easier.

### ❓ Frequently Asked Questions

**Does every guild member need GuildGoldTax?**

No. Individual tax calculation and payments work independently. Guild-wide synchronization requires the participating members to use a compatible version of GuildGoldTax.

**Can I disable automatic payments?**

Yes. Automatic guild bank payments can be enabled or disabled at any time.

**Can I configure my own tax rate?**

Yes. You can configure your personal tax rate between 0% and 100% in 1% increments directly in the main window or in the addon settings.

**Can voluntary guild bank deposits be tracked?**

Yes. Enable **Count Direct Contributions** in the addon settings.

**Can I pay my taxes without access to the guild bank?**

Yes. Enable mail payments and configure a trusted guild bank character.

**Does the bank character need GuildGoldTax?**

Yes. Both the paying character and the bank character need compatible GuildGoldTax releases for mail payment confirmations.

**Does the addon automatically send my gold by mail?**

No. GuildGoldTax prepares the payment, but you must verify the details and manually confirm the mail using Blizzard's Send button.

**Do I need to send another payment if confirmation is missing?**

No. Use the Request Confirmation button. The bank character can also reconcile previously collected mail after verifying the actual receipt.

**Can I make another mail payment while one is reserved?**

The existing reservation must first be confirmed or safely cancelled.

**Can a bank character be on the same WoW account?**

GuildGoldTax supports locally stored payment confirmations between characters using the same account-wide SavedVariables.

**Does GuildGoldTax support cross-realm guilds?**

Yes. GuildGoldTax supports cross-realm character identification and synchronization. Mail transfers remain subject to Blizzard's restrictions.

**Can I see contributions from offline alternate characters?**

Yes. Previously synchronized statistics remain available. Updated character data must be transmitted by the corresponding character when it logs in.

**Can I exclude mail and trade income?**

Yes. Both options can be configured independently.

**Why are guild member statistics missing?**

Make sure all participating guild members are using compatible releases of GuildGoldTax. Synchronization is requested automatically after login and can also be requested manually using `/ggtax sync`.

**Can every guild member edit the finance ledger?**

No. Only the guild master and ranks explicitly granted booking rights can create or reverse entries. Other participating members have read-only access.

**Can I book expenses while the guild master is offline?**

No. Other authorized ranks need the guild master's addon online and synchronized. The last synchronized ledger remains readable.

**Does the finance overview show the actual guild bank balance?**

No. The net balance reflects manually recorded income and expenses. Known contributions are shown separately and are not automatically added to the ledger.

**Can I delete an incorrect booking?**

No. Authorized users can reverse an entry, retaining the original for traceability.

**Does GuildGoldTax support WoW Classic?**

GuildGoldTax is developed for modern Retail World of Warcraft. Classic versions are not officially supported unless explicitly listed as compatible.

### 🐛 Bug Reports & Support

If you experience any problems or have suggestions, please use the official GitHub issue tracker:

https://github.com/BloodDragon2580/GuildGoldTax/issues

Please include your addon version, World of Warcraft version, screenshots and the output of:

`/ggtax diagnose`

Detailed reports help identify and resolve compatibility issues more efficiently. The shared finance features have not yet been fully verified in live gameplay; feedback from guilds testing them is particularly welcome.

---

## 🇩🇪 Deutsch

### 📝 Über das Addon

**GuildGoldTax** bringt das klassische Gildensteuer-System zurück nach World of Warcraft und kombiniert es mit einer modernen, flexiblen und automatisierten Beitragsverwaltung.

Berechne automatisch einen frei einstellbaren Prozentsatz deiner Gold-Einnahmen als Gildenbeitrag, behalte deine offenen Zahlungen im Überblick und sieh dir die Beiträge anderer teilnehmender Gildenmitglieder an.

Während du ganz normal spielst, übernimmt GuildGoldTax die Berechnungen im Hintergrund. Bezahle deine offenen Gildenbeiträge direkt über die Gildenbank oder alternativ per Post an einen festgelegten Bankcharakter deiner Gilde.

Zusätzlich verfügt GuildGoldTax über eine optionale **Kriegsmeuten-Autoeinzahlung**, mit der überschüssiges Gold automatisch in die Kriegsmeutenbank eingezahlt werden kann. Dabei bleibt eine individuell einstellbare Goldreserve auf deinem Charakter erhalten.

Das integrierte **Finanz-Dashboard** ergänzt das Addon um eine gemeinsame, manuell geführte Gildenbuchhaltung mit Einnahmen, Ausgaben, Buchungshistorie, Stornierungen und rangbasierter Rechteverwaltung.

Die meisten Funktionen lassen sich bequem über die Benutzeroberfläche bedienen, ohne dafür Chatbefehle verwenden zu müssen.

### ✨ Funktionen

- 📊 **Automatische Gildensteuer** – Berechnet automatisch einen einstellbaren Prozentsatz deiner anrechenbaren Gold-Einnahmen.
- 🎚️ **Flexible Steuersätze** – Individuell einstellbarer Steuersatz von 0 bis 100 % in einzelnen 1-%-Schritten.
- 🎛️ **Steuersatz-Slider** – Den persönlichen Steuersatz direkt im Hauptfenster per Schieberegler oder Zahleneingabe ändern.
- 💾 **Dauerhafte Speicherung** – Offene Beiträge, Zahlungshistorien und ausstehende Postzahlungen bleiben gespeichert.
- 🏦 **Gildenbank-Integration** – Zahle deine offenen Gildenbeiträge direkt in die Gildenbank ein.
- ⚡ **Automatische Zahlungen** – Offene Beiträge werden auf Wunsch beim Öffnen der Gildenbank automatisch eingezahlt.
- 💰 **Freiwillige Beiträge erfassen** – Direkte Einzahlungen in die Gildenbank können optional in der Statistik berücksichtigt werden.
- 📬 **Gildensteuer per Post** – Bezahle deine offenen Gildensteuern über den Briefkasten, auch ohne direkten Zugriff auf die Gildenbank.
- 👤 **Bankchar-Verwaltung** – Hinterlege einen vertrauenswürdigen Bankcharakter deiner Gilde als Zahlungsempfänger.
- 🖥️ **Integrierte Briefkasten-Oberfläche** – Zahlungen vorbereiten, Steuerpost abholen und Bestätigungen direkt über Buttons verwalten.
- ✅ **Zahlungsbestätigung** – Erfolgreiche Gildenbank-Einzahlungen und bestätigte Postzahlungen werden in der Statistik erfasst.
- 🔄 **Nachträgliche Zahlungsbestätigung** – Fehlende Bestätigungen erneut anfordern und bereits abgeholte Steuerpost nachträglich verbuchen.
- 🛡️ **Schutz vor doppelten Buchungen** – Eindeutige Zahlungsreferenzen helfen dabei, eine mehrfache Anrechnung derselben Postzahlung zu verhindern.
- 👥 **Gildenweite Synchronisierung** – Tausche Beitragsstatistiken mit anderen GuildGoldTax-Nutzern deiner Gilde aus.
- 🌐 **Realmübergreifende Unterstützung** – Charakterzuordnung und Synchronisierung über verschiedene Realms hinweg.
- 👤 **Twink-Statistiken** – Bereits synchronisierte Beiträge von Twinks bleiben auch sichtbar, wenn diese offline sind.
- 🔐 **Absenderüberprüfung** – Eingehende Beitragsdaten werden dem tatsächlichen Absender zugeordnet, um unberechtigte Änderungen fremder Statistiken zu verhindern.
- 🔄 **Automatische Login-Synchronisierung** – Fordert nach dem Einloggen automatisch Gildendaten an und führt zusätzliche Synchronisierungsversuche durch.
- 📅 **Mitgliederstatistik** – Zeigt offene Beiträge, individuelle Steuersätze, monatliche Einzahlungen und Gesamtbeiträge.
- 🧮 **Gesamtsumme der Gildenbeiträge** – Zeigt die bisher bekannten Beiträge aller teilnehmenden Gildenmitglieder zusammengefasst an.
- 🔍 **Addon-Nutzer-Filter** – Optional nur Charaktere anzeigen, von denen GuildGoldTax-Nutzungsinformationen bekannt sind.
- ↕️ **Sortierbare Mitgliederliste** – Charakternamen, Ränge, offene Steuern, Monatsbeiträge und Gesamtbeiträge auf- oder absteigend sortieren.
- 🪙 **Detaillierte Währungsanzeige** – Gold, Silber und Kupfer mit Tooltips für vollständige Werte in schmalen Tabellenspalten.
- 📈 **Finanz-Dashboard** – Erfasste Einnahmen, Ausgaben, Saldo und bekannte Gildenbeiträge in einem eigenen Fenster einsehen.
- 📒 **Gemeinsame Gildenbuchhaltung** – Einnahmen und Ausgaben manuell erfassen und getrennt nach Gilden synchronisieren.
- 🧾 **Buchungshistorie & Stornierungen** – Buchenden Charakter, Datum, Betrag und Verwendungszweck nachvollziehen. Fehlerhafte Buchungen durch verknüpfte Gegenbuchungen korrigieren, statt sie zu löschen.
- 🔍 **Buchungsprüfung** – Gespeicherte Einträge auf Unstimmigkeiten prüfen und letzte Stornierungen ansehen.
- 👑 **Rangbasierte Rechteverwaltung** – Der Gildenmeister legt fest, welche Ränge buchen und stornieren dürfen. Andere teilnehmende Mitglieder haben Lesezugriff.
- 🔄 **Synchronisierung der Gildenfinanzen** – Der Gildenmeister prüft und verteilt Buchungen sowie Berechtigungen.
- 🗃️ **Lokales Archiv** – Frühere lokale Buchungen, sofern vorhanden, einsehen, ohne sie automatisch in die gemeinsame Buchhaltung zu übernehmen.
- 🔔 **Beitragsbenachrichtigungen** – Erhalte lokale Chat-Nachrichten über neu synchronisierte Beiträge anderer Gildenmitglieder.
- 💬 **Gildenchat-Ankündigungen** – Erfolgreiche Gildenbank-Einzahlungen und bestätigte Postzahlungen optional im Gildenchat ankündigen.
- 📥 **Bankchar-Benachrichtigungen** – Zeigt an, von welchem Charakter wie viel Steuer-Gold per Post eingegangen ist.
- 🛒 **Händler-Zusammenfassung** – Fasst steuerpflichtige Händler-Einnahmen beim Schließen des Händlerfensters in einer einzigen Chat-Nachricht zusammen.
- 📢 **Steuerübersicht beim Login** – Zeigt beim Einloggen die aktuell offenen Steuerschulden an.
- ✉️ **Post-Gold ignorieren** – Normales Gold aus der Post kann von der Steuerberechnung ausgeschlossen werden.
- 🤝 **Handels-Gold ignorieren** – Gold aus Spielerhandel kann separat ausgeschlossen werden.
- 📜 **Transaktions-Log** – Optionale Chat-Ausgaben für Einnahmen, Zahlungen und Synchronisierungen.
- 🗺️ **Minimap-Button** – Schneller Zugriff auf die GuildGoldTax-Übersicht.
- 🏦 **Kriegsmeuten-Autoeinzahlung** – Überschüssiges Gold automatisch in die Kriegsmeutenbank verschieben.
- 💼 **Individuelle Goldreserve** – Lege für jeden Charakter fest, wie viel Gold er behalten soll.
- 🛠️ **Erweiterte Diagnose** – Erleichtert die Fehlersuche bei Zahlungen, Synchronisierungen und Sicherheitsprüfungen.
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
4. Bezahle deine offenen Steuern über die Gildenbank oder per Post.
5. Bestätigte Zahlungen werden in deiner Beitragshistorie gespeichert.
6. Die Beitragsstatistiken werden mit teilnehmenden Gildenmitgliedern synchronisiert.
7. Aktiviere auf Wunsch Beitragsbenachrichtigungen und Gildenchat-Ankündigungen.

---

### 📬 Gildensteuer per Post

GuildGoldTax bietet eine alternative Zahlungsmöglichkeit für Gildenmitglieder, die keinen Zugriff auf die Gildenbank haben oder ihre Steuern lieber über den Briefkasten bezahlen möchten.

#### Einrichtung

1. Öffne die GuildGoldTax-Einstellungen.
2. Aktiviere **Postzahlungen**.
3. Hinterlege den vertrauenswürdigen Bankcharakter deiner Gilde mit vollständigem Namen und Realm.

    Beispiel: `Gildenbanker-Blackrock`

4. Stelle sicher, dass auch der Bankchar GuildGoldTax in einer aktuellen kompatiblen Version verwendet und die Postzahlung entsprechend eingerichtet hat.

Die Einstellungen für Postzahlungen werden pro Charakter und Gilde gespeichert.

#### Gildensteuer bezahlen

1. Öffne einen Briefkasten.
2. Neben dem normalen WoW-Postfenster erscheint der zusätzliche GuildGoldTax-Bereich.
3. Überprüfe deine aktuell offenen Gildensteuern.
4. Klicke auf **Gildensteuer per Post zahlen**.
5. Öffne bei Bedarf das normale Postformular.
6. Überprüfe den Empfänger, den eindeutigen Betreff und den genauen Goldbetrag.
7. Verschicke den Brief über den normalen Senden-Button von Blizzard.

Die Zahlung bleibt zunächst reserviert, bis der Bankchar den Erhalt des Goldes bestätigt hat.

Nach erfolgreicher Bestätigung werden die offenen Steuern reduziert, der Beitrag wird in der Statistik erfasst und eine weitere Postzahlung ist möglich.

**Wichtig:** Verschicke dieselbe Zahlung nicht mehrfach, während du auf die Bestätigung wartest. Die zusätzlichen Portokosten werden nicht als Gildenbeitrag angerechnet.

#### Zahlungen als Bankchar empfangen

Der hinterlegte Bankchar erhält beim Öffnen des Briefkastens eine eigene Benutzeroberfläche.

Dort stehen folgende Funktionen zur Verfügung:

- Eingegangene Steuerbriefe anzeigen.
- Absender, Goldbetrag und Zahlungsreferenz einsehen.
- Zwischen mehreren Steuerbriefen wechseln.
- Steuerpost abholen und bestätigen.
- Fehlende Zahlungsbestätigungen verwalten.
- Bereits abgeholte Steuerpost nachträglich verbuchen.

Verwende nach Möglichkeit den GuildGoldTax-Button **Abholen & bestätigen** anstelle der normalen WoW-Funktion „Alle öffnen“.

Erhaltene Zahlungen werden gespeichert und Bestätigungen können bei Bedarf erneut angefordert werden.

Das eingesammelte Gold sollte der Bankchar anschließend manuell in die Gildenbank einzahlen. Beim Bankchar sollte das Erfassen direkter Beiträge deaktiviert werden, damit die Weiterleitung des Goldes nicht zusätzlich als eigener Gildenbeitrag gewertet wird.

#### Fehlende Zahlungsbestätigungen

Falls eine Zahlung bereits verschickt und abgeholt wurde, aber weiterhin als reserviert angezeigt wird:

1. Öffne mit dem zahlenden Charakter einen Briefkasten.
2. Klicke auf **Bestätigung anfragen**.
3. Überprüfe mit dem Bankchar den GuildGoldTax-Bereich am Briefkasten.
4. Bestätige bei Bedarf die bereits abgeholte Steuerpost nachträglich.
5. Überprüfe vor der Bestätigung den Absender, die Zahlungsreferenz und den Goldbetrag.

Bestätige ausschließlich Zahlungen, die tatsächlich eingegangen sind.

Eine Reservierung sollte nur abgebrochen werden, wenn der Brief noch nicht verschickt wurde oder das Gold zurückgekommen ist.

> Bei Postzahlungen gelten weiterhin die Einschränkungen von Blizzard bezüglich Realms, Fraktionen, Postzustellung und Goldtransfers.

---

### 💬 Beitragsbenachrichtigungen & Gildenchat-Ankündigungen

GuildGoldTax kann dich über neue Beiträge anderer teilnehmender Gildenmitglieder informieren.

**Beispiel einer lokalen Chat-Nachricht:**

> GuildGoldTax: Spieler-Realm hat beigetragen: 250 Gold.

**Beispiel einer Gildenbank-Ankündigung:**

> \[GuildGoldTax\] 250 Gold in die Gildenbank eingezahlt.

#### Ankündigungsmodi für Postzahlungen

Für Postzahlungen stehen drei unterschiedliche Einstellungsmöglichkeiten zur Verfügung:

| Einstellung             | Beschreibung                                                                  |
|---|---|
| Zahler nach Bestätigung | Der zahlende Charakter kündigt den Beitrag nach erfolgreicher Bestätigung an. |
| Bankchar bei Golderhalt | Der Bankchar meldet den Absender und den erhaltenen Goldbetrag.               |
| Aus für Postzahlungen   | Keine öffentlichen Ankündigungen für Postzahlungen.                           |

**Beispiel einer Nachricht des Bankchars:**

> \[GuildGoldTax\] Steuerpost von Spieler-Realm erhalten: 250 Gold.

Öffentliche Gildenchat-Nachrichten sind standardmäßig deaktiviert und können jederzeit in den Addon-Einstellungen aktiviert werden.

Damit keine doppelten Nachrichten erscheinen, sollten alle teilnehmenden Charaktere denselben Ankündigungsmodus für Postzahlungen verwenden.

Öffentliche Nachrichten unterliegen den Chat-API-Einschränkungen von Blizzard.

### 📊 Gildenstatistik & Mitgliederübersicht

Die GuildGoldTax-Übersicht bietet zahlreiche Informationen über teilnehmende Gildenmitglieder.

Angezeigt werden unter anderem:

- Charaktername und Gildenrang.
- Individueller Gildensteuer-Satz.
- Aktuell offene Gildensteuern.
- Beiträge des aktuellen Monats.
- Beiträge der vorherigen Monate.
- Gesamte bestätigte Beiträge pro Charakter.
- Gesamtsumme aller bekannten Gildenbeiträge.

Mit der Option **Nur GuildGoldTax-Nutzer** können Charaktere ausgeblendet werden, von denen keine Addon-Statusinformationen bekannt sind.

Bereits synchronisierte Offline-Charaktere bleiben weiterhin sichtbar. Die Gesamtsumme wird unabhängig vom ausgewählten Anzeigefilter berechnet.

Klicke auf eine Spaltenüberschrift, um nach Charaktername, Rang, offenen Steuern, einem der drei angezeigten Monate oder Gesamtbeiträgen zu sortieren. Ein erneuter Klick kehrt die Sortierrichtung um. Unbekannte Werte stehen am Ende und werden nicht als null gewertet. Wenn du mit der Maus über eine Tabellenzelle fährst, kannst du den vollständigen Wert sehen.

Über den Steuersatz-Slider oberhalb der Mitgliederliste kannst du deinen persönlichen Steuersatz direkt in 1-%-Schritten ändern. Die normalen Addon-Einstellungen bleiben ebenfalls verfügbar. Der geänderte Steuersatz wird gespeichert und mit teilnehmenden Gildenmitgliedern synchronisiert.

### 🛒 Händler-Zusammenfassung

Beim Verkauf mehrerer Gegenstände an einen Händler können zahlreiche einzelne Goldtransaktionen entstehen.

GuildGoldTax fasst die steuerpflichtigen Händler-Einnahmen beim Schließen des Händlerfensters in einer einzigen Chat-Nachricht zusammen.

**Beispiel:**

> GuildGoldTax: Händlerbesuch: 100 Gold erhalten (Steuer 10 Gold).

Die Steuern werden weiterhin während des Händlerbesuchs berechnet. Lediglich die Chat-Ausgabe wird zusammengefasst, damit dein Chatfenster übersichtlich bleibt.

### 📢 Offene Steuern beim Login

Beim Einloggen zeigt GuildGoldTax direkt den eingestellten Steuersatz sowie die aktuell offenen Gildensteuern an.

**Beispiel:**

> GuildGoldTax: Es fallen 10 % Steuern zugunsten deiner Gilde an. Derzeit offene Steuern: 125 Gold, 50 Silber.

Dadurch weißt du bereits beim Einloggen, wie viel Gold du noch an deine Gilde zahlen musst.

### 🔐 Synchronisierung & Datensicherheit

GuildGoldTax enthält verschiedene Sicherheitsprüfungen zum Schutz der Beitragsstatistiken:

- Überprüfung eingehender Charakteridentitäten.
- Zuordnung von Beitragsdaten zum tatsächlichen Absender.
- Überprüfung von Zeitstempeln und Goldbeträgen.
- Schutz vor unberechtigten Änderungen fremder Charakterstatistiken.
- Zuordnung von Postbestätigungen zum hinterlegten Bankchar.
- Eindeutige Zahlungsreferenzen und Schutz vor mehrfacher Anrechnung.
- Automatische Synchronisierungsversuche nach dem Login.

Bereits synchronisierte Twink-Statistiken bleiben auch im Offline-Zustand verfügbar. Jeder Charakter muss sich jedoch selbst einloggen, um seine aktualisierten Beitragsdaten zu übertragen.

GuildGoldTax ist ein dezentrales Addon. Die Statistiken sind keine unabhängig verifizierten Zahlungsnachweise. Eine vollständige Absicherung gegen Spieler, die ihre eigenen lokalen Addon-Daten verändern, ist nicht möglich.

### 💰 Finanz-Dashboard & gemeinsame Gildenbuchhaltung

Öffne GuildGoldTax über den Minimap-Button und klicke im Hauptfenster auf **Finanzen**. Das separate Dashboard verfügt über eine Seitennavigation mit folgenden Bereichen:

| Bereich | Funktion |
|---|---|
| Übersicht | Erfasste Einnahmen, Ausgaben, Buchhaltungssaldo und bekannte Gildenbeiträge. |
| Buchungen | Buchungshistorie einsehen; berechtigte Charaktere können Einnahmen, Ausgaben und Stornierungen erfassen. |
| Prüfung | Lokale Plausibilitätsprüfung, Anzahl ungültiger Einträge und die letzten fünf Stornierungen. |
| Berechtigungen | Der Gildenmeister kann einzelnen Gildenrängen Buchungs- und Stornorechte erteilen oder entziehen. |
| Lokales Archiv | Lesezugriff auf frühere lokale Buchungen, sofern vorhanden. |

#### Einnahmen und Ausgaben erfassen

1. Öffne **Finanzen → Buchungen**.
2. Gib einen Verwendungszweck ein, z. B. Verkauf von Gildenmaterialien oder Kauf von Raid-Verbrauchsmaterial (maximal 70 UTF-8-Bytes).
3. Trage den Betrag in die Felder für Gold, Silber und Kupfer ein.
4. Klicke auf **Einnahme buchen** oder **Ausgabe buchen**.
5. Warte, bis die Buchung bestätigt und synchronisiert wurde. Solange sie aussteht, solltest du dieselbe Buchung nicht erneut absenden.

Jede bestätigte Buchung enthält eine eindeutige fortlaufende Nummer, Datum und Uhrzeit, den buchenden Charakter, den Betrag, den Verwendungszweck und die Buchungsart.

Um einen Fehler zu korrigieren, wähle die Buchung aus und klicke zur Bestätigung zweimal auf den Stornieren-Button. Die ursprüngliche Buchung bleibt sichtbar und wird durch eine verknüpfte Gegenbuchung ausgeglichen. Über die normale Oberfläche kann dieselbe Buchung nicht zweimal storniert werden.

#### Berechtigungen und Gildenränge

Standardmäßig darf ausschließlich der Gildenmeister Buchungen erstellen und stornieren. Über die Checkboxen unter **Finanzen → Berechtigungen** kann er weiteren Gildenrängen diese Rechte erteilen.

| Berechtigung | Gildenmeister | Freigegebene Ränge | Andere Gildenmitglieder |
|---|:---:|:---:|:---:|
| Finanzübersicht und Buchungshistorie ansehen | Ja | Ja | Ja |
| Buchungsprüfung ansehen | Ja | Ja | Ja |
| Einnahmen und Ausgaben erfassen | Ja | Ja | Nein |
| Buchungen stornieren | Ja | Ja | Nein |
| Rangberechtigungen verwalten | Ja | Nein | Nein |

Die Berechtigungen beziehen sich auf die tatsächlichen Gildenränge in WoW. Alle teilnehmenden GuildGoldTax-Nutzer der Gilde haben Lesezugriff auf die gemeinsame Buchhaltung. Es handelt sich nicht um eine ausschließlich für Offiziere sichtbare Buchhaltung.

#### Synchronisierung und Sicherheit

Der Gildenmeister ist die zentrale Instanz der gemeinsamen Buchhaltung. Berechtigte Mitglieder senden Buchungsanfragen, die das Addon des Gildenmeisters anhand der Gildenliste und freigegebenen Ränge prüft, verbucht und verteilt. Gültige Buchungen müssen nicht einzeln manuell bestätigt werden.

Der Gildenmeister muss mit aktiviertem GuildGoldTax online sein und die Buchhaltung sowie die Berechtigungen müssen synchronisiert sein, bevor andere berechtigte Ränge Buchungen erfassen können. Ist der Gildenmeister offline, können Mitglieder weiterhin ihre zuletzt synchronisierten Buchungen einsehen. Über **Jetzt synchronisieren** kann im Dashboard eine Aktualisierung angefordert werden.

Die Buchhaltung wird getrennt nach Gilden gespeichert. Frühere lokale Buchungen bleiben im schreibgeschützten lokalen Archiv und werden nicht automatisch übernommen. Bei einem Gildenmeisterwechsel oder widersprüchlichen Buchungsdaten wird die gemeinsame Buchhaltung schreibgeschützt. Eine automatische Übergabe an einen neuen Gildenmeister wird derzeit nicht unterstützt.

**Wichtig:** Das Finanz-Dashboard ist eine manuell geführte Buchhaltung. Es bewegt kein Gold, bezahlt keine Steuern und verbucht Gildenbank- oder Postzahlungen nicht automatisch. Die bekannten Gildenbeiträge sind eine separate Information und entsprechen nicht dem tatsächlichen Gildenbankkontostand. Einnahmen und Ausgaben sollten bewusst erfasst werden, um Doppelbuchungen zu vermeiden. Absender- und Rangprüfungen, Schutz vor doppelten Buchungen und Plausibilitätsprüfungen sind enthalten. Sie sind jedoch kein kryptografischer Zahlungsnachweis und können eine Manipulation lokaler Daten durch den vertrauenswürdigen Gildenmeister nicht vollständig verhindern.

### ⌨️ Chatbefehle

Die meisten alltäglichen Funktionen lassen sich direkt über die Benutzeroberfläche bedienen. Chatbefehle stehen zusätzlich als Alternative und zur Fehlerdiagnose zur Verfügung.

| Befehl | Beschreibung |
|---|---|
| `/ggtax` | GuildGoldTax öffnen oder schließen |
| `/ggtax status` | Offene Gildenbeiträge anzeigen |
| `/ggtax sync` | Gildensynchronisierung anfordern |
| `/ggtax diagnose` | Erweiterte Diagnoseinformationen anzeigen |
| `/ggtax debug` | Debug-Modus aktivieren oder deaktivieren |
| `/ggtax mail` | Postzahlung vorbereiten oder ausstehende Postzahlung anzeigen |
| `/ggtax mailinbox` | Passende Steuerpost als Bankchar anzeigen |
| `/ggtax mailcollect <Nummer> <Betreff>` | Bestimmten Steuerbrief abholen und bestätigen |
| `/ggtax mailcancel` | Hinweise zum Abbrechen einer Postreservierung anzeigen |
| `/ggtax mailcancel CONFIRM` | Ausstehende Postreservierung ausdrücklich abbrechen |
| `/ggtax finance` | Finanzübersicht öffnen |
| `/ggtax dashboard` | Alternativer Befehl für die Finanzübersicht |
| `/ggtax ledger` | Gemeinsame Buchhaltung öffnen |
| `/ggtax ledger audit` | Buchungsprüfung öffnen |
| `/ggtax finance overview` | Finanzübersicht öffnen |
| `/ggtax finance ledger` | Buchungen öffnen |
| `/ggtax finance audit` | Buchungsprüfung öffnen |
| `/ggtax finance rights` | Rangberechtigungen öffnen |
| `/ggtax finance archive` | Schreibgeschütztes lokales Archiv öffnen |

Alternativ können alle Befehle auch mit `/guildgoldtax` verwendet werden. `/ggtax dashboard` akzeptiert dieselben Seitennamen wie `/ggtax finance`. Die optionalen Argumente `income` und `expense` bei `finance`, `dashboard` oder `ledger` öffnen lediglich die Buchungsansicht; sie erstellen keine Buchung. Zum Buchen werden die Buttons verwendet.

Der bisherige Befehl `/gt` wurde ersetzt, um Konflikte mit anderen Gildensteuer-Addons zu vermeiden.

### 🏦 Kriegsmeuten-Autoeinzahlung

Verwalte überschüssiges Gold deiner Charaktere ganz bequem automatisch.

Lege fest, wie viel Gold dein Charakter behalten soll. Beim Öffnen der Kriegsmeutenbank kann GuildGoldTax den überschüssigen Betrag automatisch einzahlen.

**Beispiel:**

|                          | Betrag       |
|---|---|
| Charaktergold            | 150.000 Gold |
| Eingestellte Goldreserve | 25.000 Gold  |
| Kriegsmeuten-Einzahlung  | 125.000 Gold |

Diese Funktion ist optional und für jeden Charakter individuell einstellbar.

### 🌍 Unterstützte Sprachen

- 🇬🇧 Englisch
- 🇩🇪 Deutsch
- 🇫🇷 Französisch
- 🇧🇷 Portugiesisch (Brasilien)
- 🇷🇺 Russisch
- 🇪🇸 Spanisch (Spanien)
- 🇲🇽 Spanisch (Mexiko)
- 🇮🇹 Italienisch
- 🇰🇷 Koreanisch
- 🇨🇳 Vereinfachtes Chinesisch
- 🇹🇼 Traditionelles Chinesisch

Die Benutzeroberfläche, Briefkasten-Funktionen, das Finanz-Dashboard, die Rechteverwaltung, Einstellungen und Beitragsbenachrichtigungen sind mehrsprachig verfügbar. Einige technische Diagnosemeldungen bleiben zur einfacheren Fehleranalyse auf Englisch.

### ❓ Häufig gestellte Fragen

**Muss jedes Gildenmitglied GuildGoldTax installiert haben?**

Nein. Die eigene Steuerberechnung und Einzahlung funktionieren unabhängig. Für die gildenweite Synchronisierung benötigen die teilnehmenden Mitglieder eine kompatible Version von GuildGoldTax.

**Kann ich automatische Zahlungen deaktivieren?**

Ja. Automatische Gildenbank-Einzahlungen können jederzeit aktiviert oder deaktiviert werden.

**Kann ich meinen eigenen Steuersatz einstellen?**

Ja. Der persönliche Steuersatz lässt sich zwischen 0 und 100 % in einzelnen 1-%-Schritten direkt im Hauptfenster oder in den Addon-Einstellungen einstellen.

**Können freiwillige Einzahlungen erfasst werden?**

Ja. Aktiviere dazu in den Einstellungen die Option zum Erfassen direkter Beiträge.

**Kann ich meine Steuern ohne Zugriff auf die Gildenbank bezahlen?**

Ja. Aktiviere die Postzahlung und hinterlege einen vertrauenswürdigen Bankcharakter deiner Gilde.

**Benötigt der Bankchar ebenfalls GuildGoldTax?**

Ja. Sowohl der zahlende Charakter als auch der Bankchar benötigen eine kompatible Version von GuildGoldTax, damit Zahlungsbestätigungen verarbeitet werden können.

**Verschickt das Addon mein Gold automatisch per Post?**

Nein. GuildGoldTax bereitet die Zahlung vor. Du musst die Angaben überprüfen und den Versand über den normalen Senden-Button von Blizzard bestätigen.

**Muss ich erneut Gold verschicken, wenn eine Bestätigung fehlt?**

Nein. Verwende den Button „Bestätigung anfragen“. Der Bankchar kann bereits abgeholte Zahlungen nach Überprüfung auch nachträglich bestätigen.

**Kann ich eine weitere Postzahlung durchführen, während eine Zahlung reserviert ist?**

Die bestehende Reservierung muss zunächst bestätigt oder unter den beschriebenen Voraussetzungen sicher abgebrochen werden.

**Kann sich der Bankchar auf demselben WoW-Account befinden?**

GuildGoldTax unterstützt lokal gespeicherte Zahlungsbestätigungen zwischen Charakteren, die dieselben accountweiten SavedVariables verwenden.

**Unterstützt GuildGoldTax realmübergreifende Gilden?**

Ja. GuildGoldTax unterstützt realmübergreifende Charakterzuordnung und Synchronisierung. Für den Postversand gelten weiterhin die Einschränkungen von Blizzard.

**Kann ich Beiträge von Offline-Twinks sehen?**

Ja. Bereits synchronisierte Statistiken bleiben verfügbar. Aktualisierte Charakterdaten müssen vom jeweiligen Charakter bei dessen Login übertragen werden.

**Kann ich Gold aus Post und Handel ausschließen?**

Ja. Beide Optionen können unabhängig voneinander eingestellt werden.

**Warum werden keine Beiträge anderer Gildenmitglieder angezeigt?**

Stelle sicher, dass alle teilnehmenden Gildenmitglieder eine aktuelle kompatible Version von GuildGoldTax verwenden. Die Synchronisierung erfolgt automatisch nach dem Login und kann zusätzlich mit `/ggtax sync` manuell angefordert werden.

**Kann jedes Gildenmitglied die Buchhaltung bearbeiten?**

Nein. Nur der Gildenmeister und ausdrücklich freigegebene Gildenränge dürfen buchen oder stornieren. Andere teilnehmende Mitglieder haben Lesezugriff.

**Kann ich Ausgaben buchen, wenn der Gildenmeister offline ist?**

Nein. Andere berechtigte Ränge benötigen das online verfügbare und synchronisierte Addon des Gildenmeisters. Die zuletzt synchronisierte Buchhaltung bleibt lesbar.

**Zeigt die Finanzübersicht den tatsächlichen Gildenbankkontostand?**

Nein. Der Saldo ergibt sich aus den manuell erfassten Einnahmen und Ausgaben. Bekannte Gildenbeiträge werden separat angezeigt und nicht automatisch verbucht.

**Kann ich eine fehlerhafte Buchung löschen?**

Nein. Berechtigte Nutzer können eine Buchung stornieren. Der ursprüngliche Eintrag bleibt zur Nachvollziehbarkeit erhalten.

**Funktioniert GuildGoldTax mit WoW Classic?**

GuildGoldTax wird für das moderne Retail World of Warcraft entwickelt. Classic-Versionen werden nur unterstützt, wenn sie ausdrücklich als kompatibel angegeben sind.

### 🐛 Fehlermeldungen & Support

Solltest du Fehler feststellen oder Verbesserungsvorschläge haben, nutze bitte den offiziellen GitHub-Issue-Tracker:

https://github.com/BloodDragon2580/GuildGoldTax/issues

Gib bei Fehlermeldungen möglichst deine Addon-Version, die World-of-Warcraft-Version, Screenshots sowie die Ausgabe des folgenden Befehls an:

`/ggtax diagnose`

Ausführliche Fehlerberichte helfen dabei, Probleme schneller zu identifizieren und zu beheben. Die gemeinsame Finanzbuchhaltung wurde noch nicht vollständig im laufenden Spiel überprüft; Rückmeldungen von testenden Gilden sind daher besonders willkommen.

---

## 🔄 Formerly GildenSteuer / Ehemals GildenSteuer

GuildGoldTax is the international successor to GildenSteuer. Existing installations, saved settings and contribution histories remain compatible.

GuildGoldTax ist die internationale Weiterentwicklung von GildenSteuer. Bestehende Installationen, gespeicherte Einstellungen und Beitragsstatistiken bleiben kompatibel.

---

## ❤️ Support the Development / Unterstütze die Entwicklung

GuildGoldTax is developed with passion for the World of Warcraft community.

Community feedback, suggestions, testing and bug reports are always welcome and help shape the future of GuildGoldTax!

GuildGoldTax wird mit Leidenschaft für die World-of-Warcraft-Community entwickelt.

Feedback, Verbesserungsvorschläge, gemeinsame Tests und Fehlermeldungen sind jederzeit willkommen und helfen bei der Weiterentwicklung von GuildGoldTax!

**Developed by BloodDragon2580 | Nexus Gaming**

**Happy gaming & happy guild contributing!**
