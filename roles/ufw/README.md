# Ansible Role: `adnoctem.hardening.ufw`

Filters incoming traffic with ufw on Debian 13 and Ubuntu 24.04 and 26.04. Before it enables ufw or changes a policy, it allows the SSH port the
play is connected through, and it stops before its first change when it cannot tell that port or a rule would deny it.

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

The [usage guide][usage] describes opening and closing ports and the messages the role stops with. Every variable is described in the role's
argument specification, which `ansible-doc` prints:

```shell
ansible-doc --type role adnoctem.hardening.ufw
```

> [!WARNING]
> Ports that Docker publishes bypass ufw. Publish them on `127.0.0.1` when a service on the host forwards to them.

<!-- File references -->

[usage]: ../../docs/USAGE.md#open-a-port
