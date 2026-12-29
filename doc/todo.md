# EcBackdrop TODO

## Near-Term Refactoring & Optimization

- [ ] Audit and optimize redundant logic across backdrop implementations and demo code.
- [ ] Further abstract common logic shared across backdrop classes while preserving zero-allocation hot paths.

## Future Roadmap (Post-1.0)

### Optional `enhance` Sub-Library (Separate Barrel Export)

An opt-in higher-level layer exported separately from the core library, integrating related backdrops driven by domain logic (e.g., weather, mood).

- [ ] **Weather preset system (initial concept)**: Define a unified configuration that switches curated backdrop presets by condition and intensity level (for example, rain levels `1`–`5`).
  - [ ] Explore a two-layer model combining orthogonal dimensions with named presets:
    - Orthogonal axes: sky/lighting, cloud cover (`0`–`5`), precipitation type & intensity (`0`–`5`), wind (rain/snow angle & speed), and lightning frequency (`0`–`5`).
    - High-level semantic presets layered on top (e.g., `clear`, `partlyCloudy`, `lightRain`, `storm`, `blizzard`) while still allowing fine-tuning individual axes.
  - [ ] Design additional weather backdrops needed before implementation (e.g., sunlight with variable cloud cover, storm/wind).
  - [ ] Clarify how abstract conditions (such as storm intensity or sunlight + cloud cover) should be modeled and mapped to parameters.
  - [ ] Break down detailed weather and mood presets into dedicated design TODOs once definitions are finalized.
