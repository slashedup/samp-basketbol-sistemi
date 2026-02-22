enum (<<= 1) {
    STATE_FREE,
    STATE_BOUNCED = 1,
    STATE_SHOT,
    STATE_SKIMMED
} ;

enum (<<= 1) {

    PLAYER_FREE,
    PLAYER_BUSY = 1,
    PLAYER_BOUNCING,
    PLAYER_SPINNING,
    PLAYER_PICKINGUP
} ;

//———————-Saha Konfigürasyonu
#define MAX_COURTS 256

enum CourtInfo
{
    COURT_NAME[32],
    COURT_HOOPS,
    Float:COURT_FIRST_HOOP_POS[4],
    Float:COURT_SECOND_HOOP_POS[4]  // Þu anlýk kullanýlmýyor
}
new Court[MAX_COURTS][CourtInfo] ; 


enum E_COURT_VARIABLES {

    CourtHoop[2],                           // Pota Objeleri
    CourtBasketball,                        // Basketbol Topu Objesi
    CourtBasketball_BouncerID,              // Topu sektiren oyuncu ID
    CourtBasketball_State,                  // Topun durumu
    ShooterAccuracy,                        // Atýþ isabeti
    bool:ShooterAccuracyTurn,               // Ýsabet barý yönü
    CourtBasketball_PasserID,               // Pas atan oyuncu ID
    bool:IsBeingShot,                       // Atýþ yapýlýyor mu?
    bool:IsBeingFailed,                     // Atýþ baþarýsýz mý?
    Float:CourtBasketball_SlopeDistance,    // Mesafe
    Float:CourtBasketball_SlopeHeight,      // Yükseklik
    Float:CBasketball_FailSlopeDistance,    
    Float:CBasketball_FailSlopeHeight,      
    CourtBasketball_Skims,                  // Sekme sayýsý
    Float:CBasketball_PassSlopeDistance,    
    Float:CBasketball_PassSlopeHeight,      
    Float:BounceHeight,                     
    Float:BounceRotationY,                  
    Float:BounceRotationZ,                  
    Float:SpinRot,                          // Parmakta çevirme rotasyonu
    bool:SpinTurn                           // Hangi kolda döndüðü
} ;

new CourtVars [ MAX_COURTS ] [ E_COURT_VARIABLES ] ;

enum E_BASKET_PLAYER_VARS {
    Editor_Court_ID,                        // Saha ID
    Editor_Court_Hoop,                      // Oluþturulan pota (1-2)
    ThrottleUpdate,                         
    PlayerCourtID,                          // Oyuncunun oynadýðý saha
    bool:PlayerBlocking,                    // Blok yapýyor mu?
    PlayerState,                            // Oyuncu durumu (meþgul/serbest)
    bool:PlayerImmunity,                    // Topun çalýnmazlýk korumasý

} ;
new BasketPlayerVars [ MAX_PLAYERS ] [ E_BASKET_PLAYER_VARS ] ;


new
    Timer_Bounce[MAX_COURTS],
    Timer_BounceDelayedStart[MAX_COURTS],
    Timer_BounceRunDelayedStart[MAX_COURTS],
    Timer_BounceRunBack[MAX_COURTS],
    Timer_BounceBack[MAX_COURTS],
    Timer_Accuracy[MAX_COURTS],
    Timer_Shoot[MAX_COURTS],
    Timer_Fail[MAX_COURTS],
    Timer_Skim[MAX_COURTS],
    Timer_Pass[MAX_COURTS],
    Timer_Airblock[MAX_PLAYERS],
    Timer_Endblock[MAX_PLAYERS],
    Timer_StayBounce[MAX_COURTS],
    Timer_StayBounceBack[MAX_COURTS],
    Timer_RunBounce[MAX_COURTS],
    Timer_RunBounceBack[MAX_COURTS],
    Timer_Spin[MAX_COURTS],
    Timer_KillSpin[MAX_COURTS]
;

stock LoadCourts()
{
    new count = 0;
    for(new i = 0; i < MAX_COURTS; i++)
    {
        new file[64];
        format(file,64,"Courts/%d.ini",i);
        if(fexist(file))
        {
            format(Court[i][COURT_NAME],32,dini_Get(file, "Name"));
            Court[i][COURT_HOOPS] = dini_Int(file, "Hoops");
            Court[i][COURT_FIRST_HOOP_POS][0] = dini_Float(file, "Hoop_1_Pos_0");
            Court[i][COURT_FIRST_HOOP_POS][1] = dini_Float(file, "Hoop_1_Pos_1");
            Court[i][COURT_FIRST_HOOP_POS][2] = dini_Float(file, "Hoop_1_Pos_2");
            Court[i][COURT_FIRST_HOOP_POS][3] = dini_Float(file, "Hoop_1_Pos_3");
            if(Court[i][COURT_HOOPS] == 2)
            {
                Court[i][COURT_SECOND_HOOP_POS][0] = dini_Float(file, "Hoop_2_Pos_0");
                Court[i][COURT_SECOND_HOOP_POS][1] = dini_Float(file, "Hoop_2_Pos_1");
                Court[i][COURT_SECOND_HOOP_POS][2] = dini_Float(file, "Hoop_2_Pos_2");
                Court[i][COURT_SECOND_HOOP_POS][3] = dini_Float(file, "Hoop_2_Pos_3");
            }

            CourtVars[i][CourtHoop][0] = CA_CreateObject_SC(946, Court[i][COURT_FIRST_HOOP_POS][0], Court[i][COURT_FIRST_HOOP_POS][1], Court[i][COURT_FIRST_HOOP_POS][2], 0.0, 0.0, Court[i][COURT_FIRST_HOOP_POS][3]);

            new Float:bX, Float:bY;
            GetXYInFrontOfObject(CourtVars[i][CourtHoop][0], bX, bY, 2.0);
            CourtVars[i][CourtBasketball] = CA_CreateObject_SC(2114, bX, bY, Court[i][COURT_FIRST_HOOP_POS][2]-2.0, 0.0, 0.0, 0.0);

            if(Court[i][COURT_HOOPS] == 2)
            {
                 CourtVars[i][CourtHoop][1] = CA_CreateObject_SC(946, Court[i][COURT_SECOND_HOOP_POS][0], Court[i][COURT_SECOND_HOOP_POS][1], Court[i][COURT_SECOND_HOOP_POS][2], 0.0, 0.0, Court[i][COURT_SECOND_HOOP_POS][3]);
            }

            CourtVars[i][CourtBasketball_BouncerID] = INVALID_PLAYER_ID;
            CourtVars[i][CourtBasketball_State] = STATE_FREE;

            count++;
        }
    }
    printf("Toplam %d basketbol sahasý yüklendi.",count);
}

stock GetAvailablecourtid() 
{
    new ID = -1;
    for(new i = 0; i < MAX_COURTS; i++)
    {
        new file[64];
        format(file,64,"Courts/%d.ini",i);
        if(!fexist(file))
        {
            ID = i;
            break;
        }
    }
    return ID;
}

CMD:basketedit(playerid)
{
    if ( GetPlayerAdminLevel ( playerid ) < ADMIN_LVL_SENIOR ) {

        return SendServerMessage ( playerid, COLOR_ERROR, "Eriþim Reddedildi", "A3A3A3", "Bu komutu kullanmak için yetkiniz yok.") ;
    }

    inline e_basketball_menu(pid, dialogid, response, listitem, string:inputtext[]) {
        #pragma unused pid, dialogid, inputtext

        if ( response ) {
            if(listitem == 0) { //Saha oluþtur
            
                BasketPlayerVars [ playerid ] [ Editor_Court_ID ] = GetAvailablecourtid(); 

                if(BasketPlayerVars [ playerid ] [ Editor_Court_ID ] < 0) {
                    return SendClientMessage(playerid, -1, "Daha fazla saha oluþturulamaz!");
                }
 
                inline e_basketball_menu_name(pidx, dialogidx, responsex, listitemx, string:inputtextx[]) {
                    #pragma unused pidx, dialogidx, listitemx

                    if(!responsex) {
                        return cmd_basketedit(playerid);
                    }
                    else if(responsex)
                    {
                        if( strlen(inputtextx) > 48) {
                            SendClientMessage(playerid, -1, "Girdiðiniz isim çok uzun. 32 karakter olarak kýsaltýldý.");
                        }
                        new str[128];
                        format(Court[BasketPlayerVars [ playerid ] [ Editor_Court_ID ]][COURT_NAME], 32, "%s", inputtextx);
                        format(str, sizeof(str), "Saha ismini \"%s\" olarak belirlediniz.", Court[BasketPlayerVars [ playerid ] [ Editor_Court_ID ]][COURT_NAME]);
                        SendClientMessage(playerid, -1, str);

                        inline e_basketball_menu_hoop(pidy, dialogidy, responsey, listitemy, string:inputtexty[]) {
                            #pragma unused pidy, dialogidy, inputtexty

                            if(!responsey)
                            {
                                return cmd_basketedit(playerid);
                            }
                            else if(responsey)
                            {
                                new Float:pos[3];
                                GetPlayerPos(playerid, pos[0], pos[1], pos[2]);
                                if(listitemy == 0 || listitemy == 1){ 
                                
                                    if ( listitemy == 1 ) {
                                        SendClientMessage(playerid, -1, "2 potalý sahalar bu sürümde desteklenmiyor. 1 potalý olarak ayarlanýyor." ) ;
                                    }

                                    Court[BasketPlayerVars [ playerid ] [ Editor_Court_ID ]][COURT_HOOPS] = 1;
                                    SendClientMessage(playerid, -1, "1-Pota olarak ayarlandý.");
                                    SendClientMessage(playerid, -1, "Lütfen potayý hizalayýn ve kaydet butonuna týklayýn.");
                                    BasketPlayerVars[playerid][Editor_Court_Hoop] = 1;
                                    GetXYInFrontOfPlayer(playerid, pos[0], pos[1], 2.5);
                                    CourtVars[BasketPlayerVars [ playerid ] [ Editor_Court_ID ]][CourtHoop][0] = CA_CreateObject_SC(946, pos[0], pos[1], pos[2]+1.15, 0.0, 0.0, 0.0);
                                    EditObject(playerid, CourtVars[BasketPlayerVars [ playerid ] [ Editor_Court_ID ]][CourtHoop][0]);
                                }
                            }
                        }

                        Dialog_ShowCallback ( playerid, using inline e_basketball_menu_hoop, DIALOG_STYLE_LIST, "Saha tipi seçin", "1-Potalý\n2-Potalý","Onayla","Geri" );
                    }
                }

                Dialog_ShowCallback ( playerid, using inline e_basketball_menu_name, DIALOG_STYLE_INPUT, "Sahayý isimlendirin", "Aþaðýya bir isim girin", "Onayla", "Ýptal" );

            }

            else if(listitem == 1) //Saha sil
            {
                // Henüz kodlanmadý
            }
            else if(listitem == 2) //Sahaya ýþýnlan
            {
                // Henüz kodlanmadý
            }
        }
    }

    Dialog_ShowCallback ( playerid, using inline e_basketball_menu, DIALOG_STYLE_LIST, "Basketbol Editörü", "Saha Oluþtur\nSaha Sil\nSahaya Iþýnlan", "Onayla", "Ýptal" );

    return 1;
}

CMD:basketrefresh(playerid)
{
    if ( GetPlayerAdminLevel ( playerid ) < ADMIN_LVL_JUNIOR ) {

        return SendServerMessage ( playerid, COLOR_ERROR, "Eriþim Reddedildi", "A3A3A3", "Bu komutu kullanmak için yetkiniz yok.") ;
    }

    new courtid = GetNearestHoop(playerid);
    if(courtid == -1) return SendClientMessage(playerid, -1, "Herhangi bir basketbol potasýnýn yakýnýnda deðilsiniz!");

    RefreshBasketballCourt(courtid ) ;
    SendClientMessage(playerid, -1, "Basketbol sahasý baþarýyla yenilendi.");

    return 1;
}

RefreshBasketballCourt(courtid) {

    if ( courtid == -1 ) {

        return true ;
    }

    KillAllTimers(courtid);
    SOLS_DestroyObject(CourtVars[courtid][CourtBasketball], "Basketball/RefreshBasketballCourt", false);
    CourtVars[courtid][CourtBasketball_BouncerID] = INVALID_PLAYER_ID ;
    new Float:pos[3];
    pos[0] = Court[courtid][COURT_FIRST_HOOP_POS][0];
    pos[1] = Court[courtid][COURT_FIRST_HOOP_POS][1];
    pos[2] = Court[courtid][COURT_FIRST_HOOP_POS][2];
    GetXYInFrontOfObject(CourtVars[courtid][CourtHoop][0], pos[0], pos[1], 2.0);
    CourtVars[courtid][CourtBasketball] = CA_CreateObject_SC(2114, pos[0], pos[1], pos[2]-2.0, 0.0, 0.0, 0.0);

    CourtVars[courtid][CourtBasketball_BouncerID] = INVALID_PLAYER_ID ;
    CourtVars[courtid][CourtBasketball_State] = STATE_FREE ;

    return true ;
}