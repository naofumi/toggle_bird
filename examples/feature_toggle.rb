# frozen_string_literal: true

# Paste this into your Rails app (e.g. app/models/feature_toggle.rb).
# No gem required — copy the file and define your toggles below the class,
# or reopen FeatureToggle elsewhere and call `toggle`.
#
# See examples/feature_toggle_usage.rb and examples/snippets/ for Rails wiring.

class FeatureToggle
  class Error < StandardError; end

  class << self
    def toggle(key, value)
      @toggles ||= {}

      # Change the value of the toggle inside the block and reset to the
      # original value after the block has finished executing.
      if block_given?
        previous_toggle = @toggles[key]
        @toggles[key] = value
        yield
        @toggles[key] = previous_toggle
      else
        @toggles[key] = value
      end
    end

    def enabled?(key, true_value = nil, false_value = nil, **toggle_options)
      value = evaluate_toggle(key, **toggle_options)
      if value
        yield if block_given?
        true_value || value
      else
        false_value || value
      end
    end

    def disabled?(key, true_value = nil, false_value = nil, **toggle_options)
      value = evaluate_toggle(key, **toggle_options)
      if value
        false_value || !value
      else
        yield if block_given?
        true_value || !value
      end
    end

    private

      def evaluate_toggle(key, **toggle_options) # rubocop:disable Naming/PredicateMethod
        raise Error, "toggle #{key} not set" if @toggles.nil? || !@toggles.key?(key)

        value = @toggles[key]
        !!(value.respond_to?(:call) ? value.call(**toggle_options) : value)
      end
  end
end
