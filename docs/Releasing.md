# Releasing

Maintainers use GitHub Releases for downloadable archives and GitHub Container Registry for the matching versioned image. Use a release commit from `master` after the verification checks pass.

## Protected branch setup

In the ruleset for `master`, require the `Build and test` status check from GitHub Actions once its first pull request run has reported the check. Protect `release-*` tags so authorized maintainers control which commits can trigger publishing. See the [GitHub ruleset documentation](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets).

## Release a version

Review the dependency licenses and applicable notices for anything distributed in the archives or container. Keep SAP SQL Anywhere and Oracle ODBC drivers separate from the project artifacts. Prepare [the changelog](../CHANGELOG.md), then create and push a tag in the existing `release-YYYYMMDD.N` format.

The [release workflow](../.github/workflows/ci.yaml) verifies tag ancestry, builds self-contained archives for Linux x64, Windows x64, macOS arm64, and macOS x64, then launches each extracted archive and checks its API and dashboard. The [container workflow](../.github/workflows/docker-push.yaml) builds the Linux image and checks startup and known fixable high or critical dependency vulnerabilities before pushing. The GitHub Release contains the archive checksums and links the container digest.

The first GitHub Container Registry publish may create a private package. A package administrator can make it public and grant the repository's workflow access in [package settings](https://docs.github.com/en/packages/learn-github-packages/configuring-a-packages-access-control-and-visibility). Check that an anonymous client can download the archives and pull the advertised image before announcing a release.

## Verify a download

Use `SHA256SUMS` from the release to check the archives. To verify GitHub's build provenance for a supported release asset, use:

```sh
gh attestation verify ./simple-rdbms-rest-api-release-YYYYMMDD.N-linux-x64.tar.gz \
  --repo beehexacorp/simple-rdbms-rest-api
```

Follow the [deployment guidance](ServiceOperations.md#deployment-and-configuration) before starting the application outside the demo.
