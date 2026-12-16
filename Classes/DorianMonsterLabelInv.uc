//=============================================================================
// DorianMonsterLabelInv - attached to each monster spawned by DorianMonsterSpawner
// when bShowMonsterClass is enabled. Replicates the monster's package.class
// name to clients, which draw it above the monster (Interaction_DorianMonsterLabel).
// The client adds that interaction itself, so no client setup is needed on the server.
//=============================================================================
class DorianMonsterLabelInv extends Inventory;

var Pawn MyMonster;
var string ClassLabel;

replication
{
    reliable if(Role == ROLE_Authority)
        MyMonster, ClassLabel;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(1.0, true);
}

simulated function Timer()
{
    if(Level.NetMode != NM_DedicatedServer)
        RegisterInteraction();

    if(Role == ROLE_Authority && (MyMonster == None || MyMonster.Health <= 0 || MyMonster.bDeleteMe))
        Destroy();
}

//Adds the label interaction to the local player once. Runs on clients and
//listen servers only, since a dedicated server has no viewport.
simulated function RegisterInteraction()
{
    local PlayerController PC;
    local int i;

    PC = Level.GetLocalPlayerController();
    if(PC == None || PC.Player == None || PC.Player.InteractionMaster == None)
        return;

    for(i = 0; i < PC.Player.LocalInteractions.Length; i++)
        if(PC.Player.LocalInteractions[i].IsA('Interaction_DorianMonsterLabel'))
            return;

    PC.Player.InteractionMaster.AddInteraction(string(class'Interaction_DorianMonsterLabel'), PC.Player);
}

defaultproperties
{
    ItemName="DorianMonsterLabel"
    bOnlyRelevantToOwner=False
    bAlwaysRelevant=True
}
