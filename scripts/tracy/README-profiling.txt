VODKA profiling build
=====================

What this is
------------
The vodka.exe in this folder is a normal release build with one addition: it
can report, to a profiler, how long each part of a frame takes inside the
layer itself. A plain build cannot, because without the profiling feature
every measurement compiles to nothing.

It is for diagnosis, not for playing. Keep your usual vodka.exe.

What it is for
--------------
A frame has a CPU side and a GPU side. The runtime already reports the split
in launcher.log, for example:

  30.0 fps, 33.3 ms/frame (10.1 ms preparing: ...; 0.0 ms on the GPU; ...),
  4714 draws/frame

"preparing" is the layer turning the title's recorded console commands into
host Direct3D 12 calls, on the CPU. That figure is a total. This build breaks
it down, so the expensive part can be found instead of guessed at.

How to use it
-------------
1. Back up your current vodka.exe, then copy the one from this folder into
   your VODKA install, OR copy this whole folder's vodka.exe beside your
   install's runtimes. Everything else (settings, shaders, caches) is shared,
   so your usual options still apply.

2. Start the game as you normally do.

3. Get into the world and keep playing - not a menu, not a loading screen.
   Measure the case you care about: if frames suffer while driving through
   the city, drive through the city.

4. Run capture-profile.bat and follow it. It records, then writes zones.csv
   beside itself.

5. Send zones.csv.

Notes
-----
- Nothing is gathered until the capture tool connects, so this build idles at
  the same speed as a release build. While recording, expect it to be
  somewhat slower: that is the measurement itself, not a new problem.
- It listens on 127.0.0.1 only. Nothing leaves your machine, and no part of
  the program's code or of the game's data is sent.
- Call stacks are off (TRACY_CLIENT_SYS_CXXFLAGS=-DTRACY_NO_CALLSTACK), so
  the capture stays cheap and does not touch the debugger symbol path.
- Tracy's version is pinned: the capture tool must be 0.14.1, the protocol
  tracy-client 0.19 speaks. Another version will refuse to connect.
- Raise the frame-rate cap before measuring (F10 -> Picture -> Frame-rate
  cap). At a 30 FPS cap the layer finishes early and sleeps for the rest of
  the frame, so a profile mostly records waiting.
