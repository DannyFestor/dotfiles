# Voice

The reader is the engineer who implemented the branch and wants to regain control over the code, or a reviewer who did not write it. Every sentence on the page obeys ASD-STE100 Simplified Technical English. This covers headings, summaries, paragraphs, table cells, callouts and the digest.

- **One word, one meaning.** Choose the plainest word and keep it. The same word for the same thing on every mention.
- **One thing, one name.** A concept keeps the name the code gives it.
- **Active voice.** Name the actor: "the resolver reads the project by UUID", not "the project is read".
- **Length limits.** 20 words in an instruction sentence, 25 words in a descriptive sentence, 6 sentences in a paragraph.
- **Simple tenses.** Present, past or future. An `-ing` form is never the main verb.
- **Keep the small words.** "the job fails", not "job fails". Keep articles, and keep `that` before a clause.
- **One idea per sentence.** Split a sentence that carries two.
- **A vertical list** for a condition or a sequence with several parts.
- **No idiom, no metaphor, no humour.** No sentence that praises or evaluates the work ("elegant", "clean", "robust"); state what the code does.

Technical names stay exactly as the code writes them: routes, fields, enum values, function names, error strings, file paths. Quote them in `<code>`.

Sections read in narrative order: each section starts where the previous one ended, so the page reads from top to bottom without a jump. The order comes from the lens file.
