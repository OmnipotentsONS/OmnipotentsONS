class MenuTestsCommandlet extends Commandlet;

var int Failures, DrawCalls, ClickCalls;

function Check(bool bCorrect, string Label)
{
    if (bCorrect)
        Log("HOSPITALER_MENU_TEST PASS "$Label);
    else
    {
        Log("HOSPITALER_MENU_TEST FAIL "$Label);
        Failures++;
    }
}

function bool OriginalDraw(Canvas C)
{
    DrawCalls++;
    return true;
}

function bool OriginalClick(GUIComponent Sender)
{
    ClickCalls++;
    return true;
}

function TestMenu(TestGUIController GUI, UT2K4OnslaughtLoginMenu Menu, string Label)
{
    local UT2K4Tab_OnslaughtMap Tab;
    local TeleporterInteraction Hook;

    Menu.c_Main = new class'GUITabControl';
    Menu.c_Main.TabStack.Length = 1;
    Menu.c_Main.TabStack[0] = new class'GUITabButton';
    Tab = new class'UT2K4Tab_OnslaughtMap';
    Tab.Controller = GUI;
    Tab.i_Background = new class'GUIImage';
    Tab.PageOwner = new class'TestOnslaughtMenu';
    Menu.c_Main.TabStack[0].MyPanel = Tab;
    GUI.SetMenu(Menu);
    GUI.ActivePage = new class'TestOnslaughtMenu';
    Check(class'TeleporterInteraction'.static.FindMapTab(GUI) == Tab,
        Label$" live tab found despite stale page owner and overlay");

    Hook = new class'TeleporterInteraction';
    Hook.Tab_ONSMap = Tab;
    Hook.OldOnDraw = OriginalDraw;
    Hook.OldOnClick = OriginalClick;
    Tab.i_Background.OnDraw = Hook.OnDraw;
    Tab.i_Background.OnClick = Hook.OnClick;
    Hook.NotifyLevelChange();
    DrawCalls = 0;
    ClickCalls = 0;
    Check(Tab.i_Background.OnDraw(None) && Tab.i_Background.OnClick(None)
        && DrawCalls == 1 && ClickCalls == 1 && Hook.Tab_ONSMap == None,
        Label$" travel restores both callbacks");
    GUI.SetMenu(None);
    Check(class'TeleporterInteraction'.static.FindMapTab(GUI) == None,
        Label$" closed resident tab not selected");
}

event int Main(string Params)
{
    local TestGUIController GUI;
    local UT2K4OnslaughtLoginMenu Menu;

    Log("HOSPITALER_MENU_TEST replication defaults remote="
        $int(class'TeleporterReplicationInfo'.default.RemoteRole)
        $" alwaysRelevant="$class'TeleporterReplicationInfo'.default.bAlwaysRelevant
        $" skipActorProperties="$class'TeleporterReplicationInfo'.default.bSkipActorPropertyReplication);
    GUI = new class'TestGUIController';
    Check(class'TeleporterInteraction'.static.FindMapTab(None) == None,
        "GUI not ready");
    Menu = new class'UT2K4OnslaughtLoginMenu';
    GUI.SetMenu(Menu);
    Menu.c_Main = None;
    Check(class'TeleporterInteraction'.static.FindMapTab(GUI) == None,
        "tab control not ready");
    TestMenu(GUI, Menu, "stock menu");
    Menu = new class'TestOnslaughtMenu';
    TestMenu(GUI, Menu, "derived menu");
    Log("HOSPITALER_MENU_TEST failures="$Failures);
    return Failures;
}

defaultproperties
{
    IsClient=False
    IsServer=False
    IsEditor=True
    LogToStdout=True
}
