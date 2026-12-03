---
name: github-pr-resolve
description: Given a PR that has already been reviewed, work through every open review comment — make the code change or reply explaining why not — resolve each thread, push, and verify CI is green. Use when asked to address/resolve PR review comments, respond to a code review, or invoked as /github-pr-resolve <PR>.
---

# Purpose

Take a pull request that has received review feedback (inline review comments, a
review verdict, or general PR comments) and drive it to a clean, green, fully-resolved
state: every thread either fixed in code or answered with a reply, then resolved, with
CI passing on the final push.

This is the mirror image of the `github-pr` skill — that skill produces the review,
this one closes it out.

This skill takes full autonomy over committing, pushing, replying to comments, and
resolving threads — the same carve-out `senior-engineer` and `github-pr` already use.
Only take these actions on a repository the user owns. If the repo isn't owned by the
user, stop and hand back a plan instead of acting.

---

# Step 1 — Gather everything that needs a response

- `gh pr view <PR> --json title,body,baseRefName,headRefName,url,reviews,state`
- Inline review comments with file/line anchoring:
  `gh api repos/{owner}/{repo}/pulls/{pr}/comments`
- Resolution state per thread (REST doesn't expose this — use GraphQL):
  ```
  gh api graphql -f query='
    query($owner:String!,$repo:String!,$pr:Int!){
      repository(owner:$owner,name:$repo){
        pullRequest(number:$pr){
          reviewThreads(first:100){
            nodes{ id isResolved
              comments(first:50){ nodes{ id databaseId body path line author{login} } }
            }
          }
        }
      }
    }' -F owner=OWNER -F repo=REPO -F pr=PR_NUMBER
  ```
- Top-level review verdicts and bodies (APPROVED / CHANGES_REQUESTED / COMMENTED):
  `gh api repos/{owner}/{repo}/pulls/{pr}/reviews`
- General (non-review) PR conversation comments that also request changes:
  `gh pr view <PR> --json comments`

See the `github-cli` skill for `gh` invocation patterns (pagination, `--json`, GraphQL).

Build a list of every **unresolved** thread plus any general comment that reads as a
change request. Ignore threads already marked resolved.

---

# Step 2 — Triage each unresolved item

For every unresolved thread/comment, classify it as one of:

- **Actionable** — a real bug, a valid suggestion, a requested change. Needs a code fix.
- **Non-actionable** — already correct, out of scope, a matter of opinion you disagree
  with for a stated reason, already handled by another change, or a question that just
  needs an answer. Needs a reply, not a code change.
- **Needs human input** — a product/business decision, an ambiguous request, or
  something requiring credentials/access you don't have. Leave open, flag for the user.

Don't guess on the third category. Everything else, decide and move.

---

# Step 3 — Make the code changes

- Implement fixes for every actionable item. Batch fixes that touch the same code so
  you're not making the same edit twice.
- Keep each change scoped to what the comment actually asked for — don't use this pass
  to refactor unrelated code.
- Track which thread(s) each change addresses so Step 4 can reference them precisely.

---

# Step 4 — Reply and resolve

For every thread you're closing out:

- **Fixed in code** — reply briefly pointing at what changed (no need to repeat the
  whole diff), then resolve the thread.
- **Not changing code** — reply with the concrete reason (why it's already correct, out
  of scope, or a deliberate choice), then resolve the thread.
- **Needs human input** — reply if a clarifying question helps, but do **not** resolve
  it. Leave it open and call it out in the final summary.

Never resolve a thread you haven't replied to or fixed — a bare resolve with no
explanation is not acceptable, even under full autonomy.

Commands:

- Reply to an inline review comment: `gh api repos/{owner}/{repo}/pulls/{pr}/comments/{comment_id}/replies -f body="..."`
- Resolve a thread (needs the GraphQL thread `id` from Step 1, not the comment id):
  ```
  gh api graphql -f query='mutation($id:ID!){ resolveReviewThread(input:{threadId:$id}){ thread{ isResolved } } }' -F id=THREAD_ID
  ```
- Reply to a general PR comment: `gh pr comment <PR> --body "..."`

---

# Step 5 — Commit and push

- Group the fixes into one or more commits on the PR's existing branch — do not open a
  new branch or a new PR.
- Write commit messages around *why*, matching the repo's existing commit style
  (`git log` on the branch).
- Push to the same remote branch the PR already tracks. Never force-push unless the
  branch has diverged in a way that requires it — if it has, stop and ask first.

---

# Step 6 — Verify CI is green

- `gh pr checks <PR> --watch` (or poll `gh pr checks <PR> --json name,state,link` if
  `--watch` isn't available) after the push.
- On failure: pull the failing job's log (`gh run view <run-id> --log-failed`), diagnose,
  fix, commit, push, and re-watch.
- If a failure is clearly unrelated to this PR (flaky infra, a pre-existing failure on
  the base branch), don't chase it — report it instead of making unrelated changes to
  force green.
- Repeat until every required check passes or you hit a failure that needs human
  input; don't loop indefinitely on the same failure.

---

# Step 7 — Final summary

- Post one short top-level PR comment: what changed, and a pointer to any threads left
  open on purpose and why. Keep it brief — the inline replies already carry the detail.
- Report back to the user: threads resolved (fixed vs. replied-only), threads left open
  and why, and final CI status.

---

# Guardrails

- Every resolved thread must carry either a code diff or an explanatory reply — never
  resolve just to clear the list.
- Never guess on ambiguous or product-level requests — leave those threads open.
- Never force-push or rewrite PR history without asking first.
- Don't chase unrelated CI failures by changing code outside the PR's scope.
- Keep replies short — point at the diff or state the reason in one or two sentences,
  don't restate the whole review.
