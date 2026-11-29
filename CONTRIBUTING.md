# Contributing to unvibe

Thanks for helping. There are two useful things you can do.

## 1. Tell us how `/kickstart` went

Ran it on your repo? [Open a run report](https://github.com/dentoverhoed/unvibe/issues/new?template=run-report.yml). It takes two minutes. The most useful reports include:
- the stack;
- the command you typed;
- what the agent did, and what you expected.

One concrete repro beats ten opinions.

Before you paste output, remove secrets, customer data and internal URLs. `/kickstart` never prints secret values, but your code might.

## 2. Improve the skill

The skill is three files: `skills/kickstart/SKILL.md` routes to sections of `skills/kickstart/runbook.md`, and `/kickstart workflow` to `skills/kickstart/workflow.md`. All three are prompts, so every line costs the agent context on every run.

### What makes a good change
- **It fixes something an agent actually got wrong.** Show the run where it went wrong. "This would be nicer" is not enough.
- **It's short.** Prefer one precise sentence over a paragraph. If a rule can be checked mechanically, add a check, not prose. `check_skill.py` holds a word budget for the skill; raising it needs a reason in your PR.
- **It's phrased positively.** Write "use X", not "NEVER do Y", and leave out CAPITALS and IMPORTANT.
- **It keeps routing intact.** SKILL.md points to runbook sections by heading name. If you rename a heading, update the route. `scripts/check_skill.py` catches mismatches.
- **It's credited.** A new practice names its source, which goes in the README credits.

### Before you open a PR
1. Run `python scripts/check_skill.py`. CI runs it too.
2. Build the demo shop: `python examples/make_demo_shop.py ../demo-shop`.
3. Run the [eval scenarios](evals/README.md) your change affects, at least scenario 1. Changed the security quick scan? Also run the security recall check on a private repo ([evals/README.md](evals/README.md#security-recall-at-scale-manual-on-a-private-repo)).
4. Using Claude Code? Ask the read-only `reviewer` agent in `.claude/agents/` to review your diff in a fresh context.
5. Fill in the PR template, including the evals table. You must have read and tested your own PR before asking anyone else to.

## Decisions we already made

Proposals that reopen these are welcome, but they need new evidence.

| Decision | Why | Rejected |
|---|---|---|
| Install by **copying** (`scripts/install.py`) | The installed skill changes only when you run the script, never because a branch with half-finished edits is checked out | A symlink or junction to the repo |
| **Also a plugin**, next to the copy install | The repo root is a plugin and its own marketplace (`.claude-plugin/`), so users can install without cloning. Plugin skills are namespaced (`/unvibe:kickstart`), so the copy install stays for anyone who wants plain `/kickstart`. Bump `version` in `plugin.json` with each release: users stay on their cached copy until it changes. | Plugin only, which would rename the command for everyone |
| **No markdownlint** | All 353 hits were style rules (line length, blank lines). Reformatting the runbook costs context and catches nothing that breaks. | Linting with most rules disabled. `check_skill.py` checks structure instead. |
| **Evals run by hand**, not in CI | Each run costs tokens, and a person has to judge behaviour. The results go into the PR. Scenario 1 is also a `claude plugin eval` suite with deterministic graders. It saves the manual steps, but you still start it yourself. | A `claude -p` runner, or the eval suite, on every push |
| A **word budget**, not a fixed cap | It sits just above today's size, so raising it is a visible, explained change in a PR | A hard cap with lots of slack, which never bites |
| The fixture is **generated**, not committed | A nested git repo with a committed `.env` can't live cleanly inside this repo. Fixed dates keep its hashes stable. | A git bundle or tarball, which is binary and unreviewable |
| External links are checked **weekly** | A flaky site should never block a contribution. Relative links are checked on every PR. | Lychee on every PR |
| **No auto-merge**, including Dependabot | Every change to the skill or CI gets a human decision | Auto-merging two-way doors |
| **No Supabase/Firebase rule** in the security scan | "Routes → guard" already covers apps whose browser talks to the database: both blind audits of a planted Supabase app listed every table and bucket with its real policy. They found 6/6 (no RLS, `using (true)` on personal data, a public bucket, the service-role key in a `VITE_` variable, CORS reflecting any origin), with no false alarm on 3 controls. | A dedicated RLS/Firebase-rules step |
| **No LLM-feature rule** in the security scan | Both blind audits of a planted support app put every LLM tool in "Routes → guard", traced ticket text through the prompt to the tools and to `innerHTML`, and found 6/6: the lethal trifecta, model output as HTML, a refund tool without approval, SSRF via `fetch_url`, limits only in the prompt, and client-set `max_tokens`. They raised no false alarm on 3 controls. | A dedicated prompt-injection / OWASP LLM step |
| **`again` is not grounded further** on the previous report | Four blind re-audits of the demo shop. On unchanged code, 0 of 27 criteria flipped and all 16 IDs kept their meaning. After three commits, both runs caught Tests −1 and Harness +1 although the total stayed 4. Both showed S2 as done and gave new items new IDs. Per-criterion evidence already does what grounding would add. | Factory's grounding on the previous report |

## License

By contributing you agree that your contribution is licensed under the [MIT License](LICENSE).
