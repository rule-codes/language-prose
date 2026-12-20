# language-prose

Use this package when you need to check prose against a house's rules: the form of address it uses, dates that have passed, its spelling and its links. The `Language Prose` product holds `Language.Prose.Rule`, a pure rule over a `Language.Prose.Document` (a text, its language and its links) and a `Language.Prose.Context` (today's date, and the link targets that answered no page). A finding is a `Diagnostic.Record` of the package diagnostic, with a 1-based line and column, so a prose finding and a code finding have one form.

The package reads no network and no clock. The caller says what today is and which links are dead.

## Rules

| Rule | Id | Finds |
|---|---|---|
| `.address(.informal)`, `.address(.formal)` | `address` | A pronoun of the other form of address. Dutch: *u*, *uw* against *je*, *jij*, *jou*, *jouw*. A language without a table finds nothing. |
| `.passed` | `passed date` | A month and year, with an optional day or range of days (*12–19 juni 2026*), that ended before today. Dutch and English month names. |
| `.spelling(corrections)` | `spelling` | A word that the house's corrections map names, with the correction. The fleet has no word list yet; a house gives its own corrections. |
| `.links` | `dead link` | A link whose target is in `Context.unanswered`, at the first place its text occurs. |

## Laws

- A rule is a pure function of the document and the context: the same input gives the same findings.
- A word is a run of letters, digits and hyphens: *U-bocht* is one word, not the pronoun *u*.
- Every finding carries its rule's id as its identifier and its rule's severity.
- A line and a column count from 1; a column counts characters, not bytes.
