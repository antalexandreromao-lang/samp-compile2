// =========================================================
//  Golden Gun HEADSHOT com:
//  - RAIO na cabeça
//  - SOM de explosão
//  - ANIMAÇÃO de morte
//  - Clima chuvoso 4 min
//  Autor: ChatGPT
// =========================================================

#include <a_samp>

#define GOLDEN_WEAPON        24     // Desert Eagle
#define GOLDEN_DAMAGE        40.0   // Dano PD
#define COLOR_GOLD           0xFFD700AA

#define STORM_WEATHER        8
#define SUNNY_WEATHER        1
#define TEMPO_CHUVA          240000 // 4 minutos

new bool:GoldenGunAtiva[MAX_PLAYERS];
new chuvaTimer[MAX_PLAYERS];

public OnFilterScriptInit()
{
    print("\n-----------------------------------------------------");
    print("  FS Golden Gun Headshot + Raio + Animacao carregado ");
    print("-----------------------------------------------------\n");
    return 1;
}

public OnPlayerConnect(playerid)
{
    GoldenGunAtiva[playerid] = false;
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if(!strcmp(cmdtext, "/goldengun", true))
    {
        GoldenGunAtiva[playerid] = !GoldenGunAtiva[playerid];

        if(GoldenGunAtiva[playerid])
        {
            GivePlayerWeapon(playerid, GOLDEN_WEAPON, 9999);
            SendClientMessage(playerid, COLOR_GOLD, ">> Voce ativou a GOLDEN GUN!");
        }
        else
        {
            SendClientMessage(playerid, COLOR_GOLD, ">> Voce desativou a GOLDEN GUN.");
        }
        return 1;
    }
    return 0;
}

public OnPlayerGiveDamage(playerid, damagedid, Float:amount, weaponid, bodypart)
{
    if(!GoldenGunAtiva[playerid] || weaponid != GOLDEN_WEAPON)
        return 1;

    if(bodypart != 9)
    {
        SendClientMessage(playerid, 0xAAAAAAFF, ">> So conta se for TIRO NA CABECA!");
        return 1;
    }

    new Float:x, Float:y, Float:z;
    GetPlayerPos(damagedid, x, y, z);

    CreateExplosion(x, y, z + 1.0, 12, 5.0);

    PlayerPlaySound(damagedid, 1159, x, y, z);
    PlayerPlaySound(playerid, 1159, x, y, z);

    ApplyAnimation(damagedid, "PED", "BIKE_fallR", 4.1, 0, 0, 0, 0, 0);

    SetPlayerHealth(damagedid, 0);

    GameTextForPlayer(playerid, "~y~HEADSHOT DOURADO!", 1200, 3);
    GameTextForPlayer(damagedid, "~r~VOCE FOI EXECUTADO!", 1200, 3);

    SendClientMessage(playerid, COLOR_GOLD, ">> HEADSHOT! Um raio caiu na vitima!");
    SendClientMessage(damagedid, 0xFF0000AA, ">> Voce levou um HEADSHOT da Golden Gun!");

    SetPlayerWeather(playerid, STORM_WEATHER);

    if(chuvaTimer[playerid]) KillTimer(chuvaTimer[playerid]);
    chuvaTimer[playerid] = SetTimerEx("VoltarClimaNormal", TEMPO_CHUVA, false, "i", playerid);

    return 1;
}

forward VoltarClimaNormal(playerid);
public VoltarClimaNormal(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;

    SetPlayerWeather(playerid, SUNNY_WEATHER);
    SendClientMessage(playerid, 0x00AEEFff, ">> A chuva passou. O clima voltou ao normal.");

    return 1;
}
