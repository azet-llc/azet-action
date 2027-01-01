# GitHub Actions 에서 쓰는 azet

[azet](https://azet.io/products/harness-code-ko)은 터미널에서 일하는 AI예요. 이 액션은 저장소에서 azet에게 일을 시켜요. 시킬 일을 적지 않으면 풀 리퀘스트를 검토하고, 찾은 것을 댓글 하나로 남겨요.

[English](README.md)

## 새 풀 리퀘스트마다 검토받기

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

그리고 저장소에 키를 넣어 주세요. `azet login` 으로 로그인해 두었으면 이 한 줄이면 돼요.

```sh
cat ~/.config/azet/key | gh secret set AZET_API_KEY
```

azet은 바뀐 것 전체와 그것이 닿는 곳을 읽고, 의심스러운 곳은 돌려 보고, 몇째 줄이 어떻게 틀렸는지와 가장 작은 고침을 말해요. 이미 누가 한 말은 되풀이하지 않고, 찾은 것이 없으면 아무것도 올리지 않아요. [azet이 쓴 검토](https://github.com/azet-llc/azet-review-example/pull/1)를 보세요.

## 다른 일 시키기

`prompt` 에 하고 싶은 일을 그대로 적으세요.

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
            보안 문제가 알려진 의존성을 찾아 올리고 테스트를 돌린 뒤,
            무엇을 어떻게 확인했는지 적어 풀 리퀘스트 하나로 올려 줘.
            올릴 것이 없으면 아무것도 하지 마.
```

`prompt: /security-review` 나 `prompt: /review src/payments` 도 대화에서처럼 돼요.

## 옵션

| 입력 | 하는 일 | 기본값 |
|---|---|---|
| `api-key` | AZET 키. 시크릿에서 넘겨요 | 꼭 필요해요 |
| `prompt` | 시킬 일. 비우면 풀 리퀘스트를 검토하고 댓글을 남겨요 | |
| `max-credits` | 한 번에 쓸 수 있는 크레딧(1크레딧은 0.5센트). 다 쓰면 남은 일을 말하고 단계가 실패로 끝나요 | `100` |
| `max-steps` | 한 번에 할 수 있는 걸음 수 | |
| `args` | azet 의 다른 옵션. 예: `--read-only`, `--effort max` | |
| `version` | 쓸 버전. 예: `3.6.0` | 가장 새 버전 |
| `github-token` | 저장소를 읽고 댓글을 쓸 때 쓰는 토큰 | 작업의 토큰 |

출력 `answer` 에 azet이 마지막에 한 말이 들어 있어요. 실행 요약에도 같은 글이 있어요.

## 알아 두세요

- **포크.** GitHub은 포크에서 온 풀 리퀘스트에 시크릿을 주지 않아요. 모르는 사람이 쓴 글을 AI가 읽게 되니 그게 맞아요. `if:` 줄을 그대로 두세요.
- **팀의 규칙을 지켜요.** `AGENTS.md` 와 `CLAUDE.md` 에 적힌 것, `.claude/settings.json` 이 막은 것을 따라요. 검토에서 볼 것은 `REVIEW.md` 에 적으세요.
- **병합은 안 해요.** 시키지 않은 결제, 발송, 삭제도 하지 않아요.
- **키는 모델에게 가지 않아요.** 환경 변수와 파일에 든 키는 모델이 읽기 전에 가려요.
- 저장소는 저절로 꺼내요. 작업에서 이미 꺼냈거나 언어와 패키지를 준비해 두었으면 그것을 그대로 써요.

안 되는 것이나 바라는 것이 있으면 [이슈](https://github.com/azet-llc/azet-action/issues)로 알려 주세요.
