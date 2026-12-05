# CAP kickoff patch status (Fedora build and test verification)

Implemented in this candidate:
- F-string literal-segment escape decoding for `\n`, `\t`, `\r`, `\\`, and `\"`; other escapes, including `\'`, are not decoded by this routine.
- Recursive collection formatting into the f-string buffer for x86-64 and ARM64: lists, dictionaries, nested collections, and quoted strings inside collections; top-level string interpolation remains unquoted.
- Increased f-string output buffer allocation from 256 to 4096 bytes.
- Added codegen regression source and expected-output goldens for both targets.

Verification on Fedora: `make clean && make` succeeded, and `bash tests/codegen/run_tests.sh` reported **172 passed, 0 failed, 0 skipped**, including the collection-formatting regression. Version remains 0.1.3.

## Display backend fixes (protocol fixes implemented; Weston/Xvfb verification not established by retained logs)
- Wayland: client object ids must be gap-free. ids 4.. were bound while 3 was unused, so libwayland killed the client ("not a valid new object id (4), message bind"). A wl_display.sync now allocates id 3 in both `window` and `bars` stubs.
- X11: SCREEN offset in the setup reply was 24, correct is 32 (root window/visual were read from garbage).
- X11: sends MIT-MAGIC-COOKIE-1 from $XAUTHORITY or $HOME/.Xauthority (read via /proc/self/environ), display :0, family Local/Wild.
- X11: full read/write loops, setup reply no longer overflows the old 4 KiB frame (frame is now 64 KiB), protocol-error check after 150 ms poll.
- Known gaps: X11 path still opens a blank window (bars are only drawn on Wayland); display :0 and /run/user/<uid>/wayland-0 are still hardcoded; Xauthority hostname is not compared.

## Dynamic bar-layout refinement (2026-12-05)
- Replaced the three hard-coded bar draw blocks with a data-driven loop over up to 32 values.
- Bars are distributed across a 360 px plotting width with 20 px side margins and 8 px gaps, so the final bar no longer runs off the 400 px framebuffer.
- Heights scale proportionally against the largest positive value (maximum 180 px); zero/negative values render as zero-height bars, and empty/all-nonpositive lists remain a blank plot.
- Framebuffer indexing remains bounded to the 400x200 buffer for the supported 32-bar limit.
- **Build verification:** the Fedora source build and full codegen suite passed as reported above.
