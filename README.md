# Ansible collection: Hardening

Ansible collection for server hardening, published as `adnoctem.hardening`.

> [!WARNING]
> The roles date from 2023 and have not been tested since. Do not use them on a server yet.

## Roles

| Role  | What it does                                                      |
| ----- | ----------------------------------------------------------------- |
| `ufw` | Installs and configures the Uncomplicated Firewall with its rules |

The repository still contains older roles that will be removed: `clamav`, `firewall`, `maldet`.

It is not decided yet whether these stay: `fail2ban`.

## Installation

The collection is not on Ansible Galaxy yet. Install it from this repository:

```shell
ansible-galaxy collection install git+ssh://git@github.com/adnoctem/ansible-collection-hardening.git,main
```

## Usage

```yaml
- hosts: all
  become: true
  roles:
    - role: adnoctem.hardening.ufw
```

The variables of a role and their default values are in its `defaults/main.yml`.

## Contributing

See [CONTRIBUTING.md](docs/CONTRIBUTING.md) for the commit message format.

## License

[MIT](LICENSE)
