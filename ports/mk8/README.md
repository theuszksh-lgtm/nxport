# Mario Kart 8 Deluxe — A16 test target

Primary game target, replacing MW3 as priority (MW3 remains separate).
Reference implementation: https://github.com/c22dev/mush8
Title ID: 0100152000022000.
Mush8 documents update 4.0.1 or 3.0.5 and iOS 26+, 6 GB RAM minimum.
Use only authorized game data from the user's own Switch; no game data, keys, firmware or generated game binaries in Git.

## Bring-up
- Inspect Mush8 license and pinned source before incorporating code.
- Use its documented ASTC preparation path for pre-A17 Pro devices (BC1/BC3/BC7 conversion).
- Start with offline single-player, handheld graphics and one race.
- Measure frame time, memory warnings, thermals, audio and controller input on actual iPhone 15.
- Compare 540p and 720p only if supported by runtime; 30–60 fps is a goal, not a benchmark.
- Install separately via existing authorized signing flow until NXPort integrated installer is implemented.

## Status
Reference found; no game conversion, build or device test performed. Mush8's published minimum RAM is not proof of stable operation on A16. Its build instructions require an Apple Silicon Mac and local authorized game inputs. NXPort 0.1 CI is separate.
