# Feature toggles vs authorization

Mechanically similar (both allow/deny code paths). **Intent differs.**

| | Feature toggles | Authorization (Pundit, CanCanCan, …) |
|--|-----------------|--------------------------------------|
| Lifespan | Temporary; remove after release | Permanent product rules |
| Organization | Cross-cutting by feature name | Usually by resource/policy |
| Audience | Rollout, WIP, experiments | Who may access what |
| Cleanup | Regular pruning required | Evolves with the domain |

## Anti-pattern

New contributors sometimes encode “only admins can delete” as a feature toggle. That creates a permanent toggle inventory and blurs two systems.

**Rule:** if the restriction will still matter after the feature is fully launched, it is authorization — not a toggle.
