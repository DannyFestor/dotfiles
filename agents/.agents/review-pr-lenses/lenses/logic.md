# Logic

Hunt for code that does the wrong thing: wrong conditions, off-by-one errors, unhandled branches and error paths, race conditions, broken invariants, and behaviour the diff changes for existing callers.

Trace each changed function to its callers and to the data they pass. A behaviour change the PR intends is still a finding when a caller or a document still expects the old behaviour.
