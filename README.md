# Kaleidoscopic Illusions

A mobile app of moving optical illusions, built with Unity 6000.7.1f1.

- Open `Assets/Scenes/MainMenu.unity` and press Play. In the Editor, purchases and ads are simulated.
- Packs and illusions are listed in `Assets/Scripts/Core`: free packs in `CatalogData.cs`, paid ones by season in `Season1.cs`. Each illusion is a shader in `Assets/Resources/Illusions`.
- Store products, ad keys and release steps are in [Docs/STORE_SETUP.md](Docs/STORE_SETUP.md).
- Tests run from Window > General > Test Runner, and on every push to a `claude/` branch.
