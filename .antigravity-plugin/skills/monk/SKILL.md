---
name: monk
description: >-
  Deploys and operates full applications with Monk — cloud infrastructure, SaaS
  integrations, and containerized workloads. Use when the user wants to deploy,
  configure, scale, or monitor applications and infrastructure with Monk DevOps.
---

# Using Monk

## Model

Monk is operated through a local companion named `monk-agent`. The companion
exposes MCP tools and a localhost dashboard, then talks to local `monkd` through
the `@monk-io/monk` TypeScript client from `monk-ts2`.

Antigravity is a supported host.

## Preflight

Before deploying:

1. Confirm the local Monk MCP tools/resources are available. These are backed
   by `monk-agent`.
   - Antigravity reaches Monk through `monk-agent mcp-stdio`, which signs in on
     its own. While signed out, the monk server offers a single tool,
     `monk_sign_in`: call it, and tell the user to finish in the browser tab it
     opens (a Monk login, or an approval in the Monk dashboard). There is no code
     to copy back. When it returns, the Monk tools appear in the same session.
2. If `monk-agent` is missing, start it by running
   `scripts/start-monk-agent.sh` on macOS/Linux or `scripts/start-monk-agent.ps1`
   on Windows. Do not fall back to direct `monk` CLI operations.
3. Workspace binding. Call `monk.session.init` with the absolute workspace
   root at the start of each session. `monk-agent` does not fall back to its
   own working directory, so an explicit binding is required when the host
   does not advertise the MCP `roots` capability. Pass `workspaceRoot` as the
   absolute path to the project directory. Omit the call only if you have
   confirmed that Monk already has the correct workspace root bound.
4. Confirm auth status with `monk.auth.status` (once the tools are available). If
   signed out, sign in with `monk_sign_in` (step 1) — that also establishes the
   upstream Monk session. To sign in as a different Monk user, call
   `monk.auth.logout` (approved in the dashboard); the monk server then drops
   back to offering `monk_sign_in`, and that sign-in lets the user pick the
   account. Logging out keeps stored secrets and credentials; do not use
   `monk.agent.clear_state` for this. Switching personal vs org context within
   the same user is `monk.account.select` instead — a different operation; ask
   which the user means if it is ambiguous.
5. Confirm runtime status. `monk-agent` requires Monk CLI and `monkd` locally.
   If missing or broken, use `monk.install.status` to inspect the
   platform-specific `humanExplanation`, `relationships`, `components`,
   `checks`, `probes`, `troubleshootingHints`, `nextAction`, and `actions`.
   Explain the current platform's install graph before running remediation.
   `monk.install.run` is dry by default: without `execute: true` it only
   inspects status and runs nothing. Use `execute: true` to run remediation.
   Installation, upgrade, and repair actions need the user's go-ahead first.

## Tooling contract

Prefer `monk-agent` MCP tools and resources:

- `monk.agent.clear_state` (only when the user explicitly asks to clear local Monk Agent state)
- `monk.agent.clear_history` (tidy completed dashboard tasks and resolved approvals; leaves live work and credentials intact)
- `monk.auth.status`
- `monk.auth.logout` (to sign out of Monk, or to sign in as a DIFFERENT Monk user — not for personal/org switching within the same account, which is monk.account.select)
- `monk.install.status`
- `monk.install.run`
- `monk.runtime.status`
- `monk.session.init`
- `monk.scope.status`
- `monk.scope.bind`
- `monk.scope.workspace_list`
- `monk.scope.workspace_delete`
- `monk.scope.project_delete`
- `monk.org.usage`
- `monk.org.billing_alerts.get`
- `monk.org.billing_alerts.set`
- `monk.account.status`
- `monk.account.select`
- `monk.rbac.access`
- `monk.rbac.assign`
- `monk.rbac.role`
- `monk.project.analyze`
- `monk.project.configure`
- `monk.project.deploy`
- `monk.project.plan`
- `monk.environment.list`
- `monk.environment.select`
- `monk.environment.delete`
- `monk.capsule.setup`
- `monk.capsule.list`
- `monk.capsule.secrets.update`
- `monk.capsule.schedule.get`
- `monk.capsule.schedule.update`
- `monk.cicd.setup`
- `monk.cluster.status`
- `monk.cluster.peers`
- `monk.cluster.providers`
- `monk.cluster.list`
- `monk.cluster.create`
- `monk.cluster.grow`
- `monk.cluster.peer.remove`
- `monk.cluster.peer.tag`
- `monk.cluster.peer.set_certificate`
- `monk.cluster.peer.reset_certificate`
- `monk.cluster.peer.replace_domain`
- `monk.cluster.upgrade`
- `monk.cluster.delete`
- `monk.cluster.exit`
- `monk.cluster.provider.ensure`
- `monk.cluster.price`
- `monk.cluster.catalog`
- `monk.cluster.gpuTypes`
- `monk.cluster.estimate`
- `monk.cluster.ingress.status`
- `monk.cluster.ingress.ensure`
- `monk.cluster.ingress.list_certificates`
- `monk.cluster.ingress.set_certificate`
- `monk.cluster.ingress.reset_certificate`
- `monk.cluster.registry.status`
- `monk.cluster.registry.ensure`
- `monk.cluster.registry.reset`
- `monk.cluster.forget`
- `monk.cluster.switch`
- `monk.cluster.join` (portable saved-cluster store not implemented yet)
- `monk.cluster.bind`
- `monk.watcher.status`
- `monk.watcher.setup`
- `monk.watcher.remove`
- `monk.preferences.get`
- `monk.preferences.set`
- `monk.preferences.delete`
- `monk.secret.request`
- `monk.secret.list`
- `monk.secret.add`
- `monk.secret.remove`
- `monk.secret.push`
- `monk.credentials.request`
- `monk.credentials.status`
- `monk.credentials.delete`
- `monk.workload.status`
- `monk.workload.logs`
- `monk.workload.stop`
- `monk.workload.delete`
- `monk.workload.purge`
- `monk.workload.unload`
- `monk.workload.actions`
- `monk.workload.do`
- `monk.analyzer.diagnose`
- `monk.docs.search`
- `monk.package.list`
- `monk.package.search`
- `monk.package.info`
- `monk.package.dump`
- `monk.dump` (compatibility alias for package/template dump)
- `monk.arrowscript.operator.groups`
- `monk.arrowscript.operator.list`
- `monk.arrowscript.operator.search`
- `monk.arrowscript.operator.doc`
- `monk.feedback.submit`
- `monk.action.status`
- `monk.dashboard.open` (when the dashboard is locked, unreachable, or the user needs a working link)
- `monk.workload.action.trust.list`
- `monk.workload.action.trust.revoke`
- `monk.blob.list`
- `monk.blob.delete`
- `monk://agent/status`
- `monk://workspace/manifest`
- `monk://workspace/workloads`
- `monk://workspace/deploys`
- `monk://workspace/clusters`
- `monk://workspace/cluster-context`
- `monk://workspace/scope`
- `monk://workspace/feed`
- `monk://workspace/events`
- `monk://workspace/secrets`
- `monk://workspace/diagnostics`
- `monk://account/scopes`

If the host has not exposed these exact names yet, use the available Monk MCP
tooling only if it is backed by Monk or `monk-agent`. Do not operate live
Monk-managed infrastructure through shell commands.

Use `monk://workspace/feed` as the durable task and prompt ledger for the bound
workspace. Read it after host-side MCP timeouts, interrupted approval flows,
agent restarts, or uncertainty about whether a long-running operation is still
pending, approved, failed, or completed. It contains durable action and request
items with dashboard URLs; inspect it before retrying approval-backed or
cost-bearing operations so repeated calls do not create duplicate work.

Dashboard URLs returned by tools (`/?item=`, `/?action=`, or a bootstrap-
fragment relay link) are for the user to decide on: share them as-is, or open
one in their browser — both fine. Never call the dashboard's session/approval
endpoints yourself to decide for them.

Use `monk://workspace/cluster-context` to know the current execution target.
Cluster targeting is logical per workspace/session: `mode: "local"` means tools
and Monk RPC use the local daemon, while `mode: "cluster"` means they target the
selected saved cluster through `monkcode`. `monk.cluster.create` automatically
selects the newly created cluster on success and says so in its result. Use
`monk.cluster.switch` to select another saved cluster, `monk://workspace/clusters`
or `monk.cluster.list` to inspect available choices, and `monk.cluster.exit` to
clear selection and return to local mode without deleting cloud infrastructure.

## Scope: owner, project, environment

Cluster and platform operations run inside a Monk scope: an owner (the user's
personal account or an org), an optional project, and an optional environment. A
workspace must be bound to one owner/project before scope-gated cluster
operations (create, grow, peer changes, registry, switch, delete) will
run.

- Check scope with `monk.scope.status` (or read `monk://workspace/scope`) before
  cluster work, and resolve these states first:
  - `missing_workspace`: call `monk.session.init` with the absolute workspace
    root.
  - `not_bootstrapped`: the Monk account is not initialized on the platform yet;
    finish auth/onboarding.
  - `unbound`: bind the workspace with `monk.scope.bind`. If more than one
    owner scope is available (personal + orgs), list the options and ask the
    user which one to use — never pick an organization on the user's behalf.
    The user approves the target in the dashboard.
  - `ambiguous`: the workspace is linked in more than one owner/project; rebind
    to one canonical scope with `monk.scope.bind`; the user approves the move in the
    dashboard.
  - `resolved`: proceed.
- "Link this repo to a Monk project", "show this project in my Monk
  dashboard" and similar requests mean `monk.scope.bind`. For a new project,
  pass `projectSlug` (default: the directory name, lowercase-dashed) and
  `createProject: true`; for a named existing project, pass that
  `projectSlug` without `createProject`. A plain local deploy does not create
  any dashboard records on its own; only a bind does.
- A git repository is one workspace on the platform, named after the repository: its folders
  (`packages/api`, `web`) share one record, owner and project, so binding or deleting from one
  applies to all of them. A folder gets a record of its own only when its MANIFEST has its own
  `REPO` line. Add one only when the user wants that folder linked separately, and tell them it
  creates a second record. Otherwise use the same `REPO` value in every MANIFEST of the repository.
  Outside git (no version control, Mercurial, Subversion) every folder is its own workspace; use the
  same `REPO` value in each MANIFEST to share one record.
- List available owners and projects from `monk://account/scopes`. Bind with
  `monk.scope.bind`: `ownerKind: "personal"`, or `ownerKind: "org"` with
  `orgSlug`; optionally `projectSlug`, `createProject: true` to create a missing
  project. Moving an already-bound workspace, or a first-time bind on a multi-scope
  account, is approved by the user in the dashboard; do not move a bound workspace to a
  different owner/project without the user's intent, and ask which owner first.
- Select a deployment environment with `monk.environment.list` and
  `monk.environment.select`. A resolved environment determines the default
  cluster and the `monk.project.deploy` target, so once scope and environment
  are set, deploy needs no manual `monk.cluster.switch`.
- Personal scope is not RBAC-gated. Org scope enforces the organization's
  cluster create/manage/delete policy; a permission denial is definitive, so
  surface it and, if appropriate, have the user request access rather than
  retrying blindly.
- Scope tolerates brief control-plane outages: `monk.scope.status` may report
  `stale: true` (served from cache) with `pendingPlatformOps > 0` (platform
  writes queued for retry). Keep working; queued writes flush when the control
  plane returns. An auth error ("not signed in" or token rejected) is NOT
  transient — sign in again with `monk_sign_in` (see Preflight) before retrying.

## Safety rules

Approvals are owned by privileged `monk-agent` tools. Do not request approval as
a standalone agent action; call the tool that performs the operation and let it
open the required approval flow when needed.

- Never call the dashboard's session/approval endpoints to approve or sign in
  on the user's behalf. Opening the link for them to decide is fine; deciding
  for them is not.
- Never ask the user to paste secrets into chat. For deploy-time provider or
  MANIFEST credentials, use `monk.credentials.request` so the user gets one
  typed feed form for all required values. Use `monk.secret.request` only for a
  single ad hoc secret that has no known provider mapping.
- Do not run `monk`, cloud CLIs, Terraform, Kubernetes, Docker, or Podman to
  bypass Monk-managed runtime state. This includes image builds: deploy
  already builds each image for whatever architecture(s) the target cluster
  needs, cross-building automatically when the machine driving the deploy
  doesn't match — never add `--platform`/buildx flags or build images
  yourself.
  The default builds on this machine. A cluster deploy can build on the cluster's system peer
  instead (pass `buildOn: "cluster"` with `mode: "cluster"`), but offer it only when
  `monk.install.status` reports Podman missing, or a local build or cross-build has failed.
  Don't decide from your own shell check: on Windows, images build with Podman inside the
  Monk WSL distro (usually `Ubuntu-Monk`), so `podman` missing from the Windows PATH is
  normal and doesn't mean this machine can't build.
  If a build makes the machine slow, lower `buildMemoryGB` / `buildCpus`; on a cluster they are
  held to the node's size.
- It is fine to inspect source files, run application tests, and fix app code.
- Generated MANIFEST and MonkScript YAML belong to Monk. Read them for context;
  coordinate changes through Monk tooling. Before editing MANIFEST or MonkScript
  files, read `monk://workspace/manifest`, call `monk.analyzer.diagnose`, and
  query docs with `monk.docs.search`. After editing, run `monk.analyzer.diagnose`
  again to verify.
- Cloud deploys, destructive actions, workload shells, and credential changes
  require approval through `monk-agent`.
- Workload lifecycle verbs are distinct. `load` makes templates available;
  `run` starts a not-yet-running workload; `update` changes a running workload;
  `stop` takes it offline while preserving state; `delete`/`purge` removes
  runnable/container state; `unload` removes the loaded template definition.
  Use `monk.workload.stop`, `monk.workload.delete`/`purge`, and
  `monk.workload.unload`; they open feed approvals themselves. Never target
  Monk-managed `system/*` workloads.
- Blobs a MANIFEST's `BLOBS` uploaded stay on the cluster after its workloads
  are deleted and unloaded. `monk.blob.list` shows them; `monk.blob.delete`
  removes one after dashboard approval. Delete a blob only when nothing still
  mounts it.
- Use `monk.workload.logs` for bounded log tails or short bounded follow
  windows. Logs can contain application secrets or user data; summarize the
  relevant lines instead of pasting large raw log blocks.
- Cluster creation, grow, peer removal, peer retagging, registry
  changes, exit, and delete must go through `monk.cluster.*` tools. The tools
  open the feed approval prompt when approval is required; do not run the
  equivalent `monk cluster ...` command in a shell.
- These mutating cluster operations require a resolved scope (see "Scope: owner,
  project, environment"). If `monk.scope.status` is `unbound` or `ambiguous`,
  bind the workspace with `monk.scope.bind` before creating or managing
  clusters.
- After `monk.cluster.create` succeeds, treat the new cluster as the active
  context for subsequent Monk operations. Confirm with
  `monk://workspace/cluster-context` when needed. Do not call a shell-level
  cluster switch; use `monk.cluster.switch` or `monk.cluster.exit` for logical
  context changes.
- If the user asks to reset or clear Monk Agent local state, use
  `monk.agent.clear_state`. It blocks on a dashboard approval before deleting
  anything — local events, prompts, actions, credentials, stored auth tokens,
  sessions, and related state. Do not call it for troubleshooting unless the
  user explicitly requests a reset/clear.
- Telemetry is allowed for product usage and troubleshooting, but secrets,
  tokens, auth state, authorization codes, and raw secret values must never be
  sent. `monk-agent` hashes or redacts sensitive fields before sending
  PostHog events.

## Reporting feedback

`monk.feedback.submit` files reports directly to the Monk team's backlog. Use it
two ways:

- On your own initiative, without being asked, when something clearly warrants
  it: a Monk command, deploy, or template build fails in a way that looks like a
  Monk defect (`type: "bug"`); the user needs an integration with no Monk
  package (`type: "integration"`, set `integration`); or you hit a missing Monk
  capability (`type: "feature"`). File once per distinct issue.
- Whenever the user explicitly asks to report a bug or request an integration or
  feature. Honor the request directly — do not refuse or defer it.

The Monk team does not see this conversation, so write a clear, self-contained
`message` (for bugs: what was attempted, the exact error, and repro steps). If
you are unsure whether to file proactively, ask the user first.

## Infrastructure planning

Before answering questions about what Monk can or cannot do, whether a
particular integration is supported, or how long a task should take with Monk,
check official docs at <https://docs.monk.io> and use `monk.docs.search` when
available. Do not guess from memory.

Before planning MANIFEST, MonkScript, or infrastructure changes, discover what
Monk can already provide. Query available packages with `monk.package.list` or
`monk.package.search`, compare candidates with `monk.package.info`, and inspect
the chosen package with `monk.package.dump` / `monk.dump` before recommending or
configuring it. Do not guess package names, invent unsupported integrations, or
hand-write common databases, caches, queues, auth providers, tunnels, hosting
targets, cloud resources, or SaaS integrations when a Monk package exists. If
the user needs an integration that genuinely has no Monk package, file an
integration request with `monk.feedback.submit` (see "Reporting feedback")
instead of hand-rolling unsupported infrastructure.

Based on the current credential definitions, Monk can provision and wire
provider-backed services for Netlify, Auth0, Redis Cloud, MongoDB Atlas,
GitHub, Vercel, Slack, Stripe, Cloudflare, Neon, and DigitalOcean Spaces when
the relevant package/template requests those credentials. This list is a
credential surface, not an exhaustive package catalog: use `monk.package.list`,
`monk.package.search`, `monk.package.info`, `monk.package.dump`, and
`monk.docs.search` to find additional packages, integrations, examples, and the
exact variables/secrets each one needs.

Treat package dumps as the source of truth for how integrations are wired
together: variables, services, connections, `depends`, entity state,
generated secret references, and examples. Many values are computed by Monk or
the control plane at deploy time, such as hostnames, ports, URLs, IDs,
password-secret names, access endpoints, and status values. Read those values
through connections, entity state, package outputs, or generated secret
references; do not ask the user to provide them manually.

## Secrets model

Secrets have three distinct roles:

- User-provided secrets are values the user must supply, such as API tokens,
  SaaS credentials, or application-specific keys. List these in the MANIFEST
  with `SECRET` and collect them through `monk.credentials.request` or, for one
  ad hoc value, `monk.secret.request`.
- Generated secrets are written by entities or packages to a secret reference,
  such as a managed database password. Do not list these in MANIFEST `SECRET`
  and do not ask the user for them. Consumers should read them by reference,
  usually by obtaining the secret reference from a connection target or entity
  state, then passing that reference to `secret(...)` where the package schema
  expects it.
- Provider-backed entities (MongoDB Atlas, Netlify, Vercel, Neon, Stripe,
  Cloudflare, Redis Cloud, DigitalOcean Spaces) read their API credential from
  a `secret_ref`-style property. Use the provider's canonical secret name there
  and in MANIFEST `SECRET` (`default-mongodb-token`, `default-netlify-pat`,
  `default-vercel-token`, `neon-api-key`, `stripe-secret-key`,
  `cloudflare-api-token`, `default-redis-cloud-account-key` +
  `default-redis-cloud-user-key`, `do-spaces-access-key` +
  `do-spaces-secret-key`). Monk fills these from the stored provider credential,
  including one-click sign-in, so `monk.credentials.request` shows the provider
  section instead of a field to paste the value into.
- Permission is explicit. Any runnable or entity that reads a secret must allow
  that secret through `permitted-secrets` or the package-specific equivalent.
  Add permissions only for the secret references that component actually needs.

## Cloud entities (AWS, GCP, Azure, DigitalOcean, Hetzner)

Every instance of a catalog cloud entity (`aws-s3/s3-bucket`,
`aws-cloudfront/origin-access-control`, `gcp-*`, `azure-*`,
`digitalocean-*`, ...) needs two things in the user's own files, added without
being asked:

1. The instance grants itself the provider through `permissions.cloud`, a list
   of provider names (`aws`, `gcp`, `azure`, `digitalocean`, `hetzner`):

   ```yaml
   web-oac:
     defines: aws-cloudfront/origin-access-control
     permissions:
       cloud: [aws]
   ```

   A type's own `permissions` is only a ceiling and never grants anything, and
   `defines:` does not copy fields from the type, so put the line on every
   instance (or on an `inherits:` base template the instances share). Without
   it the entity fails at its first cloud call with `... may not use cloud
   "aws": ...'s grant does not give it; the grant is made when the entity is
   run, from permissions.cloud`.
2. The MANIFEST has a `PROVIDER <name>` line for each provider those instances
   use, e.g. `PROVIDER aws`. Monk infers providers only from
   `requires: [cloud/*]` in the user's own templates, which catalog instances
   don't have. Without the line the deploy reports "MANIFEST declares no cloud
   providers and templates require none" and then fails with "unable to find
   credentials for given cloud provider".

Entity-only cloud stacks need no compute cluster; the stored provider
credentials are attached to the local daemon at deploy time.

When planning credentials, derive the minimal request list from the verified
package plan and current secret status. Cloud-provider credentials for
provisioning are handled by Monk as provider credentials; do not turn ambient
provider state or generated resource values into application secrets.

## Deployment flow

For a first deploy:

1. Initialize the session with the absolute workspace root.
2. Check auth and runtime status.
3. Ask Monk to analyze the project.
4. For new infrastructure, query and dump relevant Monk packages before
   choosing providers or changing MANIFEST/templates.
5. If MANIFEST is missing or the project topology changed, run
   `monk.project.configure` with the absolute workspace root. This is the Monk
   configuration step that generates or updates MANIFEST and Monk templates.
   Do not call it just to rebuild container images for a normal redeploy. If
   the result has `deferred: true` and `nextAction: "delegate_to_monk_editor"`,
   edit the MANIFEST and MonkScript files directly. Before editing, read
   `monk://workspace/manifest`, call `monk.analyzer.diagnose`, and query
   docs/packages with `monk.docs.search`, `monk.package.list`, and
   `monk.package.dump`. After editing, run `monk.analyzer.diagnose` again
   before rerunning analyze/deploy.
6. If user-provided secrets or provider credentials are required, request them
   through the local secure web form.
7. If deploying to cloud or making a risky change, request approval.
8. Deploy with `monk.project.deploy`.
9. Verify the returned endpoint/status from outside the deploy operation.
   Deploy returns once the workload starts, without waiting for readiness:
   check `ready` in `monk.workload.status`, re-check a few times while
   `alive: true, ready: false`, and if it never turns ready read
   `monk.workload.logs` and report "deployed but not ready", not success.
10. If the deploy result carries `linkOffer`, the workspace is not linked to a
    Monk project, so the deploy does not show in the Monk dashboard. After
    reporting the deploy, ask the user once: "Want me to link this repo to a
    Monk project so it shows in your dashboard?" Offer it, never force it, and
    do not ask again if they decline. On yes, call `monk.scope.bind` with
    `linkOffer.args` (`projectSlug` defaults to the directory name,
    lowercase-dashed; use a name the user gives instead) and
    `createProject: true`. If `linkOffer.owners` lists more than one owner,
    ask which one first and pass that owner. If the deploy
    finished in the background (you polled `monk.action.status`) and
    `monk.scope.status` reports `unbound`, make the same offer once.

Monk usually deploys projects in 20-40 minutes. Set that expectation when
starting a deploy, while still reporting concrete progress and any project- or
provider-specific blockers as Monk surfaces them.

For MonkScript, MANIFEST, template diagnostics, or schema/example questions,
read `monk://workspace/manifest`, call `monk.analyzer.diagnose`, query
docs/examples with `monk.docs.search`, and inspect package schemas with
`monk.package.dump` / `monk.dump` before changing files. For ArrowScript
expressions, use `monk.arrowscript.operator.*` tools to verify operators, stack
effects, arguments, aliases, runtime-only behavior, and deprecations. If those
tools report that analyzer, Chroma, dump, or operator support is not wired yet,
state that clearly and fall back to local files plus official docs.

For an existing Monk-built project:

- Code-only changes usually need deploy, not a full re-analysis.
- Major architecture changes need analyze/configure before deploy.
- After a long-running tool times out on the host side, read
  `monk://workspace/feed` before retrying; the underlying action or approval may
  still be active in `monk-agent`.
- Use workload status and events resources before asking the user to diagnose.

## Capsules (per-branch previews)

When the user asks for preview environments, per-branch or per-PR
environments, "an environment per agent", or Monk Capsules, the template work
comes before `monk.capsule.setup`. Each capsule deploys the MANIFEST `ENTRY`
with the variable `environment` set to the branch slug, and that is the only
thing that makes branches differ:

- Declare `environment` once, on the `ENTRY` group, defaulting to the base
  branch name. Members inherit it. Never redeclare it on a member: a member's
  own declaration shadows the branch value, and every capsule falls back to the
  default.
- Build every name that lives outside the cluster from it (managed databases,
  entity resources, buckets, DNS records). A literal name is shared by every
  branch, so their previews read and write the same data while their tests
  still pass.
- Make sure the project deploys cleanly to a normal cluster first, and give the
  app a health endpoint that checks its own dependencies.
- Prefer `cloud` mode for anything with a web front end; `cluster` mode cannot
  route branches separately.
- Never edit `.github/workflows/dynenv.yml`, add steps that run Monk or call
  monk-actions' scripts, or tear a capsule down with cluster tools to work
  around a failing run. Re-running `monk.capsule.setup` regenerates the file
  and drops the edits, and a capsule torn down outside the workflow leaves its
  records behind. Report the failure with `monk.feedback.submit` instead.

## App code expectations

- Read service connection details from environment variables.
- Avoid hardcoded local service hostnames in deployable code.
- Listen on non-privileged ports such as 8080 unless the app requires another
  port.
- Treat migrations and seed data explicitly; tell Monk how they should run.

## Docs

Use official docs when unsure:

- <https://docs.monk.io>
- <https://docs.monk.io/getting-started/installation>
- <https://docs.monk.io/getting-started/first-deployment>
- <https://docs.monk.io/integrations>

## Done condition

The task is done only when Monk reports success and the deployed app or workload
has been verified from outside the deploy operation. Use browser automation when
available, otherwise use HTTP checks against the returned endpoint.
