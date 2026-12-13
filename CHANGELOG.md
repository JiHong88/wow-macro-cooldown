# v0.3.0-beta.1

- 주문책과 가방에서 항목을 끌어 놓아 매크로 그룹을 만들 수 있습니다. 전투 밖에서 `/macrocd groups`로 시작하세요.
- 표시 정책은 시전 순서를 바꾸지 않습니다. 여러 항목이 함께 소모되거나 장비가 교체될 수 있습니다.
- Create a character macro or link an existing macro without editing it. Choose a source icon and ANY, ALL, PRIORITY, MIN or MAX for each group.
- Display policy never selects casts. Commands run in order and can consume multiple items or equip gear.
- Existing WOTF_PVP settings are preserved.

## v0.2.0-beta.2

**WoW Forever 1.60.1 · 급장 설정 UI / Trinket settings**

ESC → 설정 → 애드온 → MacroCooldown에서 착용한 급장을 클릭해 등록하세요. 위쪽(13) 또는 아래쪽(14) 슬롯과 아이템 ID가 캐릭터별로 저장됩니다. 기존 등록 정보는 유지됩니다.

- `/macrocd ui`로 설정창을 열 수 있습니다.
- 등록 해제와 쿨타임 표시 전환을 지원합니다. 전투 중에는 설정 버튼이 잠깁니다.
- 매크로의 `/사용` 번호는 직접 맞춰 주세요. 같은 슬롯에 다른 장신구를 장착하면 그 장신구가 사용될 수 있습니다.

Open Settings → AddOns → MacroCooldown or type `/macrocd ui`. Click the upper (13) or lower (14) trinket to save the slot and item ID together. Existing bindings and slash commands are preserved. You can clear the binding or toggle the overlay outside combat. Match the macro's `/use` slot manually.

[Setup / 설치 안내](https://github.com/JiHong88/wow-macro-cooldown#readme)

## v0.2.0-beta.1

**WoW Forever 1.60.1 Beta**

매크로의 두 줄이 모두 실행될 수 있으며, /사용 13 또는 14는 급장 외의 장신구도 사용할 수 있습니다.

Create a WOTF_PVP macro with a fixed Will of the Forsaken icon. Select /macrocd 13 or /macrocd 14 before binding. A slot-based /use may activate another equipped item. Both lines may fire. [Setup / 설치 안내](https://github.com/JiHong88/wow-macro-cooldown#readme)

Based on ForsakenTrinket v0.1.1.

- Run /macrocd bind with your PvP trinket equipped. Track only the racial when unbound, empty or wearing a different item.
- Replace periodic scans with events and a one-shot expiry timer.
- Remember slot and enabled state per character. Keep /wftpvp as an alias.
- Add Korean and English status messages and mocked cooldown and UI tests.
