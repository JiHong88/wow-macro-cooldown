# MacroCooldown

Experimental WoW Forever 1.60.1 addon based on ForsakenTrinket v0.1.1. **No in-game verification yet.** No external libraries, extra action buttons, macro editing or automatic casts.

## 설치 및 설정

기존 ForsakenTrinket을 끄고 Interface/AddOns/MacroCooldown/ 안에 MacroCooldown.toc 및 Lua 파일 두 개를 설치합니다. 13번 슬롯에 PvP 급장을 장착하고 /macrocd 13 다음 /macrocd bind 를 입력합니다. 14번 슬롯이면 /macrocd 14 로 먼저 선택합니다. bind는 선택한 슬롯의 아이템 ID를 저장하므로 실제 급장인지 확인한 후 실행하세요. 다른 등급의 급장으로 교체하면 다시 등록합니다.

등록 전, 빈 슬롯, 등록 ID 불일치 시 의지만 추적합니다. 이 설정은 표시만 바꿉니다. 아래 /사용 13 은 다른 장신구도 사용하므로 이를 원하지 않으면 해당 줄을 빼세요.

매크로 하나를 WOTF_PVP라는 이름으로 만들고 포세이큰의 의지 아이콘을 직접 선택합니다. 기본 행동 단축바에 올립니다.

```
#showtooltip 포세이큰의 의지
/시전 포세이큰의 의지
/사용 13
```

**두 줄 모두 실행을 시도합니다.** 동시 소모 방지 기능은 없습니다. 공유 쿨타임과 실제 소모 여부는 게임에서 확인해야 합니다.

- /macrocd 14 또는 /macrocd 13 사용 시 매크로의 /사용 번호도 직접 변경합니다.
- /macrocd on 또는 /macrocd off 로 표시를 전환합니다. /macrocd 로 상태를 확인합니다. /wftpvp 도 지원합니다. 캐릭터별 저장입니다.
- 하나라도 쿨타임이 끝나면 덮어쓴 타이머를 지우고 둘 다 재사용 대기 중이면 포세이큰의 의지 시간을 표시합니다. 자원이나 군중 제어 상태는 판단하지 않습니다.
- 전투 중 값을 판독할 수 없으면 기본 표시로 돌아갈 수 있습니다. 아이콘 고정을 위해 매크로에서도 직접 아이콘을 선택합니다.

## English setup

Disable ForsakenTrinket. Put the TOC and both Lua files under Interface/AddOns/MacroCooldown/. Equip an on-use PvP trinket in slot 13. Create one macro named WOTF_PVP with the explicit Will of the Forsaken icon and drag it onto a default bar.

```
#showtooltip Will of the Forsaken
/cast Will of the Forsaken
/use 13
```

Select /macrocd 13 or /macrocd 14, equip your PvP trinket there and run /macrocd bind to save its item ID per character. Repeat for a different ID. Unbound, empty or mismatched slots track only the racial. Both macro lines can attempt activation. Remove the /use line to avoid activating another item in that slot. Exclusive use and shared cooldowns are unverified. For slot 14, also change /use. Toggle with /macrocd on or /macrocd off.

The overlay clears when either cooldown is ready and displays spell 7744 when both are cooling down. Readiness means cooldown only. Restricted data, unsupported rates or missing equipment may leave the native display. Only standard named bars are scanned. No dependency on GodJohnson.

## Verification

Run `lua5.1 tests/run.lua` from the repository root. Mocks cannot establish combat safety. All client checks below are pending.

- Record GetBuildInfo(), locale and addon versions. Check /reload, relog, both slots, unequip, macro moves, page and stance changes.
- Test both ready, each independently cooling down, both cooling down and both expiry orders. Trigger an unrelated GCD. Check for duplicate numbers and fixed icon.
- Compare direct use with a single macro press under valid control effects. Record both cooldowns before and after, actual effects and shared lockout separately.
- Repeat with default UI alone and with GodJohnson. Check combat transitions, clicks, keybinds, restricted values, blocked actions, Lua errors and taint logs. Verify recovery after combat.

[Forever spell fields](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellSharedDocumentation.lua) limit isOnGCD reliability to SPELL_UPDATE_COOLDOWN. The addon remembers matching readable times. Item-only GCDs and missed events need testing.

## Extension design

Only the WOTF_PVP preset ships. Future rules can map macro names to a fixed icon, ordered spell/item/slot sources and a policy. Proposed semantics use ANY to clear when any source is ready, ALL to clear when all are ready, PRIORITY for the first listed source, and MIN/MAX for shortest/longest active time. No custom rule editor yet.

## Release

CurseForge project 1869339. Store CF_API_KEY as a GitHub Actions repository secret. After client checks, set the repository variable WOW_TESTED_SHA to the tested commit's full SHA. Push a tag such as v0.2.0-beta.1 on that commit to run [BigWigsMods/packager](https://github.com/BigWigsMods/packager) for GitHub and CurseForge. Confirm both uploads and the Forever version before announcing.
