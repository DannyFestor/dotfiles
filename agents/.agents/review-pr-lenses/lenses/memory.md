# Memory

Hunt for resources the diff acquires and never releases: unclosed files, connections and clients; goroutines, threads and timers with no stop; listeners and handlers never removed; caches and buffers with unbounded growth; missing close or dispose on every exit path, including errors and cancellation.
