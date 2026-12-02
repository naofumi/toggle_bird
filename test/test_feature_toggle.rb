# frozen_string_literal: true

require "test_helper"

class FeatureToggleHarness < FeatureToggle
  toggle :enabled_toggle, true
  toggle :disabled_toggle, false
  toggle :is_foo_user, ->(user_email: nil, **) { user_email == "foo@example.com" }
end

class TestFeatureToggle < Minitest::Test
  class TestEnabledAndDisabled < Minitest::Test
    def test_enabled_and_disabled_return_correctly
      assert FeatureToggleHarness.enabled?(:enabled_toggle)
      refute FeatureToggleHarness.enabled?(:disabled_toggle)
      refute FeatureToggleHarness.disabled?(:enabled_toggle)
      assert FeatureToggleHarness.disabled?(:disabled_toggle)
    end

    def test_options_are_evaluated
      assert FeatureToggleHarness.enabled?(:is_foo_user, user_email: "foo@example.com")
      refute FeatureToggleHarness.enabled?(:is_foo_user, user_email: "bar@example.com")
      refute FeatureToggleHarness.disabled?(:is_foo_user, user_email: "foo@example.com")
      assert FeatureToggleHarness.disabled?(:is_foo_user, user_email: "bar@example.com")
    end

    def test_block_is_called_when_true
      enabled_true_probe = false
      FeatureToggleHarness.enabled?(:enabled_toggle) { enabled_true_probe = true }
      assert enabled_true_probe

      enabled_false_probe = false
      FeatureToggleHarness.enabled?(:disabled_toggle) { enabled_false_probe = true }
      refute enabled_false_probe

      disabled_true_probe = false
      FeatureToggleHarness.disabled?(:enabled_toggle) { disabled_true_probe = true }
      refute disabled_true_probe

      disabled_false_probe = false
      FeatureToggleHarness.disabled?(:disabled_toggle) { disabled_false_probe = true }
      assert disabled_false_probe
    end

    def test_returns_true_or_false_values_when_provided_as_arguments
      assert_equal "true string",
                   FeatureToggleHarness.enabled?(:enabled_toggle, "true string", "false string")
      assert_equal "false string",
                   FeatureToggleHarness.enabled?(:disabled_toggle, "true string", "false string")
      assert_equal "false string",
                   FeatureToggleHarness.disabled?(:enabled_toggle, "true string", "false string")
      assert_equal "true string",
                   FeatureToggleHarness.disabled?(:disabled_toggle, "true string", "false string")
    end

    def test_raises_error_if_toggle_is_not_defined
      assert_raises(FeatureToggle::Error) { FeatureToggleHarness.enabled? :undefined_toggle }
      assert_raises(FeatureToggle::Error) { FeatureToggleHarness.disabled? :undefined_toggle }
    end
  end

  class TestToggle < Minitest::Test
    def test_toggles_can_be_set_using_values
      FeatureToggleHarness.toggle :new_true_toggle, true

      assert FeatureToggleHarness.enabled?(:new_true_toggle)
    end

    def test_toggles_can_be_set_using_expressions
      FeatureToggleHarness.toggle :new_expression_toggle, 1 > 0

      assert FeatureToggleHarness.enabled?(:new_expression_toggle)
    end

    def test_toggles_can_be_set_using_a_callable
      FeatureToggleHarness.toggle :callable_toggle, -> { 1 < 0 }

      refute FeatureToggleHarness.enabled?(:callable_toggle)
    end

    def test_toggles_can_be_set_using_a_callable_with_arguments
      FeatureToggleHarness.toggle :callable_with_options_toggle,
                                  ->(name: nil, **) { name == "Foo Bar" }

      assert FeatureToggleHarness.enabled?(:callable_with_options_toggle, name: "Foo Bar")
      refute FeatureToggleHarness.enabled?(:callable_with_options_toggle, name: "Fizz Buzz")
      refute FeatureToggleHarness.disabled?(:callable_with_options_toggle, name: "Foo Bar")
      assert FeatureToggleHarness.disabled?(:callable_with_options_toggle, name: "Fizz Buzz")
    end

    def test_block_form_restores_previous_value
      FeatureToggleHarness.toggle :restore_me, true
      FeatureToggleHarness.toggle :restore_me, false do
        refute FeatureToggleHarness.enabled?(:restore_me)
      end
      assert FeatureToggleHarness.enabled?(:restore_me)
    end
  end
end
