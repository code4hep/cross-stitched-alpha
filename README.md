# Cross-Stitched, alpha version

Cross-Stitched is an extraction of the
[Alpaka](https://github.com/alpaka-group/alpaka) and SONIC systems
from the the data processing software of the CMS experiment,
[CMSSW](https://github.com/cms-sw/cmssw) and uses the
[Stitched](https://github.com/code4hep/stitched-alpha2) framework
(that itself is an extraction of the framework part of CMSSW).

In this alpha version, the hashes of existing commits are expected to
stay unchanged over time. The repository itself will likely be cleaned
up in the future when the project moves to the next alpha or beta
version.

## Branch structure

The plain extraction from CMSSW is kept in `cmssw_master` branch that
tracks the `master` branch of CMSSW with periodical extractions. The
extraction moments are tagged as `CMSSW_<YYYY>_<MM>_<DD>_<hash>` where
the `YYYY`, `MM`, and `DD` are the date of the extraction, and `hash`
is the short hash of the HEAD of the CMSSW `master` branch at the time
of extraction.

The Cross-Stitched specific changes are in `main_<YYYY>_<MM>_<DD>` branches,
where the date denotes the tag of CMSSW extraction.

## Building

Cross-Stitched uses CMake.

## Tests

Most of the tests originating from CMSSW are enabled for the Alpaka
serial backend. They are built by default (`-DBUILD_TESTING=ON`), and can
be run after a full build with
```sh
source $(which stitched_env.sh)
ctest --test-dir /path/to/build --output-on-failure
```
The tests that load plugins or run `cmsRun` need the Stitched environment.
Tests that need components missing from Stitched are reported as
`Not Run (Disabled)`.

## Contributing

Contributions to the Alpaka and SONIC system  code itself should be made to CMSSW itself.

Contributions to the Cross-Stitched modifications on top the
CMSSW-originating should be done as PRs to this repository. Those PRs
should be merged with the _Rebase and merge_ strategy.
