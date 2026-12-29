# ADR-0001: Prefer conservative JavaScript minification to semantic guessing

- **Date:** 2026-12-30
- **Status:** accepted for the current lexical minifier; `BUILD-03` as a whole remains incomplete
- **Requirements:** `BUILD-03`, `VERIFY-03`, §2.4

## Context

A textual whitespace/comment minifier changed string, template, regexp and automatic-semicolon-insertion behavior. Independent review subsequently found nested-template, division/comment, Unicode line-terminator, division/regexp and classic HTML-comment cases. JavaScript's division-versus-regexp and template-expression grammar cannot be inferred safely from a single delimiter.

## Decision

The current Blood-owned minifier preserves quoted data and every JavaScript line terminator. Interpolated templates are preserved through the remainder of the input. After a non-comment slash or a legacy HTML comment marker, the rest of the physical line is preserved verbatim; an initial hashbang line is also preserved. Block comments are replaced with token-separating whitespace while retaining all line terminators.

These rules deliberately sacrifice compression on ambiguous input. They must not be represented as identifier/syntax/constant minification, complete JavaScript parsing, tree shaking, chunking or bundle source-map support.

## Verification

Focused Blood tests cover literals, templates, nested templates, regexp/division orderings, comments, all four line terminators, UTF-8 and classic HTML comments. An external Node classic-Script oracle independently parses and executes original and minified forms and compares their observable results. Independent read-only review challenged the scanner with counterexamples through the hashbang case and ultimately found no remaining concrete semantic corruption in the current conservative algorithm and examined valid-JavaScript cases.

## Consequences

Correctness takes precedence over byte reduction until the framework's typed JavaScript intermediate representation can drive minification. A later optimizer may minify ambiguous constructs only when it has enough grammar and semantic information, and must add differential and mutation evidence before replacing the conservative fallback.
