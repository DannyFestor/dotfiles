# Security

Hunt for holes the diff opens:

- **Injection**: SQL, shell, template and header values built from input.
- **Authorization**: every new endpoint, use case and query scopes data to the caller's organization or ownership.
- **Untrusted paths and URLs**: user-supplied file paths, bucket URIs and URLs (path traversal, SSRF).
- **Secrets**: credentials in code, config or logs.
- **Output**: unescaped HTML, sensitive fields in responses and error messages.
- **Bounds**: unbounded input sizes, counts and recursion depth.
