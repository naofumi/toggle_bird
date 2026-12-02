# Controllers

Use when you need finer control than routes, or access to `current_user` / controller helpers.

```ruby
class SearchesController < ApplicationController
  before_action only: [:show] do
    raise AbstractController::ActionNotFound unless FeatureToggle.enabled?(:search_feature)
  end

  def show
    @results = Search.results(params[:query])
  end
end
```

Raising `AbstractController::ActionNotFound` yields a 404 — good for features that should appear not to exist yet.

User-scoped example:

```ruby
before_action only: [:show] do
  unless FeatureToggle.enabled?(:beta_search, user: current_user)
    raise AbstractController::ActionNotFound
  end
end
```
