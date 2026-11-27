# Performance

Hunt for work the diff makes slower than it needs to be: N+1 queries, work inside hot loops, the same data loaded or parsed twice, redundant allocations, blocking calls on request paths, and queries without a supporting index.

Weigh each finding by how often the path runs. A cost on a once-per-request path with small input is `minor`.
