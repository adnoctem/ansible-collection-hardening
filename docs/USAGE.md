# `ansible-collection-hardening` Usage

The collection `adnoctem.hardening` hardens servers that face the internet. Its `ufw` role filters incoming traffic with ufw without cutting off
the SSH connection it runs through, and its `fail2ban` role bans addresses that keep failing to log in. This guide covers installing the
collection, applying the roles, opening and closing ports, banning, and what to do when a role stops.

See the [README][readme] for an overview. Review the [security policy][security] before sharing diagnostics.

- [Get started][get_started]
- [Configure the roles][configure_the_roles]
- [Common tasks][common_tasks]
- [Advanced use][advanced_use]
- [Troubleshooting and recovery][troubleshooting_and_recovery]

## Get started

**On the machine that runs Ansible** you need ansible-core 2.21 or 2.22, the releases the roles are tested on, and SSH access to the hosts.

**On each host** you need one of the supported systems with systemd, Python 3 and a user that may become root:

| System       | Codename   |
| ------------ | ---------- |
| Debian 13    | `trixie`   |
| Ubuntu 24.04 | `noble`    |
| Ubuntu 26.04 | `resolute` |

Install the collection from its repository. It is not published on Ansible Galaxy:

```shell
ansible-galaxy collection install git+ssh://git@github.com/adnoctem/ansible-collection-hardening.git,main
```

In a project, list it in `collections/requirements.yml` instead, pinned to a release tag once one exists:

```yaml
collections:
  - name: git@github.com:adnoctem/ansible-collection-hardening.git
    type: git
    version: main
```

> [!WARNING]
> Keep a second way into the host, such as the provider's console, the first time you enable a packet filter on it.

A playbook that enables ufw, denies incoming traffic except SSH, and allows HTTPS:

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
            comment: HTTPS
```

```shell
ansible-playbook --inventory inventory.yml ufw.yml
```

The run ends without failed tasks and the play stays connected. On the host:

```shell
sudo ufw status verbose
```

It prints `Status: active`, `Default: deny (incoming), allow (outgoing), deny (routed)`, the SSH port as the first rule and `443/tcp`. Running the
playbook a second time reports no changes.

## Configure the roles

Each role checks its variables against its argument specification before it changes anything, and stops with the name of a variable that has the
wrong type or value. The specification is the reference for every variable, its default and what it does:

```shell
ansible-doc --type role adnoctem.hardening.ufw
ansible-doc --type role adnoctem.hardening.fail2ban
```

Set the variables where Ansible's precedence puts them for your inventory, usually in `group_vars/` or in the play. The defaults are written in each
role's `defaults/main.yml`. The roles take no secrets.

## Common tasks

### Open a port

Add a rule. Give the port as a string and the protocol; a range or a list of ports needs `tcp` or `udp`:

```yaml
ufw_rules:
  - port: "443"
    proto: tcp
    comment: HTTPS
  - port: 60000:61000
    proto: udp
    comment: Mosh
```

Rules are added in the order of the list, after the SSH rule, and ufw applies the first rule that matches.

### Open a port to one network only

```yaml
ufw_rules:
  - from: 198.51.100.0/24
    port: "5432"
    proto: tcp
    comment: PostgreSQL from the office
```

### Close a port again

Mark the rule absent with the same specification it was added with:

```yaml
ufw_rules:
  - port: "5432"
    proto: tcp
    from: 198.51.100.0/24
    state: absent
```

Removing a rule from the list does not delete it from ufw. List the rules with their numbers with `sudo ufw status numbered`.

### Limit SSH connections

`ufw_ssh_rule: limit` refuses an address that opens six or more connections within 30 seconds. It slows down password guessing, and it can also
refuse an Ansible run that opens many connections at once; keep `allow` for hosts that AWX or a large inventory manages.

### Ban repeated failed logins with fail2ban

The `fail2ban` role watches the SSH server and bans an address for an hour after five failed logins within ten minutes, longer each time it comes
back, up to a week. List the networks you administer from in `fail2ban_ignoreip`, so that mistyped logins cannot lock you out:

```yaml
- name: Ban repeated failed logins
  hosts: servers
  become: true
  roles:
    - role: adnoctem.hardening.ufw
    - role: adnoctem.hardening.fail2ban
      vars:
        fail2ban_ignoreip:
          - 198.51.100.0/24
```

Check the jails and the banned addresses on the host:

```shell
sudo fail2ban-client status sshd
```

Lift a ban with `sudo fail2ban-client set sshd unbanip <address>`.

### Ban failed logins to an application

Give fail2ban a filter that recognizes a failed login in the application's log, and a jail that reads the log with it:

```yaml
fail2ban_filters:
  - name: myapp
    definition: |
      [Definition]
      failregex = ^.* Login failed for .* from <HOST>$
fail2ban_jails:
  - name: myapp
    settings:
      filter: myapp
      logpath: /var/log/myapp/access.log
      port: http,https
      maxretry: 3
```

Test a filter against a log before you add it with `fail2ban-regex /var/log/myapp/access.log /etc/fail2ban/filter.d/myapp.local`. A jail no
longer listed is removed; a filter is removed with `state: absent`.

## Advanced use

### Keep a container's port off the network

> [!WARNING]
> Docker writes its own packet filter rules. A port published with `--publish 8080:80` is reachable from the network even when ufw denies it,
> because the traffic is forwarded to the container before ufw's rules see it.

Publish a port only on the loopback address when a service on the host, such as Cloudflare Tunnel or a reverse proxy, forwards to it:

```shell
docker run --publish 127.0.0.1:8080:80 ...
```

In Compose, write the port as `"127.0.0.1:8080:80"`. To filter published ports themselves, add rules to Docker's `DOCKER-USER` chain; the role
does not manage it.

### Apply the role on the host itself

A play with `connection: local`, or any connection that does not use SSH, has no SSH port of its own to keep open. Set `ufw_ssh_port` to the port
sshd listens on, so that SSH stays reachable once ufw is enabled.

### Enforce bans with ufw

Bans are enforced with fail2ban's own nftables table by default, which works with or without ufw. `fail2ban_banaction: ufw` adds a ufw rule for
each ban instead, which `sudo ufw status` lists. ufw has to be installed and enabled, so apply the `ufw` role first. A change of the ban action
restarts fail2ban; the bans stay.

Bans cover the host itself. Ports Docker publishes are forwarded to the container before fail2ban's rules see the traffic, so they are not
protected.

### Disable the filter

`ufw_enabled: false` disables ufw and keeps its rules, so enabling it again restores them.

## Troubleshooting and recovery

### The role stops on the first task

`Stop unless the host runs a supported release with systemd` names the system it found. The roles support only the systems in
[Get started][get_started]; on any other they stop before changing anything.

### The role cannot tell the SSH port

`Stop if the SSH port the play is connected through is unknown` means the play connects over SSH, but the role could not read the port from
`SSH_CONNECTION`, or `ufw_ssh_port` names a different one. Check that the connecting user's environment has `SSH_CONNECTION`, or remove
`ufw_ssh_port`. Nothing was changed.

### A rule would deny SSH

The role refuses a rule that denies or rejects the SSH port, because ufw applies the first rule that matches. Remove the rule, or use
`ufw_ssh_rule: limit` to slow down connections instead.

### The host is unreachable after a change

Log in through the provider's console and run `sudo ufw disable`. The rules stay, so check them with `sudo ufw status numbered`, delete the one in
the way with `sudo ufw delete <number>` and enable ufw again with `sudo ufw enable`.

### fail2ban rejects a jail or filter

The role stops at "Write the filters" or "Write the jails" and shows fail2ban's message, such as `Unable to read the filter`. The file in use and
the running fail2ban stay as they were. Correct the setting fail2ban names and apply the role again.

### fail2ban banned an administrator

Log in from another address or through the provider's console and run `sudo fail2ban-client unban <address>`. Add the network to
`fail2ban_ignoreip` so that it does not happen again.

<!-- INTERNAL REFERENCES -->

<!-- File references -->

[get_started]: #get-started
[configure_the_roles]: #configure-the-roles
[common_tasks]: #common-tasks
[advanced_use]: #advanced-use
[troubleshooting_and_recovery]: #troubleshooting-and-recovery
[readme]: ../README.md
[security]: SECURITY.md
