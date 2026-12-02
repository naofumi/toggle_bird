# Testing feature toggles

Always cover both enabled and disabled behavior for important paths.

## Temporary override (preferred)

```ruby
FeatureToggle.toggle :search_feature, false do
  get search_path
  assert_response :not_found
end
```

The previous value is restored when the block ends.

## Around hook

```ruby
around do |example|
  FeatureToggle.toggle :search_feature, false, &example
end
```

## Avoid

```ruby
FeatureToggle.toggle :search_feature, false
# ... test ...
# forgot to reset — leaks into later tests
```

See also [`examples/snippets/test.rb.md`](../../../../examples/snippets/test.rb.md).
