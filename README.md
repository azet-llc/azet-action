# azet on GitHub Actions

[azet](https://azet.io/products/harness-code) is an AI agent for your terminal. This action gives it a job in your repository. Without one, it reviews the pull request and posts what it finds as one comment.

[한국어](README.ko.md)

## Review every new pull request

```yaml
# .github/workflows/azet-review.yml
name: azet review
on:
  pull_request:
    types: [opened, ready_for_review]
permissions:
  contents: read
  pull-requests: write
jobs:
  review:
    if: github.event.pull_request.draft == false && github.event.pull_request.head.repo.full_name == github.repository
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: azet-llc/azet-action@v1
        with:
          api-key: ${{ secrets.AZET_API_KEY }}
```

Then give the repository a key. Once you've signed in with `azet login`:

```sh
cat ~/.config/azet/key | gh secret set AZET_API_KEY
```

azet reads the whole change and what it touches, runs what it doubts, and names the line, what goes wrong and the smallest repair. It doesn't repeat what somebody has already said there. If it finds nothing, it posts nothing. Have a look at [a review it has written](https://github.com/azet-llc/azet-review-example/pull/1).

## Any other job

Say it in your own words with `prompt`:

```yaml
on:
  schedule: [{ cron: '0 0 * * 1' }]
permissions:
  contents: write
  pull-requests: write
jobs:
  tidy:
    runs-on: ubuntu-latest
    steps:
      - uses: azet-llc/azet-action@v1
        with:
          api-key: ${{ secrets.AZET_API_KEY }}
          max-credits: 200
          prompt: >
            Look for dependencies with known security holes, raise them, run the tests,
            and open one pull request with what you changed and how you checked it.
            If there is nothing to raise, do nothing.
```

`prompt: /security-review` and `prompt: /review src/payments` work here too, as in a chat.

## Options

| Input | What it does | Default |
|---|---|---|
| `api-key` | Your AZET key, from a secret | required |
| `prompt` | The job. Left out: review the pull request and comment | |
| `max-credits` | The most credit one run may use, at half a cent each. At the limit azet says what is left to do, and the step fails | `100` |
| `max-steps` | The most steps one run may take | |
| `args` | More options of azet, such as `--read-only` or `--effort max` | |
| `version` | A certain version, such as `3.6.0` | the newest |
| `github-token` | What azet reads and posts with | the job's own token |

The output `answer` holds what azet said at the end. The same text stands in the summary of the run.

## Good to know

- **Forks.** GitHub gives the secrets of your repository to no pull request from a fork, and that is as it should be: the text of a stranger's pull request is read by the agent. Keep the `if:` line.
- **Your rules hold.** What `AGENTS.md` and `CLAUDE.md` say, and what `.claude/settings.json` forbids. Write what you want looked at in reviews into `REVIEW.md`.
- **Nothing is merged.** azet doesn't merge, and it doesn't pay, send or delete anything you didn't ask for.
- **Keys stay out of the model.** Secrets in the environment and in your files are hidden before the model reads them.
- The repository is checked out for you. If your job has done that already, or set up languages and packages, the action works with what is there.

Something is wrong or missing? [Open an issue](https://github.com/azet-llc/azet-action/issues).
