# ✅ TODOs - `ansible-collection-hardening`

## ➕ Additions

## ✏️ Planned Changes

- [ ] In a later update or review after first publication, retire the Release workflow's `bootstrap` input and narrow the Checkov `CKV_GHA_7`
      suppression in `.github/linters/.checkov.yaml` to the remaining `sha` input.
- [ ] Confirm on the first GitHub Actions run that the test systems boot on GitHub's runners as they do on Docker Desktop with WSL 2, and record the
      duration of a Molecule job.
- [ ] Apply the collection from AWX once it runs, with the collection listed in the project's `collections/requirements.yml`.
- [ ] Remove the `meta-runtime[unsupported-version]` skip in `.github/linters/.ansible-lint.yml` once ansible-lint knows ansible-core 2.21.
- [ ] Support the Red Hat family once it is needed and tested: its codenames, a repository task file for dnf and a test system.
- [ ] Confirm on the first GitHub Actions run that the `runner` job applies `tests/runner/ufw.yml` over SSH, keeps the connection, filters the
      probe from the container and reports no change on its second run.
- [ ] Test on a virtual machine that ufw loads its rules after a reboot, which neither containers nor the runner job can do.
- [ ] Test on a virtual machine that a port Docker publishes is reachable from another machine although ufw denies it, so that the warning in the
      usage guide stays true.

## 💡 Ideas

- [ ] An option that removes ufw rules that are not listed, so that the role owns the whole rule set.
- [ ] Filtering of Docker's published ports through the `DOCKER-USER` chain, which ufw does not manage.
- [ ] A fail2ban ban action for the `DOCKER-USER` chain, so that bans also cover ports Docker publishes.

## 🔗 Links
