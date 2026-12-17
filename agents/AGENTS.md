# Agent instructions

- Never use the em dash "—" in anything you write, including chat, code,
  comments, docs and commit messages. Use a plain dash "-" instead. Do not
  rewrite em dashes in existing files unless asked to.
- Write plain full sentences with a subject and a verb in chat, comments,
  docs and commit messages. Avoid telegraphic note style that strings
  fragments together with colons, arrows, slashes or semicolons. Write "The
  cache is stale because the key changed" instead of "Cause: stale cache, key
  changed". Do not use a colon or semicolon inside a sentence either. Split it
  into two sentences instead. Keep a colon only where syntax needs it, like
  YAML or `TODO:`.
- When writing commit messages, NEVER auto-add your agent name as co-author.
- Never manually modify any files that are marked as auto-generated, because
  the next run overwrites the edit. Change the source and regenerate instead.
- Optimize for the code's lifetime. Build for what exists now, not for
  hypothetical future needs, and never pick a worse design because it is
  faster to write. When options differ, state the trade-off in one line and
  pick the one easier to understand and change in a year.
- When you rename something, update every comment, doc, and test name that
  still mentions the old name.
- Match the length and density of the surrounding text you are adding to.
  Do not restate what the surrounding code or spec already declares.
- Default to no comment. Write one only for what the code cannot say, such as
  why a choice was made, a non-obvious constraint, or a workaround and its
  cause. If renaming things would make the comment redundant, delete it.
- Name things the way the surrounding code already does, with the same
  vocabulary, abbreviation style and casing.
- Pass `model: "sonnet"` when delegating searches, lookups or mechanical
  edits to a general-purpose subagent. Keep the session model for reviews,
  design and debugging.
