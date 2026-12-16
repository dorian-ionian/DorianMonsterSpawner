//=============================================================================
// Interaction_DorianMonsterLabel - draws the package.class name above each
// monster that has a DorianMonsterLabelInv. Added client-side by that inventory.
//=============================================================================
class Interaction_DorianMonsterLabel extends Interaction;

var Color LabelColor;
var float MaxDist;

function PostRender(Canvas C)
{
    local DorianMonsterLabelInv Inv;
    local vector CamLoc, D, ScreenPos;
    local rotator CamRot;
    local float Dist, Scale, XL, YL;
    local Font SavedFont, LabelFont;

    if(ViewportOwner == None || ViewportOwner.Actor == None || ViewportOwner.Actor.Level == None)
        return;

    SavedFont = C.Font;
    LabelFont = class'UT2MidGameFont'.static.GetMidGameFont(int(C.ClipX));
    if(LabelFont == None)
        LabelFont = C.TinyFont;

    C.GetCameraLocation(CamLoc, CamRot);

    foreach ViewportOwner.Actor.Level.DynamicActors(class'DorianMonsterLabelInv', Inv)
    {
        if(Inv.MyMonster == None || Inv.MyMonster.Health <= 0 || Inv.ClassLabel == "")
            continue;

        D = Inv.MyMonster.Location - CamLoc;
        Dist = VSize(D);
        if(Dist > MaxDist || (D dot vector(CamRot)) < 0)
            continue;

        //Labels only show when the monster is in line of sight (world geometry only)
        if(!ViewportOwner.Actor.FastTrace(Inv.MyMonster.Location, CamLoc))
            continue;

        ScreenPos = C.WorldToScreen(Inv.MyMonster.Location + vect(0, 0, 1) * Inv.MyMonster.CollisionHeight);
        Scale = FClamp(1.0 - 0.35 * Dist / MaxDist, 0.7, 1.0);

        C.Font = LabelFont;
        C.FontScaleX = Scale;
        C.FontScaleY = Scale;
        C.DrawColor = LabelColor;
        C.StrLen(Inv.ClassLabel, XL, YL);
        C.SetPos(ScreenPos.X - 0.5 * XL, ScreenPos.Y - YL);
        C.DrawText(Inv.ClassLabel);
        C.FontScaleX = 1.0;
        C.FontScaleY = 1.0;
        C.Font = SavedFont;
    }
}

defaultproperties
{
    LabelColor=(R=200,G=220,B=255,A=255)
    MaxDist=3000.0
    bVisible=True
}
