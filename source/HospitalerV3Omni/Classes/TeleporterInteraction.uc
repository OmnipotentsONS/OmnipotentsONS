class TeleporterInteraction extends Interaction;

var TeleporterReplicationInfo RepInfo;
var UT2K4Tab_OnslaughtMap Tab_ONSMap;

delegate bool OldOnDraw(Canvas C);
delegate bool OldOnClick(GUIComponent Sender);

event NotifyLevelChange()
{
    Cleanup();
}

function Cleanup()
{
    RestoreMenu();
    if (RepInfo != None)
        RepInfo.MenuInteraction = None;
    RepInfo = None;
    bRequiresTick = false;
    if (Master != None)
        Master.RemoveInteraction(self);
}

function RestoreMenu()
{
    if (Tab_ONSMap != None && Tab_ONSMap.i_Background != None)
    {
        Tab_ONSMap.i_Background.OnDraw = OldOnDraw;
        Tab_ONSMap.i_Background.OnClick = OldOnClick;
    }
    if (RepInfo != None)
        RepInfo.Tab_ONSMap = None;
    Tab_ONSMap = None;
    OldOnDraw = None;
    OldOnClick = None;
}

static function UT2K4Tab_OnslaughtMap FindMapTab(GUIController GUI)
{
    local UT2K4OnslaughtLoginMenu Menu;
    local UT2K4Tab_OnslaughtMap Tab;
    local int i;

    if (GUI == None)
        return None;

    Menu = UT2K4OnslaughtLoginMenu(GUI.FindMenuByClass(class'UT2K4OnslaughtLoginMenu'));
    if (Menu == None || Menu.c_Main == None)
        return None;

    for (i = 0; i < Menu.c_Main.TabStack.Length; i++)
    {
        if (Menu.c_Main.TabStack[i] == None)
            continue;
        Tab = UT2K4Tab_OnslaughtMap(Menu.c_Main.TabStack[i].MyPanel);
        if (Tab != None && Tab.Controller == GUI && Tab.i_Background != None)
            return Tab;
    }

    return None;
}

function Tick(float DeltaTime)
{
    local UT2K4Tab_OnslaughtMap Tab;

    if (RepInfo == None || RepInfo.bDeleteMe || ViewportOwner == None)
    {
        Cleanup();
        return;
    }

    Tab = FindMapTab(GUIController(ViewportOwner.GUIController));
    if (Tab != None && Tab == Tab_ONSMap)
        return;

    RestoreMenu();
    if (Tab == None)
        return;

    Tab_ONSMap = Tab;
    RepInfo.Tab_ONSMap = Tab;
    OldOnDraw = Tab.i_Background.OnDraw;
    OldOnClick = Tab.i_Background.OnClick;
    Tab.i_Background.OnDraw = OnDraw;
    Tab.i_Background.OnClick = OnClick;
    Log("HOSPITALER_TELEPORT menu hooked "$Tab);
}

function bool OnDraw(Canvas C)
{
    local bool Result;

    Result = OldOnDraw(C);
    if (RepInfo != None && !RepInfo.bDeleteMe)
        RepInfo.OnDraw(C);
    return Result;
}

function bool OnClick(GUIComponent Sender)
{
    if (RepInfo != None && !RepInfo.bDeleteMe && RepInfo.OnClick(Sender))
        return true;
    return OldOnClick(Sender);
}

defaultproperties
{
    bActive=false
    bRequiresTick=true
}
