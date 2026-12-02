# ERB / views

Hide unfinished UI behind a toggle. Often enough for early features (comments, search box, CTA).

```erb
<% FeatureToggle.enabled? :comment_feature do %>
  <h3>Comments</h3>
  <%= render @post.comments %>
<% end %>
```

```erb
<nav>
  <% FeatureToggle.enabled? :search_feature do %>
    <%= render "search_form" %>
  <% end %>
</nav>
```

Boolean form:

```erb
<% if FeatureToggle.enabled? :true_toggle %>
  <div>Shown when enabled</div>
<% end %>
```

Inline true/false values (handy for CSS classes):

```erb
<%= link_to "title", post_path, class: FeatureToggle.enabled?(:new_design, "text-red", "text-rose") %>
```
