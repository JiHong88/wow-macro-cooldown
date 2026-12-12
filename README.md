# MacroCooldown

WoW Forever 1.60.1 addon based on ForsakenTrinket v0.1.1. Combine cooldowns on standard action bars without libraries or extra action buttons.

## 매크로 그룹 만들기 · 0.3.0 개발 버전

기존 ForsakenTrinket을 끄고 MacroCooldown 폴더를 Interface/AddOns/에 넣은 뒤 게임을 다시 시작하세요. 0.2 버전의 급장 설정은 그대로 유지됩니다.

1. 전투 밖에서 `/macrocd groups` 또는 설정 → 애드온 → MacroCooldown → 매크로 그룹 관리를 엽니다.
2. 새 그룹에 고유한 매크로 이름을 입력합니다. 한글은 보통 5글자까지 가능합니다. WOTF_PVP는 기존 급장 전용입니다.
3. 주문책 또는 가방에서 최대 5개를 끌어 놓습니다. 기존 줄에 놓으면 교체됩니다. 위 버튼으로 순서를 바꾸고 아이콘 버튼으로 표시할 그림을 고릅니다.
4. ANY 버튼을 눌러 표시 정책을 바꿉니다. 미리보기에 마우스를 올려 생성될 명령을 확인하세요.
5. 매크로 생성 및 저장 → 매크로 집기를 누르고 원하는 기본 단축바 칸에 놓습니다. 직접 작성한 매크로가 있다면 이름을 정확히 입력하고 기존 매크로에 표시만 연결을 선택하세요.

**정책은 표시만 결정합니다.** 매크로는 버튼을 누를 때마다 위에서부터 명령을 시도합니다. 두 줄이 함께 실행되거나 글로벌 쿨타임으로 다음 줄이 실패할 수 있습니다. 가방에 있는 착용 장비는 사용 시 장착될 수 있습니다. 소모품 개수, 충전 횟수, 자원, 대상 조건으로 시전을 자동 선택하지 않습니다.

| 정책 | 표시 기준 |
| --- | --- |
| ANY | 하나라도 준비되면 숨기고 모두 대기 중이면 첫 항목 표시 |
| ALL | 모두 준비될 때까지 순서상 첫 대기 항목 표시 |
| PRIORITY | 첫 보유 항목만 추적하며 준비되면 숨김 |
| MIN | 대기 중인 항목 중 남은 시간이 가장 짧은 항목 |
| MAX | 대기 중인 항목 중 남은 시간이 가장 긴 항목 |

보유하지 않은 아이템은 건너뜁니다. 필요한 쿨타임을 읽지 못하면 기본 표시로 돌아갑니다. 그룹 삭제 시 실제 매크로는 남습니다. 외부에서 수정한 매크로는 그룹을 삭제한 뒤 표시만 다시 연결하세요. 기존 매크로 연결 시 아이콘은 오버레이에만 적용됩니다.

## 기존 WOTF_PVP 설정

PvP 급장을 장착하고 ESC → 설정 → 애드온 → MacroCooldown에서 위쪽(13) 또는 아래쪽(14) 급장 등록 버튼을 누르세요. /macrocd ui 로도 열 수 있습니다. 캐릭터별로 즉시 저장되며, 다른 등급의 급장으로 바꾸면 다시 등록합니다. 기존 /macrocd bind 명령도 지원합니다.

등록 전, 빈 슬롯, 등록 ID 불일치 시 의지만 추적합니다. 이 설정은 표시만 바꿉니다. 아래 /사용 13 은 다른 장신구도 사용하므로 이를 원하지 않으면 해당 줄을 빼세요.

매크로 하나를 WOTF_PVP라는 이름으로 만들고 포세이큰의 의지 아이콘을 직접 선택합니다. 기본 행동 단축바에 올립니다.

```
#showtooltip 포세이큰의 의지
/시전 포세이큰의 의지
/사용 13
```

**두 줄 모두 실행을 시도합니다.** 동시 소모 방지 기능은 없습니다.

- /macrocd 14 또는 /macrocd 13 사용 시 매크로의 /사용 번호도 직접 변경합니다.
- /macrocd on 또는 /macrocd off 로 표시를 전환합니다. /macrocd 로 상태를 확인합니다. /wftpvp 도 지원합니다. 캐릭터별 저장입니다.
- 하나라도 쿨타임이 끝나면 덮어쓴 타이머를 지우고 둘 다 재사용 대기 중이면 포세이큰의 의지 시간을 표시합니다. 자원이나 군중 제어 상태는 판단하지 않습니다.
- 전투 중 값을 판독할 수 없으면 기본 표시로 돌아갈 수 있습니다. 아이콘 고정을 위해 매크로에서도 직접 아이콘을 선택합니다.

## English setup

Disable ForsakenTrinket, install the whole MacroCooldown folder under Interface/AddOns/ and restart WoW.

In 0.3.0 development builds, open `/macrocd groups` outside combat. Name a group (16 bytes max), drop up to five spells or bag items, pick a fixed icon and click the policy to cycle. Hover Preview, create a character macro, then pick it up and place it on a standard bar. Alternatively, enter an existing macro name and link its display only. Removing a group keeps its macro.

ANY clears when any source is ready. ALL shows the first active cooldown until all are ready. PRIORITY follows the first present source. MIN and MAX select the shortest or longest active timer. Missing items are skipped. The macro attempts each line in order regardless of display policy. Multiple effects can fire, gear may be equipped and the global cooldown can block subsequent lines.

### Legacy WOTF_PVP preset

Equip an on-use PvP trinket in slot 13. Create one macro named WOTF_PVP with the explicit Will of the Forsaken icon and drag it onto a default bar.

```
#showtooltip Will of the Forsaken
/cast Will of the Forsaken
/use 13
```

Equip your PvP trinket, open Settings → AddOns → MacroCooldown (or /macrocd ui) and click Bind upper trinket (13) or Bind lower trinket (14). This saves the slot and item ID per character. Repeat for a different ID. Unbound, empty or mismatched slots track only the racial. Both macro lines can attempt activation. Remove the /use line to avoid activating another item in that slot. For slot 14, also change /use. Toggle with /macrocd on or /macrocd off.

The overlay clears when either cooldown is ready and displays spell 7744 when both are cooling down. Readiness means cooldown only. Restricted data, unsupported rates or missing equipment may leave the native display. Only standard named bars are scanned. No dependency on GodJohnson.

## Verification

Run `lua5.1 tests/run.lua` from the repository root. Use this checklist for client testing.

- Record GetBuildInfo(), locale and addon versions. Check /reload, relog, both slots, unequip, macro moves, page and stance changes.
- Test both ready, each independently cooling down, both cooling down and both expiry orders. Trigger an unrelated GCD. Check for duplicate numbers and fixed icon.
- Compare direct use with a single macro press under valid control effects. Record both cooldowns before and after, actual effects and shared lockout separately.
- Repeat with default UI alone and with GodJohnson. Check combat transitions, clicks, keybinds, restricted values, blocked actions, Lua errors and taint logs. Verify recovery after combat.

[Forever spell fields](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellSharedDocumentation.lua) limit isOnGCD reliability to SPELL_UPDATE_COOLDOWN. The addon remembers matching readable times. Item-only GCDs and missed events need testing.

## Release

CurseForge project 1869339. Store CF_API_KEY as a GitHub Actions repository secret. After client checks, set the repository variable WOW_TESTED_SHA to the tested commit's full SHA. Push a tag such as v0.2.0-beta.1 on that commit to run [BigWigsMods/packager](https://github.com/BigWigsMods/packager) for GitHub and CurseForge. Confirm both uploads and the Forever version before announcing.
