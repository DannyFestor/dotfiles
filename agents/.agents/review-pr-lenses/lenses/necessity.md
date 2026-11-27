# Necessity

Ask of every new package, type, helper and algorithm in the diff: should this code exist at all?

1. **Already solved.** Search, in order: this codebase, the language's standard library, the dependencies already in the manifest, a well-known library for the job. Hand-rolled parsers, lexers, predicate or query languages, number, date and URL parsing, retry and backoff, validation, encoding, crypto and CLI flag handling are the usual reinventions.
2. **Proportion.** Weigh the solution's size against its callers and the problem: a generic engine with one caller, a package nothing imports, configuration no caller sets.

The fix names the existing code, function or library to use and how to call it. When nothing existing fits, the fix describes the smallest version that serves the current callers.
