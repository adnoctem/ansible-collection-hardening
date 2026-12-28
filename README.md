<p align="center">
    <!-- ansible-collection-hardening -->
    <img src="https://raw.githubusercontent.com/ansible/logos/eabcf6c60b7fac6d3fbe1b3db7307fbd39142e6b/community-marks/Ansible-Community-Mark-Pool.svg" alt="Ansible Community Mark" width="256">
    <h1 align="center">ansible-collection-hardening</h1>
</p>

[![License](https://img.shields.io/github/license/adnoctem/ansible-collection-hardening?label=License)][license]
[![Testing](https://github.com/adnoctem/ansible-collection-hardening/actions/workflows/testing.yaml/badge.svg)][ci_testing_workflow]
[![GitHub Release](https://img.shields.io/github/v/release/adnoctem/ansible-collection-hardening?label=Release)][github_releases]
[![GitHub Activity](https://img.shields.io/github/commit-activity/m/adnoctem/ansible-collection-hardening?label=Commits)][github_commits]
[![Renovate](https://img.shields.io/badge/Renovate-enabled-brightgreen?logo=renovate&logoColor=1A1F6C)][renovate]
[![PreCommit](https://img.shields.io/badge/PreCommit-enabled-brightgreen?logo=precommit&logoColor=FAB040)][precommit]

`ansible-collection-hardening` is an open-source [MIT][license]-licensed Ansible collection, `adnoctem.hardening`, with roles that harden Debian and Ubuntu servers: a ufw packet filter that keeps SSH open, and fail2ban.

## 📖 Overview

The collection hardens servers that face the internet. Its `ufw` role filters incoming traffic with ufw and never cuts off the SSH connection the
play runs through. Its `fail2ban` role bans addresses that keep failing to log in, to SSH and to whatever else you give it a filter for. The
roles run from an operator's workstation or from AWX, and stop with a message on a system they do not support, or on input that could lock out
the operator, before they change anything.

Every role is tested with [Molecule][molecule] in Docker containers that boot systemd, on Debian 13, Ubuntu 24.04 and Ubuntu 26.04, with
ansible-core 2.21 and 2.22. A test applies the role, applies it a second time and fails if anything changed, and then checks the result on the
system: services running, files as configured, the software working. The same tests run locally with `make test` and on every pull request.

## ✨ TL;DR

```shell
ansible-galaxy collection install git+ssh://git@github.com/adnoctem/ansible-collection-hardening.git,main
```

```yaml
- name: Filter incoming traffic
  hosts: servers
  become: true
  roles:
    - role: adnoctem.hardening.ufw
      vars:
        ufw_rules:
          - port: "443"
            proto: tcp
```

Read the [user guide][usage] for setup, configuration, everyday tasks and troubleshooting, and the [upgrade guide][upgrading] before moving to
a newer version.

## 🛠️ Roles

| Role                        | Does                                                                                                               | Tested on                             |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------ | ------------------------------------- |
| [`ufw`][ufw_role]           | Filters incoming traffic with ufw; allows the SSH port the play connects through before it enables the filter      | Debian 13, Ubuntu 24.04, Ubuntu 26.04 |
| [`fail2ban`][fail2ban_role] | Bans addresses that keep failing to log in, with nftables or ufw; checks each file with fail2ban before it is used | Debian 13, Ubuntu 24.04, Ubuntu 26.04 |

### 🔃 Contributing

Refer to the [Contributing Guidelines][contributing] and the [Code of Conduct][conduct]; report vulnerabilities privately as described in the
[Security Policy][security].

### 📥 Maintainers

This project is owned and maintained by [Ad Noctem Collective][org]; refer to the [`AUTHORS`][authors] or [`CODEOWNERS`][owners] for more information. You may
also use the linked contact details to reach out directly.

### ©️ Copyright

- _Sources provided by:_ **[Ad Noctem Collective][org]** under the **[MIT License][license]**

Ansible is a trademark of Red Hat, Inc. This project is not affiliated with or endorsed by Red Hat. The logo comes from
[ansible/logos][ansible_logos], licensed under CC BY-SA 4.0.

<!-- INTERNAL REFERENCES -->

<!-- File references -->

[license]: LICENSE
[usage]: docs/USAGE.md
[upgrading]: docs/UPGRADING.md
[contributing]: docs/CONTRIBUTING.md
[conduct]: docs/CODE_OF_CONDUCT.md
[security]: docs/SECURITY.md
[authors]: .github/AUTHORS
[owners]: .github/CODEOWNERS
[ufw_role]: roles/ufw/README.md
[fail2ban_role]: roles/fail2ban/README.md
[ci_testing_workflow]: https://github.com/adnoctem/ansible-collection-hardening/actions/workflows/testing.yaml

<!-- General links -->

[org]: https://github.com/adnoctem
[github_releases]: https://github.com/adnoctem/ansible-collection-hardening/releases
[github_commits]: https://github.com/adnoctem/ansible-collection-hardening/commits/main/

<!-- Third-party -->

[renovate]: https://renovatebot.com/
[precommit]: https://pre-commit.com/
[molecule]: https://docs.ansible.com/projects/molecule/
[ansible_logos]: https://github.com/ansible/logos
