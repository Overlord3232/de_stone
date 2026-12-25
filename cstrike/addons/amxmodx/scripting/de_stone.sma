/*
 * de_stone - камни вместо гранат для Counter-Strike 1.6 (AMX Mod X)
 * Copyright (C) 2026 Overlord3232
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

#include <amxmodx>
#include <fakemeta>
#include <hamsandwich>
#include <fun>
#include <cstrike>


// ==================================================***ЗАМЕНА МОДЕЛИ НЕГРАНАТЫ НА МОДЕЛЬ КАМНЯ***=========================================================================================

// Пути к моделям (относительно папки cstrike)
#define V_MODEL "models/v_stone.mdl"   // в руках, вид от первого лица
#define P_MODEL "models/p_stone.mdl"   // в руках, вид от третьего лица
#define W_MODEL "models/w_stone.mdl"   // брошенная или лежащая на земле

// ===========================================================================
// Новая модель ножа от первого лица
#define V_KNIFE "models/v_knife_stone.mdl"

new bool:g_has_v, bool:g_has_p, bool:g_has_w, bool:g_has_knife;

public plugin_precache()
{
	// =======================================================================
	// Проверяем карту
	new szMap[32];
	get_mapname(szMap, charsmax(szMap));
	if (!equali(szMap, "de_stone"))
		return;

	// =======================================================================
	// Отсутствующие файлы пропускаются, чтобы игра не вылетала
	if (file_exists(V_MODEL))
	{
		precache_model(V_MODEL);
		g_has_v = true;
	}

	if (file_exists(P_MODEL))
	{
		precache_model(P_MODEL);
		g_has_p = true;
	}



	if (file_exists(W_MODEL))
	{
		precache_model(W_MODEL);
		g_has_w = true;
		// Здесь, а не в plugin_init, чтобы поймать и armoury_entity на карте
		register_forward(FM_SetModel, "fw_SetModel");
	}

	// ============================================================================
	// Безопасно прекешируем новую модель ножа от первого лица
	if (file_exists(V_KNIFE))
	{
		precache_model(V_KNIFE);
		g_has_knife = true;
	}

	// ============================================================================
	// Звук от попадания камня
	precache_sound("player/pl_fallpain3.wav");
}

// Игрок достал гранату
public fw_Deploy(ent)
{
	new id = get_pdata_cbase(ent, 41, 4) // владелец оружия

	if (!is_user_alive(id))
		return;

	if (g_has_v)
		set_pev(id, pev_viewmodel2, V_MODEL);

	if (g_has_p)
		set_pev(id, pev_weaponmodel2, P_MODEL);
}

// Игра назначает модель брошенной или лежащей гранате
public fw_SetModel(ent, const model[])
{
	if (!equal(model, "models/w_hegrenade.mdl"))
		return FMRES_IGNORED;

	engfunc(EngFunc_SetModel, ent, W_MODEL)
	return FMRES_SUPERCEDE;
}

// ========================================================================================================================================================================================


// ==================================================***УДАЛЕНИЕ АУДИО И ТЕКСТОВОГО СООБЩЕНИЯ О ГРАНАТЕ***=================================================================================

// ==========================================================================

// Удаляем аудио сообщение
public Del_Audio_Message()
{
	new audio[20];

	get_msg_arg_string(2, audio, charsmax(audio));

	// Здесь использован тернарный оператор! Если вы это модифицируете и не знаете что это такое - спросите ИИ он вам сгенерирует этот участок попроще через if - else
	return equal(audio, "%!MRAD_FIREINHOLE") ? PLUGIN_HANDLED : PLUGIN_CONTINUE;

}

// ==========================================================================

// Удаляем текст в чате
public Del_Text_Message()
{
	new args = get_msg_args();

	if (args < 5 || get_msg_argtype(args) != ARG_STRING)
	return PLUGIN_CONTINUE;

	new msg[20];

	get_msg_arg_string(args, msg, charsmax(msg));

	// Здесь опять был использован тернарный оператор
	return equal(msg, "#Fire_in_the_hole") ? PLUGIN_HANDLED : PLUGIN_CONTINUE;
}

// ========================================================================================================================================================================================


// ======================================***УБИРАЮ ВЗРЫВ НЕГРАНАТЫ И ДЕЛАЮ ЧТОБЫ ПОСЛЕ ПАДЕНИЯ ЕЕ МОЖНО БЫЛО ПОДОБРАТЬ***==================================================================

#define PICKUP_DELAY 2.0 // через какое время можно подобрать камень(гранату)
#define HE_MARKER 1337 // метка брошенных гранат


// =========================================================================
// Убираем взрыв
public No_explosion(ent, const model[])
{
	if(!equal(model, "models/w_hegrenade.mdl"))
		return FMRES_IGNORED;

	if (!pev_valid(ent))
		return FMRES_IGNORED;

	// Если модель уже заменена на камень, всё равно отключаем взрыв и ставим метку,
	// если это брошенная граната (dmgtime > 0.0)
	new Float:dmgtime;
	pev(ent, pev_dmgtime, dmgtime);

	if (dmgtime == 0.0)
		return FMRES_IGNORED;

	// Отключаем взрыв и помечаем гранату
	set_pev(ent, pev_dmgtime, get_gametime() + 999999.0);
	set_pev(ent, pev_iuser1, HE_MARKER);
	set_pev(ent, pev_fuser1, 0.0); // сбрасываем таймер приземления на всякий случай

	return FMRES_IGNORED;
}

// =========================================================================
// Подбираем брошенный камень/гранату
public Pick_up_grenade(ent)
{
	if (g_has_w)
	{
		new mdl[64];
		pev(ent, pev_model, mdl, charsmax(mdl));

		if (!equal(mdl, W_MODEL))
			engfunc(EngFunc_SetModel, ent, W_MODEL);

	}

	if (!pev_valid(ent) || pev(ent, pev_iuser1) != HE_MARKER)
		return HAM_IGNORED;

	new Float:landTime;
	pev(ent, pev_fuser1, landTime);

	// Ждем, пока граната остановится на земле
	if (landTime == 0.0)
	{
		new Float:velocity[3];
		pev(ent, pev_velocity, velocity);

		if ((_:pev(ent, pev_flags) & FL_ONGROUND) && vector_length(velocity) < 10.0)
			set_pev(ent, pev_fuser1, get_gametime());

		return HAM_IGNORED;
	}

	if (get_gametime() - landTime < PICKUP_DELAY)
		return HAM_IGNORED;

	new Float:origin[3], Float:playerOrigin[3];
	pev(ent, pev_origin, origin);

	new players[32], num, id;
	get_players(players, num, "a"); // только живые

	for (new i = 0; i < num; i++)
	{
		id = players[i];

		// Если граната/камень уже есть — другую не берем
		if (user_has_weapon(id, CSW_HEGRENADE))
			continue;

		pev(id, pev_origin, playerOrigin);

		if (floatabs(playerOrigin[0] - origin[0]) > 32.0 ||
			floatabs(playerOrigin[1] - origin[1]) > 32.0 ||
			floatabs(playerOrigin[2] - origin[2]) > 48.0)
			continue;

		give_item(id, "weapon_hegrenade");
		// Сразу берем камень в руки, чтобы проигралась анимация доставания
		engclient_cmd(id, "weapon_hegrenade");

		// Удаляем лежащую гранату
		set_pev(ent, pev_flags, FL_KILLME);
		return HAM_SUPERCEDE;
	}

	return HAM_IGNORED;
}
// =======================================================================================================================================================================================


// ======================***УБИРАЕМ НОЖ ОТ ТРЕТЬЕГО ЛИЦА, СТАВИМ НОВУЮ МОДЕЛЬ ОТ ПЕРВОГО + УБИРАЕМ ЗВУКИ И УРОН ОТ НОЖА***=========================


// ===========================================================================
// Убираем нож от третьего лица и ставим новую модель от первого
public new_knife_models(ent)
{
	new id = get_pdata_cbase(ent, 41, 4);

	if (!is_user_alive(id))
		return;

	if (g_has_knife)
		set_pev(id, pev_viewmodel2, V_KNIFE); // Новая модель от первого лица

	set_pev(id, pev_weaponmodel2, ""); // Убираем нож от третьего лица
}
// ===========================================================================
// Удаляю звуки ножа
public Del_knife_sounds(id, chanel, const sample[])
{

	if (contain(sample, "weapons/knife_") != -1)
		return FMRES_SUPERCEDE;

	return FMRES_IGNORED;
}

// ============================================================================
// Убираю урон от ножа
public Block_knife_damage(victim, attacker)
{
	if (attacker > 0 && attacker <= 32 && is_user_alive(attacker) && get_user_weapon(attacker) == CSW_KNIFE)
		return HAM_SUPERCEDE;

	return HAM_IGNORED;
}

public Block_knife_damage2(victim, inflictor, attacker, Float:damage, bits)
{
	// inflictor == attacker: удар самим игроком, а не камнем
	if (inflictor == attacker && attacker >= 1 && attacker <= 32 && is_user_alive(attacker)
		&& get_user_weapon(attacker) == CSW_KNIFE)
	{
		SetHamReturnInteger(0);
		return HAM_SUPERCEDE;
	}
	return HAM_IGNORED;
}

// ============================================================================
// Боремся с вип моделями
public fw_PostThink(id)
{
	if (!is_user_alive(id))
		return;

	switch (get_user_weapon(id))
	{
		case CSW_KNIFE:
		{
			if (g_has_knife) ForceModel(id, pev_viewmodel2, V_KNIFE);
			ForceModel(id, pev_weaponmodel2, "");
		}

		case CSW_HEGRENADE:
		{
			if (g_has_v) ForceModel(id, pev_viewmodel2, V_MODEL);
			if (g_has_p) ForceModel(id, pev_weaponmodel2, P_MODEL);
		}
	}
}

// Меняем только если модель чужая, чтобы не плодить строки каждый кадр
ForceModel(id, field, const model[])
{
	new current[64];
	pev(id, field, current, charsmax(current));

	if (!equal(current, model))
		set_pev(id, field, model);
}

// =======================================================================================================================================================================================



// ================================================================***ЗАПРЕЩЯЕМ ВСЕ ОРУЖИЕ КРОМЕ ГРАНАТЫ И НОЖА + УБИРАЕМ БРОНЮ***=======================================================================


// ============================================================================
// Блокируем все оружие кроме гранаты и ножа
public Block_weapons(id, item)
{
	new classname[32];

	pev(item, pev_classname, classname, charsmax(classname));

	if (equal(classname, "weapon_knife") || equal(classname, "weapon_hegrenade"))
		return HAM_IGNORED;

	set_pev(item, pev_flags, FL_KILLME); // Чтобы не валялось на земле
	SetHamReturnInteger(0);
	return HAM_SUPERCEDE;
}

public Del_armor()
{
	new players[32], num, CsArmorType:type;
	get_players(players, num, "a"); // Только живые

	for (new i = 0; i < num; i++)
	{
		if (cs_get_user_armor(players[i], type) > 0 || type != CS_ARMOR_NONE)
			cs_set_user_armor(players[i], 0, CS_ARMOR_NONE);
	}
}

// =======================================================================================================================================================================================



// =================================================================================***УРОН ОТ КАМНЯ***===================================================================================

#define STONE_DAMAGE 10.0 // Какой урон при попадании камня

public Stone_hit(ent, victim)
{
	// Только живые игроки
	if (victim < 1 || victim > 32 || !is_user_alive(victim))
		return HAM_IGNORED;

	// Только брошенный камень, который еще никого не ударил
	if (pev(ent, pev_iuser1) != HE_MARKER || pev(ent, pev_iuser2))
		return HAM_IGNORED;

	new Float:landTime, Float:velocity[3];
	pev(ent, pev_fuser1, landTime);
	pev(ent, pev_velocity, velocity);

	// Лежащий или еле катящийся камень не бьет
	if (landTime != 0.0 || vector_length(velocity) < 100.0)
		return HAM_IGNORED;

	new hp = get_user_health(victim);
	ExecuteHamB(Ham_TakeDamage, victim, ent, pev(ent, pev_owner), STONE_DAMAGE, DMG_CLUB);

	// Урон не прошел (например попали по своему)
	if (get_user_health(victim) >= hp)
		return HAM_IGNORED;

	set_pev(ent, pev_iuser2, 1); // один бросок бьет один раз

	emit_sound(victim, CHAN_VOICE, "player/pl_fallpain3.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM);

	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("ScreenFade"), _, victim);
	write_short(1<<10); // гаснет через 0.25
	write_short(0); // без задержки
	write_short(0); // плавное исчезновение
	write_byte(255); // красный
	write_byte(0); // зеленый
	write_byte(0); // синий
	write_byte(80); // прозрачность (0-255)
	message_end();

	return HAM_IGNORED;
}

// =======================================================================================================================================================================================


// =================================================================================***НАСТРОЙКА YaPB БОТОВ***===================================================================================


// Если у вас есть данные боты, то вот удобная настройка, чтобы они все же нормально играли на этой карте и не тупили
new const BOT_CVARS[][] = {"yb_stab_close_enemies", "yb_random_knife_attacks", "yb_grenadier_mode", "yb_botbuy"};
new const BOT_VALUES[] = {0, 0, 1, 0};
new g_old[sizeof BOT_CVARS];
new bool:g_changed[sizeof BOT_CVARS];

public Setup_bots()
{
	for (new i = 0; i < sizeof BOT_CVARS; i++)
	{
		new p = get_cvar_pointer(BOT_CVARS[i]);
		if (!p)
			continue; // Если ботов нет или нет такой настройки

		g_old[i] = get_pcvar_num(p);
		g_changed[i] = true;
		set_pcvar_num(p, BOT_VALUES[i]);
	}
}

// Возвращаем настройки при смене карты
public plugin_end()
{
	for (new i = 0; i < sizeof BOT_CVARS; i++)
	{
		if (g_changed[i])
			set_cvar_num(BOT_CVARS[i], g_old[i]);
	}
}

// Запрещаем вытаскивать нож ботам пока есть граната/камень
public Block_bot_knife(id)
{
	// Действует на игроков тоже
	if (user_has_weapon(id, CSW_HEGRENADE))
		return PLUGIN_HANDLED;

	return PLUGIN_CONTINUE;
}


// =======================================================================================================================================================================================




public plugin_init()
{
	register_plugin("de_stone", "1.0", "Overlord3232");

// ==========================================================================

	// Проверка какая сейчас карта! Если не de_stone плагин дальше не идет
	new szMap[64];
	get_mapname(szMap, charsmax(szMap));

	if (!equali(szMap, "de_stone"))
		return;
// ==========================================================================

	// Замена НЕгранаты на модель камня
	RegisterHam(Ham_Item_Deploy, "weapon_hegrenade", "fw_Deploy", 1);

// ==========================================================================
	// Удаление Радио оповещения и оповещения в чате о гранате
	register_message(get_user_msgid("TextMsg"), "Del_Text_Message");
	register_message(get_user_msgid("SendAudio"), "Del_Audio_Message");

// =========================================================================
	// Убираем взрыв
	register_forward(FM_SetModel, "No_explosion");

	// Даем возможность подобрать гранату
	RegisterHam(Ham_Think, "grenade", "Pick_up_grenade");

// =========================================================================
	// Убираем нож от третьего лица и ставим новую модель от первого
	RegisterHam(Ham_Item_Deploy, "weapon_knife", "new_knife_models", 1);

// =========================================================================
	// Убираем звуки ножа
	register_forward(FM_EmitSound, "Del_knife_sounds")

// Запрещаем любое оружие на карте кроме гранаты/камня и ножа
	RegisterHam(Ham_AddPlayerItem, "player", "Block_weapons");
	set_task(0.5, "Del_armor", _, _, _, "b"); // каждые полсекунды

// =========================================================================
	// Убираем урон от ножа
	RegisterHam(Ham_TraceAttack, "player", "Block_knife_damage");
	RegisterHam(Ham_TakeDamage, "player", "Block_knife_damage2");

// =========================================================================
	// Урон от камня
	RegisterHam(Ham_Touch, "grenade", "Stone_hit");

// ========================================================================
	// Боремся с вип моделями
	register_forward(FM_PlayerPostThink, "fw_PostThink", 1);
	register_forward(FM_UpdateClientData, "fw_PostThink");

// =======================================================================
	// Настраиваем ботов
	set_task(3.0, "Setup_bots");

	// Запрещаем ботам доставать нож пока есть камень/граната
	register_clcmd("weapon_knife", "Block_bot_knife");

// ========================================================================
	// Отмена мешающих плагинов на время  данной карты
	//set_task(1.0, "Pause_plugins") // Раскоментируйте если нужно убрать мешающие плагины на данной карте
}

// =====================================================================***ЕСЛИ МЕШАЕТ КАКОЙ НИБУДЬ ПЛАГИН***============================================================================

// Если какой нибудь плагин все же мешает игре на карте, то на время этой карты можно выключить все эти плагины
/* Раскоментируйте если нужно убрать мешающие плагины на данной карте
new const OFF_PLUGINS[][] = {"vip_addons.amxx"}; // В этот массив вписываем мешающие на данной карте плагины

public Pause_plugins()
{
	for (new i = 0; i < sizeof OFF_PLUGINS; i++)
	{
		if (find_plugin_byfile(OFF_PLUGINS[i]) == -1)
		{
			server_print("[de_stone] НЕ НАЙДЕН: %s", OFF_PLUGINS[i]);
			continue;
		}

		pause("ac", OFF_PLUGINS[i]); 
		server_print("[de_stone] пауза: %s", OFF_PLUGINS[i]);

	}
	
}
*/

// =====================================================================================================================================================================================
