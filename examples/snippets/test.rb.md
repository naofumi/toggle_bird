# Tests

Exercise both toggle on and off. Prefer the block form of `toggle` so the previous value is restored.

```ruby
it "hides search when disabled" do
  FeatureToggle.toggle :search_feature, false do
    get search_path
    assert_response :not_found
  end
end
```

Around filter for many examples:

```ruby
around do |example|
  FeatureToggle.toggle :search_feature, false, &example
end
```

Avoid leaving a permanent `FeatureToggle.toggle :x, false` without resetting — it can leak into later tests.