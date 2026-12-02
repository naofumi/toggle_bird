# Rails placement patterns

## Conditionally hide content in ERB

Common for comments, search boxes, and CTAs that are not ready for production.

See [`examples/snippets/erb.md`](../../../../examples/snippets/erb.md).

Hiding the entry point is often enough early on; still gate the route/controller if the URL must stay secret.

## Block a route or action

Two options:

1. **`routes.rb`** — `constraints` + lambda (clean; no `current_user`).
2. **Controller** — `before_action`; better for user-scoped toggles and per-action control.

See [`examples/snippets/routes.rb.md`](../../../../examples/snippets/routes.rb.md) and [`examples/snippets/controller.rb.md`](../../../../examples/snippets/controller.rb.md).

## JavaScript and CSS

Ruby cannot run inside JS/CSS. Options:

- Conditionally include packs/tags in the layout from a toggle.
- Add a class on `<body>` (or a data attribute) from the toggle and branch in CSS/JS.

Prefer body classes for small differences; swap assets for large redesigns.

## Rails variants (redesigns)

For a full alternate template set (e.g. new design on staging, old on production):

1. Define a toggle such as `:new_design`.
2. Set `request.variant = :new_design` (or similar) when the toggle is on — typically in a `before_action`.
3. Provide templates like `show.html+new_design.erb` alongside `show.html.erb`.

Keep the toggle definition and variant mapping in one obvious place so cleanup is easy.

## Callables vs load-time values

| Definition | When it runs |
|------------|----------------|
| `toggle :x, false` | Constant |
| `toggle :x, Rails.env.development?` | Once when the class loads |
| `toggle :x, ->(user: nil, **) { ... }` | Every `enabled?` / `disabled?` call |

Use callables for request- or user-dependent behavior.
