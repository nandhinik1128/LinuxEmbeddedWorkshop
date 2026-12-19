# Day 1 – Linux User and Group Management

## 1. Project Overview

This project demonstrates Linux user and group management through practical implementation using Ubuntu Linux.

The objective is to automate the creation of multiple users, organize them into department-based groups, configure their home directories and login shells, and enforce password changes at first login.

## 2. Tools and Technologies Used

- Operating System: Ubuntu Linux
- Virtualization: Oracle VirtualBox
- Shell: Bash
- Version Control: Git
- Repository Hosting: GitHub

## 3. Project Requirements

The following requirements were implemented:

- Create 10 department-based Linux groups.
- Create 100 Linux user accounts.
- Assign 10 users to each department.
- Configure appropriate primary groups.
- Create individual home directories.
- Set Bash as the default login shell.
- Configure password expiry to require a password change at first login.
- Verify all user and group configurations.

## 4. Department and User Details

| Department | Group Name | User Prefix | Number of Users |
|---|---|---|---:|
| Development | developers | dev | 10 |
| Testing | testers | test | 10 |
| DevOps | devops | ops | 10 |
| Support | support | sup | 10 |
| Human Resources | hr | hr | 10 |
| Finance | finance | fin | 10 |
| Sales | sales | sales | 10 |
| Marketing | marketing | mkt | 10 |
| Design | designers | des | 10 |
| Analytics | analysts | ana | 10 |
| **Total** | **10 Groups** | | **100 Users** |

## 5. Implementation

### Step 1: Group Creation

Created 10 department groups using the `groupadd` command.

Example:

```bash
sudo groupadd developers
sudo groupadd testers
```

### Step 2: User Creation

Created 100 user accounts using Bash automation.

The `useradd` command was used to create accounts with individual home directories and Bash login shells.

Example:

```bash
sudo useradd -m -s /bin/bash -g developers dev01
```

### Step 3: User and Group Management

Assigned users to their respective department groups and verified their primary group memberships.

Commands used:

```bash
id dev01
getent group developers
```

### Step 4: Password Expiry Configuration

Configured all 100 users to change their passwords during their next login.

Command used:

```bash
sudo chage -d 0 dev01
```

The configuration was applied to all 100 accounts through a Bash loop.

### Step 5: Verification

Verified the user accounts, groups, home directories, login shells and password expiry settings.

Commands used:

```bash
getent group developers testers devops support hr finance sales marketing designers analysts
```

```bash
getent passwd | grep -cE '^(dev|test|ops|sup|hr|fin|sales|mkt|des|ana)[0-9]{2}:'
```

```bash
id dev01
sudo passwd -S dev01
sudo chage -l dev01
```

Also verified that all 100 users had existing home directories and `/bin/bash` as their login shell.

## 6. Verification Results

| Verification | Expected Result | Status |
|---|---|---|
| Department groups | 10 | PASS |
| Total user accounts | 100 | PASS |
| Users per department | 10 | PASS |
| Primary group assignment | Correct | PASS |
| Home directories | Present | PASS |
| Login shell | /bin/bash | PASS |
| Password configured | Yes | PASS |
| First-login password change | Enabled | PASS |

## 7. Project Structure

```text
Day-1-User-Group-Management/
│
├── README.md
│
├── scripts/
│   └── day1_user_automation.sh
│
└── screenshots/
    └── Practical execution screenshots
```

## 8. Learning Outcomes

Through this practical exercise, I learned:

- Linux user and group administration.
- Creating multiple users through Bash automation.
- Managing primary group assignments.
- Configuring home directories and login shells.
- Managing password expiry using `chage`.
- Verifying Linux account information.
- Using Git and GitHub for project version control.

## 9. Conclusion

Successfully implemented and verified a Linux user and group management system consisting of 100 users across 10 departments.

Bash scripting was used to automate repetitive administrative tasks, and GitHub was used to maintain the project source code and practical evidence.

**Day 1 – Completed Successfully.**
