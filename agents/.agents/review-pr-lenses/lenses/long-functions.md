# Long functions

Each function carries one responsibility. An **orchestrator** is the one function that may run long: its body is a sequence of calls to other functions, plus only the control flow that wires them.

For each function the diff adds or changes:

1. List its responsibilities, each with its line range. Count responsibilities, not lines: a 15-line function that parses, validates and saves carries three.
2. With more than one responsibility in a function that is not an orchestrator, report it.

The fix names each function to extract with its signature, and shows the original as the orchestrator that calls them.
