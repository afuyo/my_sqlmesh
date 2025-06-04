# GitLab Crash Course Recap (with `master` branch)

This is a quick reference guide for common GitLab tasks, such as creating branches, committing changes, and rebasing, using the `master` branch.

## Git Commands

| Command                                             | Description                                                  |
|-----------------------------------------------------|--------------------------------------------------------------|
| `git checkout -b <branch-name>`                     | Create and switch to a new branch                            |
| `git checkout <branch-name>`                        | Switch to an existing branch                                 |
| `git add <file>`                                    | Stage a specific file                                        |
| `git add .`                                         | Stage all changes in the current directory                   |
| `git commit -am "message"`                          | Commit all changes with a message                             |
| `git push `                                         | Push changes to GitLab                                       |
| `git pull origin master`                            | Pull the latest changes from `master`                        |
| `git fetch origin`                                  | Fetch changes from GitLab (without merging)                  |
| `git merge <branch-name>`                           | Merge a branch into your current branch                      |
| `git rebase origin/master`                          | Rebase your branch onto `master`                             |
| `git rebase --continue`                             | Continue rebase after resolving conflicts                    |
| `git rebase --abort`                                | Abort the rebase and return to the previous state            |
| `git push origin <branch-name> --force-with-lease`  | Push rebased branch (force push with safety)                 |

---

## Key GitLab Tasks

### 1. Create a New Branch
```bash
git checkout -b new-branch-name
git push origin new-branch-name
