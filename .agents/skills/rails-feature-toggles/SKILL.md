---
name: rails-feature-toggles
description: >
  Implement code-owned feature toggles in Ruby on Rails (views, routes,
  controllers, tests). Use when hiding unfinished features, gating routes,
  staging redesigns, or avoiding scattered Rails.env checks. Prefer this over
  Flipper/DB flag UIs when toggles should live in git, stay temporary, and stay
  separate from authorization (Pundit/CanCan). Not for permanent permissions.
---

# Rails feature toggles (code-owned)

Teach temporary, cross-cutting on/off switches defined in Ruby and checked via a central `FeatureToggle` class. No gem required — copy the reference implementation into the app.

## When to use

- Hide or gate a feature that is not ready for everyone (UI, route, or behavior).
- Keep all toggle definitions in one place in source control.
- Test both toggle-on and toggle-off paths.
- Stage a redesign (often with Rails variants) while production stays on the old UI.

## When not to use

- **Authorization** (who may permanently access a resource) → Pundit, CanCanCan, etc.
- **Realtime ops flips without deploy** → Flipper or similar DB/admin-backed flags.
- Long-lived “config” that will never be removed — prefer normal settings/ENV.

## Default workflow

1. Copy [`examples/feature_toggle.rb`](../../../examples/feature_toggle.rb) into the app (e.g. `app/models/feature_toggle.rb`).
2. Define named toggles on `FeatureToggle` (booleans, load-time expressions, or callables).
3. Gate at the right layer (see below).
4. Add tests that flip the toggle with the **block** form of `toggle`.
5. Plan cleanup: toggles are temporary; remove them after the feature ships.

## Decision tree — where to gate

| Need | Prefer |
|------|--------|
| Hide UI / partials | View / ERB — see `examples/snippets/erb.md` |
| Block URL entirely | `routes.rb` `constraints` + **lambda** — see `examples/snippets/routes.rb.md` |
| Need `current_user` or per-action control | Controller `before_action` — see `examples/snippets/controller.rb.md` |
| Large redesign / alternate templates | Toggle + Rails **variants** — see `references/patterns.md` |
| JS/CSS differences | Body class or conditional asset tags — see `references/patterns.md` |

## API cheatsheet

```ruby
FeatureToggle.toggle :search_feature, !Rails.env.production?
FeatureToggle.toggle :beta, ->(user: nil, **) { user&.beta? }

FeatureToggle.enabled?(:search_feature)
FeatureToggle.disabled?(:search_feature)

FeatureToggle.enabled?(:search_feature) { render "search" }
FeatureToggle.enabled?(:new_design, "text-red", "text-rose")

FeatureToggle.toggle :search_feature, false do
  # temporary value for tests; restored after block
end
```

Full pasteable class: [`examples/feature_toggle.rb`](../../../examples/feature_toggle.rb).  
Sample definitions: [`examples/feature_toggle_usage.rb`](../../../examples/feature_toggle_usage.rb).

## Hard rules for agents

- **One central class** — do not scatter `if Rails.env.production?` (or similar) across the app for the same feature.
- **Late-evaluate in routes** — wrap checks in `constraints ->(...) { ... }`; do not freeze toggle state at boot.
- **Toggles ≠ auth** — do not implement permanent permissions as feature toggles.
- **Prefer block overrides in tests** so state cannot leak between examples.
- **Do not add Flipper/Redis/DB** unless the user explicitly wants runtime admin flips.
- After shipping, **remove** the toggle and the dead branch.

## Deeper references

- [`references/patterns.md`](references/patterns.md) — Rails placement patterns
- [`references/testing.md`](references/testing.md) — test overrides
- [`references/vs-authorization.md`](references/vs-authorization.md) — toggles vs Pundit/CanCan
