# Domain

Shared domain models live in `models/`, including events and calendar commitments.

The team's architecture reserves this layer for complex reusable domain logic when needed. Add dedicated use cases when they clarify that logic; the current implementation has no separate use-case classes. Simple presentation logic remains in viewmodels and data access remains in repositories.

See [architecture](../../doc/DESIGN.md) for the current flow and its exceptions.
