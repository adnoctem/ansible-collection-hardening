# Ansible Role: `adnoctem.hardening.fail2ban`

Bans addresses that keep failing to log in. The role installs the distribution's fail2ban, watches the SSH server through the systemd journal, adds
the filters and jails you list, and checks every file with fail2ban before it replaces the one in use.

Bans are enforced with nftables by default, or with ufw. They protect the host itself; ports Docker publishes are not covered.

Supports Debian 13 and Ubuntu 24.04 and 26.04 with systemd.

```yaml
- name: Ban repeated failed logins
  hosts: servers
  become: true
  roles:
    - role: adnoctem.hardening.fail2ban
      vars:
        fail2ban_ignoreip:
          - 198.51.100.0/24
```

Every variable is described in [`meta/argument_specs.yml`](meta/argument_specs.yml) and by `ansible-doc --type role adnoctem.hardening.fail2ban`.
The [usage guide](../../docs/USAGE.md#ban-repeated-failed-logins-with-fail2ban) shows the common tasks.
