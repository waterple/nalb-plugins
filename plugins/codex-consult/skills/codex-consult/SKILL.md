---
name: codex-consult
description: "Bring the local Codex (GPT) CLI in as a second-model consultant to cross-check the LOGIC, STRUCTURE, and ARGUMENTATION of an answer/plan/draft, while Claude stays the main driver and writes the final synthesis. Use when the user wants a second opinion, cross-validation, or debate on how to structure or reason about something — NOT for fetching facts (facts come from authoritative sources). Korean triggers: codex랑 상의, 코덱스한테 물어봐, GPT 의견도 들어봐, 교차검증, 논리/구조 검토, 다른 모델이랑 토의해줘. English triggers: consult codex, second opinion from gpt, cross-check with codex, debate the structure. Also runs on /codex-consult."
---

# codex-consult — Codex(GPT)를 논리·구성 검증 파트너로 활용

Claude가 메인 드라이버로 일하면서, 답안의 **논리·구조·논증**을 로컬 `codex`(GPT) CLI에 자문받아 교차검증하고, 최종 정리는 Claude가 한다.

## 핵심 원칙 (반드시 지킬 것)
1. **Claude가 메인**: 질문 해석·초안 작성·최종 종합은 Claude가 한다. Codex는 **자문역**일 뿐이다.
2. **Codex에는 논리·구조·논증만 묻는다**: 답안 구성, 추론의 타당성, 반론, 누락 점검.
3. **사실은 Codex에 묻지 않는다**: 수치·용량·정의·인용 출처 등 사실은 **권위 있는 출처**(교과서, PubMed 등 의학 MCP)에서 가져온다.
4. **모델 합의 ≠ 진실**: Claude와 Codex가 같은 답을 내도 정답 보장이 아니다. 의견이 갈리면 **다수결이 아니라 출처로 판정**한다. Codex가 새로운 사실 주장을 하면 **반드시 출처로 재검증**한다.

## 언제 Codex에 묻나 (게이트 — 필요한 것만, 매번 전부 X)
- ① **요구사항/출제의도 해석**: "이 질문이 진짜 묻는 핵심·범위가 뭐라고 보나?"
- ② **답안 구조/목차**: "이 주제를 어떤 틀로 조직하는 게 가장 논리적인가?"
- ③ **논증 빈틈**: "내 추론에 비약·누락·순환논리가 있나?"
- ④ **반론·예외**: "전문가/교수가 반박할 지점은? 빠뜨린 예외 케이스는?"
- ⑤ **누락 점검**: "다부분 질문인데 안 다룬 파트가 있나?"

**Codex에 묻지 말 것** (→ 전부 출처에서): 약물 용량·검사 수치·cutoff, 가이드라인 권고 등급, 역학 수치, 인용 출처, 드문 질환의 구체적 사실.

## Codex 호출 방법 (검증된 방식 — 그대로 사용)
`codex`는 PATH에 있고 ChatGPT 구독으로 인증되어 있다(API 키 불필요). **비대화형 호출 시 빈 stdin을 반드시 넣어야** 멈추지 않는다.

**Windows (PowerShell):**
```powershell
$ans = Join-Path $env:TEMP "codex-consult-$(Get-Random).txt"
$null | codex exec --skip-git-repo-check -s read-only -c 'approval_policy=never' --ephemeral -o $ans "<자문 프롬프트>"
Get-Content $ans -Raw -Encoding UTF8
Remove-Item $ans -Force
```

**macOS / Linux (bash):**
```bash
ans="$(mktemp)"
codex exec --skip-git-repo-check -s read-only -c approval_policy=never --ephemeral -o "$ans" "<자문 프롬프트>" </dev/null
cat "$ans"; rm -f "$ans"
```

플래그 의미:
- `$null |` / `</dev/null` → **빈 stdin (필수)**. 없으면 codex가 stdin 대기로 무한 정지한다.
- `-s read-only` → codex가 파일을 수정하지 못함 (순수 텍스트 자문).
- `-c approval_policy=never` → 승인 프롬프트로 멈추지 않음.
- `--ephemeral` → 세션을 디스크에 남기지 않음.
- `-o <파일>` → 최종 답변만 깔끔하게 파일로 추출 (stdout엔 배너/노이즈가 섞임).
- (선택) `-m <모델>` → 더 가볍거나 다른 모델 지정. 기본은 gpt-5.5이며 reasoning이 높아 다소 느릴 수 있다.

> 참고: 더 견고한(어떤 셸 환경에서도 stdin 멈춤이 없는) 래퍼 스크립트가 `scripts/codex-consult.ps1` / `scripts/codex-consult.sh`에 있다. 위 직접 명령이 표준이며, 혹시 stdin에서 멈추면 스크립트를 사용하라.

### 자문 프롬프트 작성 요령
Codex에 보낼 프롬프트에 **맥락 + Claude의 현재 초안/추론 + 구체적 질문**을 담고, "사실 검증 말고 논리·구성만" 명시한다. 예:
> "다음은 [주제] 답안의 구조 초안이다: [초안]. 이 구조의 논리적 약점·빠진 부분·더 나은 조직 방식을 비판적으로 지적하라. 사실관계는 검증하지 말고 **논리와 구성만** 평가하라."

## 워크플로우
1. Claude: 질문 파싱 + **사실·근거는 출처에서** 수집한다.
2. Claude: 1차 구조안·추론 초안을 작성한다.
3. 필요한 게이트에서 **Codex 자문 호출**(위 명령). 필요하면 초안을 다듬어 2~3라운드 주고받는다.
4. Claude: Codex 지적을 검토·반영한다. **Codex가 꺼낸 사실 주장은 출처로 재검증**한다.
5. Claude: 최종 답안을 종합한다. 의견이 갈렸던 지점과 어떻게(어떤 출처로) 판정했는지 간단히 남긴다.

## 실패 처리
- 답을 못 받거나 타임아웃 → 한 번 재시도. 계속 실패하면 사용자에게 알리고 `codex doctor`로 로그인/연결 상태 확인을 제안한다.
- 응답이 느리면(gpt-5.5는 reasoning이 높음) `-m`으로 더 가벼운 모델을 쓰거나 자문 범위를 좁힌다.
