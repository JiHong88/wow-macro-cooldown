# v0.2.0-beta.1

**Experimental beta for WoW Forever 1.60.1. No in-game testing yet.** Only mocked tests have run. Combat restrictions, taint, shared cooldowns, simultaneous activation and GodJohnson compatibility are unverified.

**실게임 미검증 베타입니다.** 매크로의 두 줄이 모두 실행될 수 있으며, /사용 13 또는 14는 급장 외의 장신구도 사용할 수 있습니다.

Create a WOTF_PVP macro with a fixed Will of the Forsaken icon. Select /macrocd 13 or /macrocd 14 before binding. A slot-based /use may activate another equipped item. Both lines may fire. [Setup / 설치 안내](https://github.com/JiHong88/wow-macro-cooldown#readme)

Based on ForsakenTrinket v0.1.1.

- Run /macrocd bind with your PvP trinket equipped. Track only the racial when unbound, empty or wearing a different item.
- Replace periodic scans with events and a one-shot expiry timer.
- Remember slot and enabled state per character. Keep /wftpvp as an alias.
- Add Korean and English status messages and mocked cooldown and UI tests.
- Client compatibility and shared cooldown behavior await testing.
