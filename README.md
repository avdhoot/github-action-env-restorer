# GitHub Action Env Restorer

When you SSH into a GitHub self-hosted runner, your shell doesn't have the `PATH` or `ENV` variables set by previous steps (like `actions/setup-python`).

### Usage
Run this command inside your runner terminal:
```bash
curl -sSL https://raw.githubusercontent.com/avdhoot/github-action-env-restorer/main/load-gh-env.sh > load-env.sh
source load-env.sh
