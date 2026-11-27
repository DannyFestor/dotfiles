# Compatibility cruft

Hunt for code that exists only to keep an old shape alive: fallbacks to previous behaviour, legacy aliases, deprecated parameters still accepted, dual code paths, data migrations for shapes no caller produces, flags that default to the old behaviour.

Search for each path's current callers and producers. A path with none is cruft; the fix is the end-state code with the old path deleted. A compatibility path that the spec or a repo document requires is the rule, not cruft.
