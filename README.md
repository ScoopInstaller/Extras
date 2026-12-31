# Scoop Extras [![Tests](https://github.com/ScoopInstaller/Extras/actions/workflows/ci.yml/badge.svg)](https://github.com/ScoopInstaller/Extras/actions/workflows/ci.yml) [![Excavator](https://github.com/ScoopInstaller/Extras/actions/workflows/excavator.yml/badge.svg)](https://github.com/ScoopInstaller/Extras/actions/workflows/excavator.yml)

Extra manifests for [Scoop](https://scoop.sh), the Windows command-line installer. For manifests that don't fit the [Main criteria](https://github.com/ScoopInstaller/Scoop/wiki/Criteria-for-including-apps-in-the-main-bucket).

Extras criteria
---------------------------------

For a manifest to be included in the Extras bucket, the application must meet **all** of the following essential criteria:

- Reasonably well-known and widely used (e.g. if it's a GitHub project, it should have at least 100 stars or 50 forks)
- English interface (or at least English documentation)
- Latest stable version

If a manifest fits the criteria of another [known bucket](https://raw.githubusercontent.com/ScoopInstaller/Scoop/refs/heads/master/buckets.json), it should be submitted to that bucket instead of Extras.

How do I install these manifests?
---------------------------------

To add this bucket, run `scoop bucket add extras`. To install, do `scoop install <manifest>`.

How do I contribute new manifests?
----------------------------------

To make a new manifest contribution, please read the [Contributing Guide](https://github.com/ScoopInstaller/.github/blob/main/.github/CONTRIBUTING.md).
