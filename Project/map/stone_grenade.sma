#include <amxmodx>
#include <fakemeta>
#include <hamsandwich>
#include <fun>


// ==================================================***ЗАМЕНА МОДЕЛИ НЕГРАНАТЫ НА МОДЕЛЬ КАМНЯ***=========================================================================================

// Пути к моделям (относительно папки cstrike)
#define V_MODEL "models/v_stone.mdl"   // в руках, вид от первого лица
#define W_MODEL "models/w_stone.mdl"   // брошенная или лежащая на земле

new bool:g_has_v;

public plugin_precache()
{
    // Отсутствующие файлы пропускаются, чтобы игра не вылетала
    if (file_exists(V_MODEL))
    {
        precache_model(V_MODEL);
        g_has_v = true;
    }


    if (file_exists(W_MODEL))
    {
        precache_model(W_MODEL);
        // Здесь, а не в plugin_init, чтобы поймать и armoury_entity на карте
        register_forward(FM_SetModel, "fw_SetModel");
    }
}

// Игрок достал гранату
public fw_Deploy(ent)
{
    new id = get_pdata_cbase(ent, 41, 4) // владелец оружия

    if (!is_user_alive(id))
        return;

    if (g_has_v)
        set_pev(id, pev_viewmodel2, V_MODEL);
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
public Del_AudioMessage()
{
    new audio[20];

    get_msg_arg_string(2, audio, charsmax(audio));

    // Здесь использован тернарный оператор! Если вы это модифицируете и не знаете что это такое - спросите ИИ он вам згенерирует этот участок по проще через if - else
    return equal(audio, "%!MRAD_FIREINHOLE") ? PLUGIN_HANDLED : PLUGIN_CONTINUE;

}

// ==========================================================================

// Удаляем текст в чате
public Del_Text_Messahe()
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

#define PICUP_DELAY 2.0 // яерез какое время можно подобрать камень(гранату)
#define HE_MARKER 1337 // метка брошенных гранат


// =========================================================================
// Убираем взрыв
public No_explosion(ent, const model[])
{
    if(!equal(model, "models/w_stone.mdl"))
        return HAM_IGNORED;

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

    if (get_gametime() - landTime < PICUP_DELAY)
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

        // Удаляем лежащую гранату
        set_pev(ent, pev_flags, FL_KILLME);
        return HAM_SUPERCEDE;
    }

    return HAM_IGNORED;
}
// ========================================================================================================================================================================================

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
    register_forward(FM_SetModel, "No_explosion");
    RegisterHam(Ham_Think, "grenade", "Pick_up_grenade");
}

