# create-mr.md

You’re in the root of a GitLab-backed project. This workflow will:

1. Create a new feature branch
2. Apply AI-driven edits to your code
3. Run your tests/build
4. Commit, push, and open a Merge Request in GitLab

---

## Inputs

```yaml
inputs:
  branch_name:
    description: "Name of the new feature branch"
    required: true
  target_branch:
    description: "Target branch for the MR"
    default: "main"
```

---

## 1. Create feature branch

```xml
<run>
git fetch && git checkout -b {{inputs.branch_name}}
</run>
```

---

## 2. Apply or edit your code

```xml
<ai>
On branch `{{inputs.branch_name}}`, implement your feature or fix:
- Describe in plain English what changes you need.
Cline will generate and apply the necessary diffs automatically.
</ai>
```

---

## 3. Run tests / build

```xml
<run>
# adjust these commands to your project sqlmesh stuff goes here

</run>
```

---

## 4. Commit changes

```xml
<run>
git add .
git commit -am "feat: automated edits by Cline on {{inputs.branch_name}}"
</run>
```

---

## 5. Push branch

```xml
<run>
git push -u origin {{inputs.branch_name}}
</run>
```

---

## 6. Create GitLab Merge Request

```xml
<run>
glab mr create \
  --source {{inputs.branch_name}} \
  --target {{inputs.target_branch}} \
  --fill \
  --title "feat(cli): {{inputs.branch_name}}" \
  --description "This MR was created end-to-end by a Cline workflow."
</run>
```

---

**How to use:**

1. Save this file as `.cline/workflows/create-mr.md` in your repo.
2. From anywhere in the `cline` repo, run:

   ```
   /create-mr branch_name=feature/awesome-widget
   ```
