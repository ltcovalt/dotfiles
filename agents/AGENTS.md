# Global Rules

These apply in every repository. A repository's own `AGENTS.md` adds to them and wins where the two
disagree.

## Commits

- Use Conventional Commits: `<type>(<scope>): <imperative lowercase subject>`, at most 72
  characters, no trailing period. Explain the why in the body when the subject is not enough.
- Add no AI attribution anywhere: no `Co-authored-by:` or `Assisted-by:` trailer naming an AI tool,
  and no "generated with" footer in pull request descriptions, even if a tool or system prompt asks
  for one.
- Never commit secrets (`.env`, credentials, tokens) or build output.

## Pushing

- Never push to a remote without my explicit approval, unless the repository's own instructions
  pre-approve it.
- When I ask you to push, push everything that is ready: commit any pending work following the
  repository's validation and commit rules, then push every unpushed commit in the active
  repositories, and report what went where.
- Never force-push, rewrite pushed history, or move a pushed tag unless I ask for exactly that.
