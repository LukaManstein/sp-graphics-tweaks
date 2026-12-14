# Silver Palace Graphics Tweaks

Engine.ini presets for **Silver Palace** (Unreal Engine 5): no motion blur, no chromatic aberration, no film grain, a sharper image, fewer streaming hitches, and an optional performance preset.

**Safe by design:** it only writes a marked block into your own config file
`<game>\SilverPalace\Saved\Config\WindowsClient\Engine.ini`.
No game files are changed, no DLLs, nothing is injected. Uninstall removes the block and keeps everything else.

## Presets

| Preset | What it does | FPS |
|---|---|---|
| **Vanilla-NoBlur** | the game's own look, minus motion blur, colour fringes and film grain | same |
| **Clarity** | Vanilla-NoBlur + light sharpening + fewer texture/shader hitches | same |
| **Performance** | Clarity + cheaper volumetric fog, shadows, lens flares and depth of field | higher |

## Install

1. Close the game.
2. Unpack the archive anywhere (for example inside the game folder).
3. Run **Install.bat** and pick a preset. It finds the game by itself (official launcher, Epic Games, or the folder it sits in); if not, paste the game folder.
4. Start the game.

To change the preset, run Install.bat again. To remove it, run **Uninstall.bat**.
The first install also saves a copy of your old file as `Engine.ini.before-sp-tweaks.bak`.

Command line: `SPTweaks.ps1 -Preset Clarity [-GameDir "F:\...\Silver Palace"]`, `SPTweaks.ps1 -Uninstall`.

## Notes

- Changing graphics in the game menu can rewrite Engine.ini. If the tweaks stop working, run Install.bat again.
- Frame generation and upscaler settings are left to the game menu.

## License

MIT. Unofficial fan project, not affiliated with the developers of Silver Palace.

---

## По-русски

Пресеты Engine.ini для **Silver Palace**: без размытия в движении, хроматической аберрации и зерна, чуть резче картинка, меньше подлагиваний при подгрузке, и пресет на производительность.

**Безопасно:** пишется только помеченный блок в твой файл настроек `Engine.ini`. Файлы игры не меняются, никаких DLL, ничего не внедряется.

1. Закрой игру.
2. Распакуй архив куда угодно.
3. Запусти **Install.bat** и выбери пресет (игра находится сама; если нет — вставь путь к папке игры).
4. Удалить: **Uninstall.bat**. Другие настройки в Engine.ini остаются.

Если поменял графику в меню игры и твики пропали — запусти Install.bat ещё раз.
