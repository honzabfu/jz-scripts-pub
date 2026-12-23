# jz-MfaGaps

**Version 11** (2026-12-23)

[English](#english) · [Česky](#česky)

![Gaps tab: summary and applications](screenshot.png)

*Anonymized lab data. The screenshot shows version 11.*

## English

Successful user sign-ins where MFA was not required, by application, user, resource, client, operating system and country.

### What it shows

| Tab | Content |
| --- | --- |
| Gaps | Summary; applications → users → the newest 500 records with the applied CA policies |
| Breakdown | MFA method, resource, client and protocol, operating system, country |
| Data | Arrival of both logs in the last 30 days |

### Prerequisites

- Entra ID diagnostic settings sending to Log Analytics: `SigninLogs`, `AADNonInteractiveUserSignInLogs`.
- Read access to the workspace.

### Deployment

1. Entra admin center > **Entra ID > Monitoring & health > Workbooks > New**.
2. **Advanced Editor** (`</>`), **Gallery Template**, paste the content of `jz-MfaGaps.workbook`, **Apply**.
3. **Done Editing > Save**. An unsaved workbook is discarded when you close the tab.

The workspace comes from the default resource of the workbook. To update, open the saved workbook, replace the content in the Advanced Editor and save.

### Usage

- Select `Time range` and the filters `Users`, `Client`, `Network`, `Device`, `Resources`.
- Selecting an application and a user filters the tables below; click again to clear the selection.

### Keep in mind

- Counted are successful sign-ins to resources in your own tenant, including guests.
- `singleFactorAuthentication` does not mean the session never passed MFA earlier, see [Microsoft Learn](https://learn.microsoft.com/entra/identity/authentication/howto-mfa-reporting).
- Columns: `SingleFactor` (one factor required), `MfaRequired`, `Unknown` (the log does not state the requirement).
- `SingleFactorPctOfKnown` is calculated only from sign-ins with a known requirement. `KnownPct` shows how many those are; if it is low, do not rely on the share.
- Interactive and non-interactive sign-ins are counted separately.
- The MFA method table counts only interactive sign-ins that required MFA. `Previously satisfied (claim in token)` means that no method was used at that sign-in. The log can be incomplete shortly after a sign-in, see [Microsoft Learn](https://learn.microsoft.com/entra/identity/authentication/howto-mfa-reporting#view-the-microsoft-entra-sign-in-logs).
- Sign-ins of your users to other tenants are not shown.
- Tables are limited to 1000 rows.
- An empty device or location value usually means an unregistered device or an untrusted network, so the filters keep it in `Not managed or not reported` and `Not trusted or not reported`.
- `No recent data` on the `Data` tab = nothing for longer than usual (`WarnAfterHours`, 1 to 7 days). `SuccessWithoutTenant` = successful sign-ins left out because the log has no tenant ID.

### Origin

The filters are based on the Microsoft template [MultiFactorAuthenticationGaps](https://github.com/microsoft/Application-Insights-Workbooks/tree/master/Workbooks/Azure%20Active%20Directory/MultiFactorAuthenticationGaps) (MIT License, Copyright (c) Microsoft Corporation); the queries are rewritten.

## Česky

Texty workbooku jsou anglicky.

Úspěšná přihlášení uživatelů, u kterých nebylo vyžadováno MFA, podle aplikace, uživatele, resource, klienta, operačního systému a země.

### Co ukazuje

| Záložka | Obsah |
| --- | --- |
| Gaps | Souhrn; aplikace → uživatelé → posledních 500 záznamů s použitými CA politikami |
| Breakdown | Metoda MFA, resource, klient a protokol, operační systém, země |
| Data | Přicházení obou logů za posledních 30 dní |

### Předpoklady

- Diagnostic settings Entra ID do Log Analytics: `SigninLogs`, `AADNonInteractiveUserSignInLogs`.
- Čtecí přístup k workspace.

### Nasazení

1. Entra admin center > **Entra ID > Monitoring & health > Workbooks > New**.
2. **Advanced Editor** (`</>`), šablona **Gallery Template**, vložit obsah `jz-MfaGaps.workbook`, **Apply**.
3. **Done Editing > Save**. Bez uložení se workbook po zavření karty zahodí.

Workspace se bere z výchozího zdroje workbooku. Při aktualizaci otevřít uložený workbook, nahradit obsah v Advanced Editoru a uložit.

### Použití

- Zvolit `Time range` a filtry `Users`, `Client`, `Network`, `Device`, `Resources`.
- Výběr aplikace a uživatele filtruje navazující tabulky; dalším kliknutím se výběr zruší.

### Na co myslet

- Počítají se úspěšná přihlášení k resource ve vlastním tenantu, včetně hostů.
- `singleFactorAuthentication` neznamená, že relace neprošla MFA dříve, viz [Microsoft Learn](https://learn.microsoft.com/entra/identity/authentication/howto-mfa-reporting).
- Sloupce: `SingleFactor` (požadován jeden faktor), `MfaRequired` (požadováno MFA), `Unknown` (log požadavek neuvádí).
- `SingleFactorPctOfKnown` se počítá jen z přihlášení se známým požadavkem. `KnownPct` ukazuje, kolik jich je; při nízké hodnotě se o podíl neopírat.
- Interaktivní a neinteraktivní přihlášení se počítají zvlášť.
- Tabulka metod MFA počítá jen interaktivní přihlášení s vyžadovaným MFA. `Previously satisfied (claim in token)` znamená, že při tomto přihlášení se žádná metoda nepoužila. Log může být krátce po přihlášení neúplný, viz [Microsoft Learn](https://learn.microsoft.com/entra/identity/authentication/howto-mfa-reporting#view-the-microsoft-entra-sign-in-logs).
- Přihlášení vašich uživatelů do cizích tenantů workbook neukazuje.
- Tabulky mají limit 1000 řádků.
- Prázdný údaj o zařízení nebo síti obvykle znamená neregistrované zařízení nebo nedůvěryhodnou síť, proto ho filtry nechávají v `Not managed or not reported` a `Not trusted or not reported`.
- `No recent data` na záložce `Data` = nic nepřišlo déle než obvykle (`WarnAfterHours`, 1 až 7 dní). `SuccessWithoutTenant` = úspěšná přihlášení vynechaná, protože log neobsahuje ID tenantu.

### Původ

Filtry vycházejí z Microsoft šablony [MultiFactorAuthenticationGaps](https://github.com/microsoft/Application-Insights-Workbooks/tree/master/Workbooks/Azure%20Active%20Directory/MultiFactorAuthenticationGaps) (MIT License, Copyright (c) Microsoft Corporation); dotazy jsou přepsané.
