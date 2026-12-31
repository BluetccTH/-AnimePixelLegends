# Mystrix Hub integration review

Review date: 2026-12-31  
Target project: Aoi Hub for Anime Pixel Legends  
External repository: https://github.com/ummarxfarooq/mystrix-hub  
Provided loader: https://raw.githubusercontent.com/ummarxfarooq/mystrix-hub/refs/heads/main/loader

## Decision

**No third-party code was imported, copied into the running LocalScript, or executed.** The public repository files inspected are protected / obfuscated, so their actual feature behavior cannot be verified safely from the delivered source. Rebuilding a feature into Aoi Hub without knowing what it does would be guesswork, not a reliable port. The original loader remains available at the upstream URL above and was not modified.

This does not establish that the source is malicious. It means its behavior is not independently auditable from these files.

## What was inspected

| Repository item | Observed format | Review result |
|---|---|---|
| `loader` | About 50 KB, two physical lines; header identifies a WeAreDevs obfuscator | Not readable enough to enumerate or validate the loader's behavior; not copied into Aoi Hub |
| Repository license metadata | GitHub repository metadata returned `license: null` | No explicit repository license was identified; the loader was not redistributed |
| `key.lua` | About 96.7 KB, two physical lines; header identifies MoonSec V3 | Protected / obfuscated; not imported |
| `test` | About 90 KB, two physical lines; encoded / minified structure | No reliable feature-level review possible |
| Game-specific files | Most listed files are about 271 KB and four physical lines; sampled file headers identify Luraph Obfuscator v15.1 | Not readable enough to extract verified feature modules |

The repository tree contains game-specific entries (for example, `BeASoccerLegend`, `DrivingEmpire`, `TowerOfHell`, and others), but the presence of a filename alone does not prove what its code does. No loader, key script, or game script was run.

## Aoi Hub status

The Aoi Hub build now includes its own native appearance controls; the Mystrix source remains separate:

- Version: **2.4.0**
- Thai / English interface
- One-click light / dark theme switch
- Higher-contrast typography for both themes
- Story, Gear and Skill Tree local calculators
- Session-only planner input memory
- Running-script version label
- Draggable launcher and compact window controls

No Mystrix module, remote call, executor API, external code loader, or gameplay automation was added. The theme system is implemented locally in Aoi Hub and does not depend on the Mystrix loader.

## Rebuild & Integrate plan

To integrate any specific Mystrix feature, first obtain one of:

1. The original, readable, unobfuscated source for the specific module.
2. A feature specification that documents its UI, inputs, outputs, dependencies, and intended behavior.

Then each feature can be reviewed and reimplemented independently in Aoi Hub. Only behavior that is understandable, authorized for the target experience, and safe to run locally should be considered. UI appearance and ordinary local utilities can be recreated without copying protected implementation code.

## Review limitations

This was a static file and repository-tree inspection only. It was not a sandbox execution, malware verdict, or proof that the scripts are safe or unsafe. The exact behavior of protected code remains unknown until readable source or a trustworthy feature specification is provided.
