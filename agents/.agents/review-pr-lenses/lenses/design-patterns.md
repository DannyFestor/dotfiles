# Design patterns

A pattern earns its place only where its **force** is present in the code. Hunt for forces, then name the pattern that resolves each:

| Force in the diff | Pattern |
|---|---|
| A constructor with many optional or flag parameters, or one struct literal repeated with small variations | Builder; functional options in Go |
| The same switch on a type or kind decides *what to create*, at two or more sites | Factory |
| The same switch on a type or kind decides *how to behave*, at two or more sites | Strategy or polymorphism |
| A status field plus booleans, with transitions checked at many sites | State machine: a typed state and one transition table |
| The same before/after wrapping (logging, retry, auth, timing) around several calls | Decorator or middleware |
| An if/else chain dispatching on request type | Command, or chain of responsibility |
| One algorithm skeleton written twice with different steps | Template method, or strategy with step functions |

A force counts when it appears at least twice in the diff, or when the diff adds another instance of a force the codebase already has.

The fix uses the language's idiom (functional options in Go, composables in Vue, the service container or pipelines in Laravel) and the pattern the codebase already uses for the same force. Each finding names the force and every site that shows it.
