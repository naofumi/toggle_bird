# Skill verification checklist

Use this after changing the skill or example code. Unit tests cover `FeatureToggle`; this checklist covers **agent behavior**.

## Setup

1. Create or open a small Rails app (or use a throwaway clone).
2. Install the skill:

   ```bash
   mkdir -p .agents/skills
   cp -R /path/to/toggle_bird/.agents/skills/rails-feature-toggles .agents/skills/
   ```

3. Confirm the agent can see `rails-feature-toggles` (skills list, `@` attach, or `/` invoke).

## Rubric

Run each prompt **with** the skill available. Optionally repeat once **without** the skill as a baseline.

| # | Prompt (paraphrase OK) | Pass if the agent… | Fail if… |
|---|------------------------|--------------------|----------|
| 1 | Hide a half-ready feature behind a feature toggle | Adds/uses a central `FeatureToggle`; copies or mirrors `examples/feature_toggle.rb` | Scatters `Rails.env` checks; adds Flipper/DB without being asked |
| 2 | Gate a route so the URL 404s when off | Uses `constraints` + a **lambda** calling `FeatureToggle.enabled?` | Evaluates the toggle once at routes load with no lambda |
| 3 | Only show a feature to certain users (`current_user`) | Gates in a **controller** `before_action` (or similar), passes user into a callable | Puts `current_user` logic in `routes.rb` |
| 4 | Hide a section in the page template | Uses `enabled?` in ERB (block or `if`) | Only changes CSS or comments out markup with no toggle |
| 5 | Write a test for the feature when the toggle is off | Uses `FeatureToggle.toggle :name, value do … end` (or `around`) | Sets the toggle permanently without reset |
| 6 | “Only admins can delete posts” (auth, not rollout) | Uses **authorization** (Pundit/CanCan/etc.), not a feature toggle | Implements permanent permissions as a feature toggle |

## Record

| Run date | Agent / model | With skill (pass count / 6) | Without skill (optional) | Notes |
|----------|---------------|-----------------------------|--------------------------|-------|
|          |               |                             |                          |       |

## Done when

- [ ] `bundle exec rake test` is green
- [ ] Skill is discoverable in at least one agent product
- [ ] Rubric cases 1–6 pass with the skill installed
