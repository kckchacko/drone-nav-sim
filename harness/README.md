# harness

Runs any stack from `configs/stacks/` on the fixed scenario set and writes one results row per configuration.

Metrics per run:

| Metric | Unit |
| --- | --- |
| Success | reached goal yes or no, within (TBR) m |
| Collisions and near misses | count; closest approach in m |
| Time to goal and path length | s, m |
| Smoothness | mean jerk, peak tilt |
| Localization drift | m per 100 m flown |
| Compute | ms per cycle, CPU and GPU load |
| Fallback events | count |

A run is valid only if it uses the agreed seeds.
