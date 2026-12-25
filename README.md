# de_stone

**Counter-Strike 1.6 · AMX Mod X · GPL-3.0-or-later**

**[Русский](#ru)** · **[English](#en)** · **[Українська](#uk)**

> RU: `README.txt` — быстрая установка, этот файл — подробности.  
> EN: `README.txt` is the quick install, this file has the details.  
> UA: `README.txt` — швидке встановлення, цей файл — подробиці.

## Скриншоты · Screenshots · Скріншоти

<img src="screenshots/photo_1.png" width="32%" alt="de_stone screenshot 1">
<img src="screenshots/photo_2.png" width="32%" alt="de_stone screenshot 2">
<img src="screenshots/photo_3.png" width="32%" alt="de_stone screenshot 3">
<img src="screenshots/photo_4.png" width="32%" alt="de_stone screenshot 4">
<img src="screenshots/photo_5.png" width="32%" alt="de_stone screenshot 5">
<img src="screenshots/photo_6.png" width="32%" alt="de_stone screenshot 6">
<img src="screenshots/photo_7.png" width="32%" alt="de_stone screenshot 7">

---

<a id="ru"></a>

## Русский

Карта `de_stone` для Counter-Strike 1.6 и плагин AMX Mod X к ней: вместо гранат — камни, вместо ножа — голые руки.

### Установка

Нужно: сервер CS 1.6 с Metamod и AMX Mod X 1.8.2 или новее. В `modules.ini` включите `fakemeta`, `hamsandwich`, `fun`, `cstrike`.

1. Скопируйте содержимое папки `cstrike` из архива в папку `cstrike` сервера (карта, плагин, модели).
2. В конец файла `cstrike/addons/amxmodx/configs/plugins.ini` добавьте отдельной строкой:
   ```
   de_stone.amxx
   ```
3. Введите в консоли сервера `changelevel de_stone`.

Проверка: `amx_plugins` — `de_stone` 1.0 со статусом `running`. При FastDL загрузите на него карту, модели.

### Как играется

- Камень заменяет осколочную гранату: он не взрывается.
- Попадание летящего камня отнимает 10 HP, с красной вспышкой и звуком. Один бросок бьёт один раз.
- Упавший камень можно подобрать через 2 секунды после остановки, если у вас нет своего.
- Нож заменён руками: урона и звуков нет, от третьего лица он скрыт.
- Остальное оружие (и бомба C4) блокируется, броня снимается.

### Для разработчиков

Карта сделана в редакторе J.A.C.K. на текстурах Counter-Strike 1.6 / Half-Life. Модели — это стандартные модели CS 1.6, переделанные мной (граната → камень, из модели ножа убран нож), а не сделанные с нуля.

#### Состав архива

```
de_stone/
├── cstrike/
│   ├── addons/amxmodx/plugins/de_stone.amxx
│   ├── addons/amxmodx/scripting/de_stone.sma
│   ├── maps/de_stone.bsp
│   └── models/  (p_stone, v_stone, w_stone, v_knife_stone .mdl)
├── screenshots/
└── Project/
    ├── map/
    └── plugin/
```

#### Что менять в `de_stone.sma`

| Что | Где |
|---|---|
| Пути к моделям | `V_MODEL`, `P_MODEL`, `W_MODEL`, `V_KNIFE` |
| Задержка подбора (2.0 с) | `PICKUP_DELAY` |
| Урон камня (10.0) | `STONE_DAMAGE` |
| Плагины, ставящиеся на паузу на этой карте | `OFF_PLUGINS` |
| Настройки ботов YaPB (возвращаются при смене карты) | `BOT_CVARS`, `BOT_VALUES` |
| Проверка имени карты (в двух местах) | `plugin_precache`, `plugin_init` |

- Плагин работает только на карте `de_stone`.
- По умолчанию на паузу ставится `vip_addons.amxx`. Впишите в `OFF_PLUGINS` свои мешающие плагины.
- Отсутствующие файлы моделей пропускаются без вылета, поэтому при стандартной модели проверьте имя и путь файла.

Компиляция: положите `de_stone.sma` в `addons/amxmodx/scripting/`, на Windows перетащите на `compile.exe`, на Linux запустите `./compile.sh`. Готовый файл из `compiled/` скопируйте в `plugins/`.

### Ссылки

- Telegram: https://t.me/VIM_UA
- YouTube: https://www.youtube.com/@overlord3232 — мой канал
- GitHub: https://github.com/Overlord3232 — другие проекты для CS 1.6
- GameBanana: https://gamebanana.com/members/6290820
- GitHub de_stone: https://github.com/Overlord3232/de_stone
- YouTube video: https://www.youtube.com/watch?v=q_eZRyXOJuc

**Мой сервер.** У меня есть свой сервер — заходите посмотреть карту в действии: IP `57.128.210.53:27025`, в консоли игры: `connect 57.128.210.53:27025`

### Лицензия

Код плагина, мой проект карты, мои текстуры (в том числе `stone.bmp` и `author.wad`) и этот README — GNU GPL версии 3 или (на ваш выбор) более поздней, см. файл `LICENSE`. Изменённые версии распространяйте под той же лицензией, с исходным кодом и указанием автора.

Модели (в том числе переделанные), текстуры, звуки и WAD-файлы самой игры Counter-Strike / Half-Life принадлежат Valve или их авторам; GPL на них не распространяется. Проект не связан с Valve.

Автор: **Overlord3232**, версия 1.0.

---

<a id="en"></a>

## English

The `de_stone` map for Counter-Strike 1.6 and its AMX Mod X plugin: stones instead of grenades, bare hands instead of the knife.

### Installation

You need a CS 1.6 server with Metamod and AMX Mod X 1.8.2 or newer. Enable `fakemeta`, `hamsandwich`, `fun`, `cstrike` in `modules.ini`.

1. Copy the contents of the archive's `cstrike` folder into your server's `cstrike` folder (map, plugin, models).
2. Add this line, on its own, to the end of `cstrike/addons/amxmodx/configs/plugins.ini`:
   ```
   de_stone.amxx
   ```
3. Type `changelevel de_stone` in the server console.

Check: `amx_plugins` should list `de_stone` 1.0 as `running`. If you use FastDL, upload the map, models to it.

### Gameplay

- The stone replaces the HE grenade and does not explode.
- A flying stone takes 10 HP, with a red flash and a sound. One throw hits once.
- A stone can be picked up 2 seconds after it stops, if you do not already have one.
- The knife is replaced by hands: no damage, no sounds, hidden in third person.
- All other weapons (including the C4) are blocked, and armor is removed.

### For developers

The map was made in the J.A.C.K. editor with Counter-Strike 1.6 / Half-Life textures. The models are stock CS 1.6 models that I modified (grenade → stone, knife removed from the knife model), not made from scratch.

#### Package contents

```
de_stone/
├── cstrike/
│   ├── addons/amxmodx/plugins/de_stone.amxx
│   ├── addons/amxmodx/scripting/de_stone.sma
│   ├── maps/de_stone.bsp
│   └── models/  (p_stone, v_stone, w_stone, v_knife_stone .mdl)
├── screenshots/
└── Project/
    ├── map/
    └── plugin/
```

#### What to change in `de_stone.sma`

| What | Where |
|---|---|
| Model paths | `V_MODEL`, `P_MODEL`, `W_MODEL`, `V_KNIFE` |
| Pickup delay (2.0 s) | `PICKUP_DELAY` |
| Stone damage (10.0) | `STONE_DAMAGE` |
| Plugins paused on this map | `OFF_PLUGINS` |
| YaPB bot settings (restored on map change) | `BOT_CVARS`, `BOT_VALUES` |
| Map name check (two places) | `plugin_precache`, `plugin_init` |

- The plugin works only on the `de_stone` map.
- `vip_addons.amxx` is paused by default. Put your own conflicting plugins in `OFF_PLUGINS`.
- Missing model files are skipped without a crash, so if you see a stock model, check the file name and path.

Compiling: put `de_stone.sma` into `addons/amxmodx/scripting/`; on Windows drag it onto `compile.exe`, on Linux run `./compile.sh`. Copy the result from `compiled/` to `plugins/`.

### Links

- Telegram: https://t.me/VIM_UA
- YouTube: https://www.youtube.com/@overlord3232 — my channel
- GitHub: https://github.com/Overlord3232 — other CS 1.6 projects
- GameBanana: https://gamebanana.com/members/6290820
- GitHub de_stone: https://github.com/Overlord3232/de_stone
- YouTube video: https://www.youtube.com/watch?v=q_eZRyXOJuc

**My server.** I have my own server — come and see the map in action: IP `57.128.210.53:27025`, in the game console: `connect 57.128.210.53:27025`

### License

The plugin code, my map project, my own textures (including `stone.bmp` and `author.wad`) and this README are under the GNU GPL version 3 or (at your option) any later version, see `LICENSE`. Distribute modified versions under the same license, with source code and attribution.

Counter-Strike / Half-Life models (including modified ones), stock textures, sounds and WAD files belong to Valve or their authors and are not covered by the GPL. This project is not affiliated with Valve.

Author: **Overlord3232**, version 1.0.

---

<a id="uk"></a>

## Українська

Карта `de_stone` для Counter-Strike 1.6 та плагін AMX Mod X до неї: замість гранат — каміння, замість ножа — голі руки.

### Встановлення

Потрібно: сервер CS 1.6 з Metamod і AMX Mod X 1.8.2 або новішим. У `modules.ini` увімкніть `fakemeta`, `hamsandwich`, `fun`, `cstrike`.

1. Скопіюйте вміст папки `cstrike` з архіву до папки `cstrike` сервера (карта, плагін, моделі).
2. У кінець файлу `cstrike/addons/amxmodx/configs/plugins.ini` додайте окремим рядком:
   ```
   de_stone.amxx
   ```
3. Введіть у консолі сервера `changelevel de_stone`.

Перевірка: `amx_plugins` — `de_stone` 1.0 зі статусом `running`. Якщо є FastDL, завантажте на нього карту, моделі.

### Як грати

- Камінь замінює осколкову гранату: він не вибухає.
- Влучання летючого каменя забирає 10 HP, з червоним спалахом і звуком. Один кидок б'є один раз.
- Камінь можна підібрати через 2 секунди після зупинки, якщо у вас немає свого.
- Ніж замінено руками: урону та звуків немає, від третьої особи його приховано.
- Інша зброя (і бомба C4) блокується, броня знімається.

### Для розробників

Карту зроблено в редакторі J.A.C.K. на текстурах Counter-Strike 1.6 / Half-Life. Моделі — це стандартні моделі CS 1.6, перероблені мною (граната → камінь, з моделі ножа прибрано ніж), а не створені з нуля.

#### Склад архіву

```
de_stone/
├── cstrike/
│   ├── addons/amxmodx/plugins/de_stone.amxx
│   ├── addons/amxmodx/scripting/de_stone.sma
│   ├── maps/de_stone.bsp
│   └── models/  (p_stone, v_stone, w_stone, v_knife_stone .mdl)
├── screenshots/
└── Project/
    ├── map/
    └── plugin/
```

#### Що змінювати в `de_stone.sma`

| Що | Де |
|---|---|
| Шляхи до моделей | `V_MODEL`, `P_MODEL`, `W_MODEL`, `V_KNIFE` |
| Затримка підбирання (2.0 с) | `PICKUP_DELAY` |
| Урон каменя (10.0) | `STONE_DAMAGE` |
| Плагіни, що ставляться на паузу на цій карті | `OFF_PLUGINS` |
| Налаштування ботів YaPB (повертаються при зміні карти) | `BOT_CVARS`, `BOT_VALUES` |
| Перевірка назви карти (у двох місцях) | `plugin_precache`, `plugin_init` |

- Плагін працює лише на карті `de_stone`.
- За замовчуванням на паузу ставиться `vip_addons.amxx`. Впишіть у `OFF_PLUGINS` свої плагіни, що заважають.
- Відсутні файли моделей пропускаються без вильоту, тож якщо бачите стандартну модель, перевірте назву та шлях файлу.

Компіляція: покладіть `de_stone.sma` у `addons/amxmodx/scripting/`, на Windows перетягніть на `compile.exe`, на Linux запустіть `./compile.sh`. Готовий файл із `compiled/` скопіюйте до `plugins/`.

### Посилання

- Telegram: https://t.me/VIM_UA
- YouTube: https://www.youtube.com/@overlord3232 — мій канал
- GitHub: https://github.com/Overlord3232 — інші проєкти для CS 1.6
- GameBanana: https://gamebanana.com/members/6290820
- GitHub de_stone: https://github.com/Overlord3232/de_stone
- YouTube video: https://www.youtube.com/watch?v=q_eZRyXOJuc
**Мій сервер.** У мене є власний сервер — заходьте подивитися карту в дії: IP `57.128.210.53:27025`, у консолі гри: `connect 57.128.210.53:27025`

### Ліцензія

Код плагіна, мій проєкт карти, мої текстури (зокрема `stone.bmp` і `author.wad`) та цей README — GNU GPL версії 3 або (на ваш вибір) пізнішої, див. файл `LICENSE`. Змінені версії поширюйте під тією самою ліцензією, з вихідним кодом і зазначенням автора.

Моделі (зокрема перероблені), текстури, звуки та WAD-файли самої гри Counter-Strike / Half-Life належать Valve або їхнім авторам; GPL на них не поширюється. Проєкт не пов'язаний із Valve.

Автор: **Overlord3232**, версія 1.0.
