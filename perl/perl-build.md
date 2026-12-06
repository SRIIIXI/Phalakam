# Perl from upstream - one CMakeLists.txt, FreeBSD make only

Status: DRAFT. Full cycle (build, install, uninstall, clean) tested on Linux with GNU make against perl 5.44.0.
UNVERIFIED on FreeBSD with FreeBSD make.

## What it is
`perl/CMakeLists.txt` goes in the ROOT of the upstream perl tree (it is the only file added to the tree).
Upstream's own `Configure` + `make` do the work, out of tree (`-Dmksymlinks`); CMake only drives them.

## Commands (from perl/build, which must be empty)
    cmake ..                                 # prefix defaults to /usr/local on FreeBSD
    cmake --build .                          # Configure + make + staged install (no root)
    cmake --build . --target perl-test       # optional, slow
    cmake --install .                        # as root: copies the stage into /usr/local
    cmake --build . --target uninstall       # as root: removes exactly what --install put there
    cmake --build . --target clean           # removes obj/ stage/ stamps/ (then rebuild starts at Configure)

Different prefix: `cmake -DCMAKE_INSTALL_PREFIX=/opt/perl ..` (it is baked into perl at Configure time;
`cmake --install . --prefix X` is refused for that reason).

## Options (-D on the cmake line)
| Option | Default | Meaning |
|---|---|---|
| CMAKE_INSTALL_PREFIX | /usr/local | Configure -Dprefix |
| PERL_THREADS | OFF | -Dusethreads |
| PERL_INSTALL_MAN | OFF | OFF = -Dman1dir=none -Dman3dir=none |
| PERL_NOEXTENSIONS | DB_File;GDBM_File;NDBM_File;ODBM_File | keeps ports DBM libs out |
| PERL_CONFIGURE_EXTRA | empty | extra Configure args |
| PERL_JOBS | cores | make -j N |
| PERL_RUN_TESTS | OFF | run `make test` before staging |

## Policy enforced at configure time
- generator other than "Unix Makefiles": fatal
- on FreeBSD, make other than /usr/bin/make: fatal (use -DCMAKE_MAKE_PROGRAM=/usr/bin/make)
- in-source build: fatal
- prefix inside the perl source tree: fatal

## Behaviour worth knowing
- `--install` warns if `<prefix>/bin/perl` already exists. A package-owned perl (git pulls one in) would be overwritten: check `pkg which /usr/local/bin/perl` first.
- Uninstall uses the file list recorded at install time (`install_files.txt`, `install_dirs.txt` in the build dir). Keep the build dir until you no longer need to uninstall; `clean` leaves those two files alone.
- With `DESTDIR` set, perl writes stray man files at the root of the stage even with man pages off. Only `<stage><prefix>` is installed, so they never reach the target.
- Hermeticity: perl's FreeBSD hints search /usr/local/lib. After the build: `perl -V:libs -V:extensions` and `ldd` on the installed perl.

## Inputs to record
- Upstream: perl 5.44.0 (stable, July 2026). Tarball URL pattern from cpan.org: https://www.cpan.org/src/5.0/perl-5.44.0.tar.gz
- SHA256: record from cpan.org's published checksum (not verified by me)
- Check CVE-2026-15534 (regex engine, "through 5.45.1") against the version you pin.

## Deviations
(fill in from your run)
