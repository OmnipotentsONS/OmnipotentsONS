class TestGUIController extends GUIController;

function SetMenu(GUIPage Menu)
{
    MenuStack.Length = 0;
    if (Menu != None)
    {
        MenuStack.Length = 1;
        MenuStack[0] = Menu;
    }
    ActivePage = Menu;
}
