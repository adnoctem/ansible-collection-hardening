# ✅ TODOs - `ansible-collection-hardening`

## ➕ Additions

## ✏️ Planned Changes

- [ ] Remove the Release workflow's `bootstrap` input once `v0.1.0` exists, and narrow the Checkov `CKV_GHA_7` suppression in `.github/linters/.checkov.yaml`
      to the remaining `sha` input.
- [ ] Confirm on the first GitHub Actions run that the test systems boot on GitHub's runners as they do on Docker Desktop with WSL 2, and record the
      duration of a Molecule job.
- [ ] Apply the collection from AWX once it runs, with the collection listed in the project's `collections/requirements.yml`.
- [ ] Remove the `meta-runtime[unsupported-version]` skip in `.github/linters/.ansible-lint.yml` once ansible-lint knows ansible-core 2.21.
- [ ] Support the Red Hat family once it is needed and tested: its codenames, a repository task file for dnf and a test system.
- [ ] Decide whether the `fail2ban` role stays. Its assert tasks and defaults match the Apache-2.0 role `robertdebock.fail2ban`, so it cannot
      stay in an MIT collection as it is: rewrite it as our own code or remove it. Until then it is excluded from the hooks, Super-Linter and the
      collection archive.
- [ ] Confirm on the first GitHub Actions run that the `runner` job applies `tests/runner/ufw.yml` over SSH, keeps the connection, filters the
      probe from the container and reports no change on its second run.
- [ ] Test on a virtual machine that ufw loads its rules after a reboot, which neither containers nor the runner job can do.
- [ ] Test on a virtual machine that a port Docker publishes is reachable from another machine although ufw denies it, so that the warning in the
      usage guide stays true.

## 💡 Ideas

- [ ] An option that removes ufw rules that are not listed, so that the role owns the whole rule set.
- [ ] Filtering of Docker's published ports through the `DOCKER-USER` chain, which ufw does not manage.

## 🔗 Links
