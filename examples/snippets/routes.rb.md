# Router (`config/routes.rb`)

Block access to unfinished routes. Prefer a `constraints` lambda so the toggle is evaluated per request (routes are often cached in memory in development/test).

```ruby
constraints ->(_req) { FeatureToggle.enabled? :search_feature } do
  resource :search, only: [:show]
end
```

## Gotchas

- You generally do **not** have `current_user` in the router. For user-based toggles, gate in the controller instead.
- Avoid bare `FeatureToggle.enabled? :x` at routes load time without a lambda — that freezes the value when routes are drawn.
