# Changelog

## 0.1.0 (2025-12-16)

- Initial release: `Kubik::Templatable`, `Kubik::ContentDuplicator`, ActiveAdmin DSL and duplicate action.
- Content templates cannot be published (`PublishableOverrides`, publish fields cleared).
- `content_template` flag set only on create (locked after save; admin update params stripped).
- Feature gated on `content_template` database column.
- Install generator for common Kubik content tables.
- Integrates with `Kubik::ContentResourceAdmin` when `kubik_metatagable` is present.