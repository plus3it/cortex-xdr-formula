# Agent Instructions

Before starting any task in this repository:

1. Run `make agents/sync`. It writes the shared Plus3 IT instructions for this repository's tardigrade-ci version to `.agents/plus3it/AGENTS.md`.
2. Read `.agents/plus3it/AGENTS.md` and follow it together with this file. If the sync fails, tell the user, and don't guess the conventions.

These rules always apply, even without the shared instructions:

- Don't push, open pull requests, publish releases, or apply infrastructure changes unless the user asks. List those steps for a person in your final report.
- Don't edit files under `.agents/plus3it/`; they are generated and overwritten by the sync.

@.agents/plus3it/AGENTS.md



## Repository-specific

### Purpose

This formula installs the Cortex XDR agent on RedHat-family Linux and on Windows. The `cortex-xdr` state includes `cortex-xdr.package` and `cortex-xdr.service`. On Linux, `package` imports the RPM signing key (`package/rpm_validator_key.sls`), extracts the archive from `pkg:source` (checked with `pkg:source_hash`), copies `cortex.conf` from it into `config:dir` (default `/etc/panw`), and installs `cortex.rpm`. On Windows, `package` installs `pkg:name` (default `cortex-agent`) at `pkg:version` with `pkg.installed`. The `service` state runs and enables `service:name` (`traps_pmd.service` on Linux, `cyserver` on Windows). `cortex-xdr.clean` includes `service.clean`, `config.clean` (removes `config:dir`), and `package.clean` (removes the RPM and signing key on Linux). Pillar keys go under `cortex-xdr:lookup`. CI tests the `cortex-xdr` state on AlmaLinux 8 and 9, and on `windows-2019`, `windows-2022`, and `windows-2025`.

### Formula-specific files

- `cortex-xdr/package/lin_install.sls`, `lin_clean.sls`, `win_install.sls`, `win_clean.sls`: `package/install.sls` and `package/clean.sls` include the Linux or Windows file by `grains.kernel`.
- `cortex-xdr/files/helper_scripts/gpgkey_remove.sh`: `package/lin_clean.sls` runs it to remove the Cortex XDR RPM signing key.
- `cortex-xdr/parameters/`: besides `defaults.yaml`, it has only `os_family/RedHat.yaml` and `os_family/Windows.yaml`.
- `supporting-setup.md`: how to add the formula to watchmaker's `top.sls` files and the Windows `cortex-agent` winrepo pillar.
- `Contributing/`: contributor guides (`General.md`, `Development.md`, `TestSetup.md`).
- `tests/pillar/test-cortex-xdr/`: `top.sls` selects `linux.sls` for RedHat and `windows.sls` for Windows.

### Deviations from the salt-formula profile

- `cortex-xdr/config/` holds only `clean.sls`. There is no `cortex-xdr.config` state, and `cortex-xdr/init.sls` does not include one.
- `package/rpm_validator_key.sls` runs `curl` at render time to resolve redirects of an http(s) `pkg:signing_key` URL, so the Linux test job needs network access.
