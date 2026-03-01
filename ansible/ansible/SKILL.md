---
name: ansible
description: Infrastructure automation with Ansible. Use for server provisioning, configuration management, application deployment, and multi-host orchestration.
---

# Ansible

Infrastructure as Code automation for server provisioning, configuration management, and orchestration.

## Escalation Rules

Route to specialized skill when the issue is specific to:

- Role design, directory structure, defaults vs vars → `ansible-role-design`
- Playbook structure, state-based patterns → `ansible-playbook-design`
- block/rescue/always, retry logic → `ansible-error-handling`
- `changed_when`/`failed_when`, idempotency → `ansible-idempotency`

Continue here for: general usage, inventory, modules, vault, ad-hoc commands, troubleshooting.

## Core Commands

```bash
# Test connection
ansible all -i inventory/hosts.yml -m ping

# Run playbook
ansible-playbook -i inventory/hosts.yml playbooks/site.yml

# Dry run
ansible-playbook -i inventory/hosts.yml playbooks/site.yml --check --diff

# Limit to specific hosts
ansible-playbook -i inventory/hosts.yml playbooks/site.yml --limit webservers

# Run specific tags
ansible-playbook -i inventory/hosts.yml playbooks/site.yml --tags "security,nginx"

# Ad-hoc commands
ansible all -i inventory/hosts.yml -m shell -a "df -h"
ansible all -i inventory/hosts.yml -m systemd -a "name=nginx state=restarted"

# Verbose output
ansible-playbook site.yml -v    # Basic
ansible-playbook site.yml -vvv  # Maximum
```

## Inventory

```yaml
# inventory/hosts.yml
all:
  children:
    webservers:
      hosts:
        web01:
          ansible_host: 10.0.0.1
          ansible_user: deploy
          ansible_ssh_private_key_file: ~/.ssh/id_ed25519
    databases:
      hosts:
        db01:
          ansible_host: 10.0.0.2
          ansible_user: deploy
```

## Variables and Vault

```yaml
# inventory/group_vars/all.yml
timezone: America/New_York
deploy_user: deploy
ssh_port: 22

security_ssh_password_auth: false
security_ssh_permit_root: false
```

```bash
# Create encrypted vault file
ansible-vault create inventory/group_vars/all/vault.yml

# Edit vault file
ansible-vault edit inventory/group_vars/all/vault.yml

# Run with vault
ansible-playbook site.yml --ask-vault-pass

# Use vault password file
ansible-playbook site.yml --vault-password-file ~/.vault_pass
```

```yaml
# inventory/group_vars/all/vault.yml
vault_db_password: "supersecret"
vault_api_key: "abc123"
```

## Essential Modules

| Module                           | Purpose                     | Example                                                                                     |
| -------------------------------- | --------------------------- | ------------------------------------------------------------------------------------------- |
| `ansible.builtin.apt`            | Package management (Debian) | `apt: name=nginx state=present`                                                             |
| `ansible.builtin.copy`           | Copy files                  | `copy: src=file dest=/path/`                                                                |
| `ansible.builtin.template`       | Jinja2 templates            | `template: src=nginx.conf.j2 dest=/etc/nginx/nginx.conf`                                    |
| `ansible.builtin.file`           | File/directory management   | `file: path=/dir state=directory mode=0755`                                                 |
| `ansible.builtin.user`           | User management             | `user: name=deploy groups=sudo shell=/bin/bash`                                             |
| `ansible.builtin.authorized_key` | SSH keys                    | `authorized_key: user=deploy key="{{ ssh_key }}"`                                           |
| `ansible.builtin.systemd`        | Service management          | `systemd: name=nginx state=started enabled=yes`                                             |
| `ansible.builtin.lineinfile`     | Edit single line            | `lineinfile: path=/etc/ssh/sshd_config regexp='^PermitRootLogin' line='PermitRootLogin no'` |
| `ansible.builtin.git`            | Clone repos                 | `git: repo=https://github.com/x/y.git dest=/opt/y`                                          |
| `ansible.builtin.command`        | Run command (no shell)      | `command: /opt/script.sh`                                                                   |
| `ansible.builtin.shell`          | Run shell command           | `shell: cat /etc/passwd \| grep deploy`                                                     |
| `community.general.ufw`          | Firewall (Ubuntu)           | `ufw: rule=allow port=22 proto=tcp`                                                         |

## Best Practices

- Always use FQCN: `ansible.builtin.apt` not `apt`
- Always name every task
- Always specify `state` explicitly
- Use `become: yes` at play level, not task level
- Use handlers for service restarts — never restart directly in tasks
- Use `no_log: true` on tasks with sensitive data
- Tag tasks for selective runs
- Use `--check --diff` before running in production

## Handlers

```yaml
# tasks/main.yml
- name: Update SSH config
  ansible.builtin.template:
    src: sshd_config.j2
    dest: /etc/ssh/sshd_config
  notify: Restart SSH

# handlers/main.yml
- name: Restart SSH
  ansible.builtin.systemd:
    name: sshd
    state: restarted
```

## Troubleshooting

```bash
# Debug connection
ansible host -i inventory -m ping -vvv

# Check inventory parsing
ansible-inventory -i inventory --list

# Step through tasks interactively
ansible-playbook site.yml --step

# Start at specific task
ansible-playbook site.yml --start-at-task="Install nginx"

# Common fixes
chmod 600 ~/.ssh/id_*                                        # Permission denied
ssh-keyscan -H host >> ~/.ssh/known_hosts                    # Host key verification failed
ansible-galaxy collection install community.general          # Module not found
```

## Common Errors

| Error                        | Fix                                                                  |
| ---------------------------- | -------------------------------------------------------------------- |
| Permission denied            | Check SSH key permissions, add `become: yes`                         |
| Host key verification failed | Add to known_hosts or set `host_key_checking = False` in ansible.cfg |
| Module not found             | Use FQCN, install required collection                                |
| Unreachable                  | Check SSH connection manually with `ssh -v user@host`                |

## Directory Structure

```
ansible/
├── inventory/
│   ├── hosts.yml
│   └── group_vars/
│       ├── all.yml
│       └── all/
│           └── vault.yml
├── playbooks/
│   └── site.yml
├── roles/
│   ├── common/
│   ├── security/
│   └── nginx/
└── ansible.cfg
```

## ansible.cfg

```ini
[defaults]
inventory = inventory/hosts.yml
remote_user = deploy
private_key_file = ~/.ssh/id_ed25519
host_key_checking = False

[privilege_escalation]
become = True
become_method = sudo
become_user = root
```

## Rolling Updates

```bash
# Update one server at a time
ansible-playbook playbooks/update.yml --serial 1

# Update 30% of hosts at a time
ansible-playbook playbooks/update.yml --serial 30%
```

## Code Review Checklist

- [ ] All tasks have descriptive names
- [ ] FQCN used for all modules (`ansible.builtin.*`)
- [ ] `state` explicitly defined on all tasks
- [ ] Sensitive data uses `no_log: true`
- [ ] Secrets stored in vault, not plaintext
- [ ] Handlers used for service restarts
- [ ] Tasks tagged appropriately
- [ ] Playbook tested with `--check --diff` before production run
- [ ] Inventory uses variables not hardcoded values
- [ ] `become: yes` set at play level not task level
