# Test gaps

For each behaviour the diff adds or changes, find the test that fails when the change is reverted. Report:

- Changed behaviour with no such test, including error paths and boundary values.
- Tests that assert implementation (call order, private state, mock interactions) where the behaviour is observable through the interface.
- Tests that pass regardless of the code under test.

The fix names the test to add or rewrite, the file it belongs in, and its assertion.
