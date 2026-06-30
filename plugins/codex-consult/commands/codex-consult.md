---
description: Consult the local Codex (GPT) CLI to critique the logic/structure of the current work, then synthesize.
---

자문 주제 / 검토 대상: $ARGUMENTS

**codex-consult 워크플로우를 실행하라** (codex-consult 스킬의 원칙을 따른다):

1. 무엇을 교차검증할지 정한다 — 출제의도 해석 / 답안 구조 / 논증 빈틈 / 반론·예외 / 누락 점검 중 해당되는 것. (**사실은 제외** — 사실은 출처에서.)
2. Claude의 현재 초안·추론 + 구체적 질문을 담아 자문 프롬프트를 만든다. "사실 검증 말고 **논리·구성만** 평가하라"를 명시한다.
3. Codex를 비대화형으로 호출한다 (**빈 stdin 필수**):
   - Windows:
     ```powershell
     $ans = Join-Path $env:TEMP "codex-consult-$(Get-Random).txt"
     $null | codex exec --skip-git-repo-check -s read-only -c 'approval_policy=never' --ephemeral -o $ans "<자문 프롬프트>"
     Get-Content $ans -Raw -Encoding UTF8; Remove-Item $ans -Force
     ```
   - macOS/Linux:
     ```bash
     ans="$(mktemp)"; codex exec --skip-git-repo-check -s read-only -c approval_policy=never --ephemeral -o "$ans" "<자문 프롬프트>" </dev/null; cat "$ans"; rm -f "$ans"
     ```
4. Codex 피드백을 검토·반영한다. Codex가 꺼낸 **사실 주장은 출처로 재검증**한다 (모델 말만 믿지 않는다).
5. 최종 답안은 **Claude가 종합**한다. Codex와 합의/이견이 있던 지점과 출처 기반 판정 결과를 간단히 남긴다.
