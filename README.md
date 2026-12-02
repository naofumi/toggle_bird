# ToggleBird

**Code-owned feature toggles for Rails** — a practice pack, not a Rubygems library.

[Feature toggles](https://www.martinfowler.com/articles/feature-toggles.html) turn parts of an application on or off. ToggleBird captures a simple approach: define toggles in Ruby, keep them in git, and gate views, routes, and controllers from one central class. The runtime is ~50 lines you copy into the app. The main product is the **playbook** (as an [Agent Skill](https://agentskills.io/)) for humans and coding agents.

This is **not** Flipper. Flipper (and similar tools) store flags in a database so you can flip them without redeploying. ToggleBird keeps every toggle in code: one file shows what exists and what is deployed. Prefer Flipper when you need realtime ops/admin control; prefer this when you want temporary, reviewable, deploy-scoped switches.

## What’s in this repo

| Path | Purpose |
|------|---------|
| [`.agents/skills/rails-feature-toggles/`](.agents/skills/rails-feature-toggles/) | Agent Skill — when/where/how to use toggles |
| [`examples/feature_toggle.rb`](examples/feature_toggle.rb) | Pasteable `FeatureToggle` class |
| [`examples/snippets/`](examples/snippets/) | ERB, routes, controller, and test snippets |
| [`test/`](test/) | Unit tests for the example class |
| [`test/skill_checklist.md`](test/skill_checklist.md) | Manual rubric to verify the skill steers agents |

## Quick start (app)

1. Copy [`examples/feature_toggle.rb`](examples/feature_toggle.rb) to `app/models/feature_toggle.rb`.
2. Define toggles (see [`examples/feature_toggle_usage.rb`](examples/feature_toggle_usage.rb)):

```ruby
class FeatureToggle
  toggle :search_feature, !Rails.env.production?
  toggle :beta_banner, ->(user: nil, **) { user&.beta? }
end
```

3. Gate UI, routes, or controllers — snippets under [`examples/snippets/`](examples/snippets/).

```erb
<% FeatureToggle.enabled? :search_feature do %>
  <%= render "search_form" %>
<% end %>
```

## Install the skill (agents)

**In a project that uses this repo** — agents that load `.agents/skills/` pick up the skill automatically.

**Copy into another app:**

```bash
mkdir -p your_app/.agents/skills
cp -R .agents/skills/rails-feature-toggles your_app/.agents/skills/
```

Then ask the agent to hide a feature behind a toggle, or attach `/rails-feature-toggles` / `@rails-feature-toggles` depending on your tool.

Compatible with the Agent Skills layout used by Cursor, Claude Code, Codex, and others that discover `.agents/skills/`.

## Core ideas

- **Central definitions** — avoid scattered `Rails.env` checks for the same feature.
- **Right layer** — ERB to hide UI; route `constraints` (lambda) to block URLs; controllers when you need `current_user`.
- **Toggles ≠ authorization** — permanent “who can do X” belongs in Pundit/CanCanCan, not toggles.
- **Temporary** — remove toggles after the feature ships.
- **Test both sides** — override with `FeatureToggle.toggle :name, false { ... }` so state resets.

## Verify

```bash
bundle install
bundle exec rake test
```

To check that the **skill** works (not only the Ruby class), follow [`test/skill_checklist.md`](test/skill_checklist.md): install the skill in a small Rails app, run the listed prompts, and score against the rubric.

## License

MIT — see [LICENSE.txt](LICENSE.txt).
