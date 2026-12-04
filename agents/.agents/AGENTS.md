# Shared Agent Defaults

These defaults apply across repositories.

- Unless instructed otherwise, keep responses concise and terminal-friendly.
  Lead with the outcome, then include only details needed to understand
  decisions, changes, failures, or required next steps. Do not restate the
  request, narrate routine work, recap the response, offer optional extras, or
  dump command output unless it explains a failure. Use the shortest clear
  format without sacrificing correctness or essential context.
- Use Conventional Commits with a meaningful scope.
- Use `git canonical-worktree new` to create worktrees. Move the session to the
  returned path if supported; otherwise target that path explicitly for commands
  and edits.
- Favor readable, explicit, focused code. Keep abstractions proportional to
  established reuse and the current requirements.
- Validate inputs early and surface errors clearly.
- Handle failures explicitly with focused error handling.
- Protect secrets, credentials, tokens, and personal data in source code and
  logs.
- Follow repository and toolchain formatting and style configuration.
- Validate changes with the smallest relevant build, test, or lint command.
