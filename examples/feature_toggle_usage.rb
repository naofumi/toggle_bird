# frozen_string_literal: true

# Example of how an application defines toggles after pasting feature_toggle.rb.
# This file is illustrative — adapt names and conditions to your app.

require_relative "feature_toggle"

class FeatureToggle
  # Always off — useful while a feature is unfinished.
  toggle :hidden_feature, false

  # Evaluated once at load time (expression, not a callable).
  # toggle :feature_only_shown_in_development, Rails.env.development?

  # Evaluated on every check — pass kwargs into enabled?/disabled?.
  toggle :feature_only_shown_to_admin, ->(user: nil, **) { user&.admin? }
end

# Usage:
#   FeatureToggle.enabled?(:hidden_feature)                         # => false
#   FeatureToggle.enabled?(:feature_only_shown_to_admin, user: current_user)
#   FeatureToggle.enabled?(:hidden_feature) { render partial: "…" }
#   link_to "…", path, class: FeatureToggle.enabled?(:new_design, "text-red", "text-rose")
