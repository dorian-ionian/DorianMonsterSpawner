//=============================================================================
// DorianMonsterSpawner
//
// Spawns monsters from MonsterTable at random path nodes. Every SpawnDelay
// seconds one monster is spawned, until MaxMonsters are alive. Chance is a
// relative weight: a monster with Chance 4 is picked four times as often as
// one with Chance 1. Entries with Chance 0 or no class are never spawned.
//
// Config: System\DorianMonsterSpawner.ini  [DorianMonsterSpawner.DorianMonsterSpawner]
//=============================================================================
class DorianMonsterSpawner extends Mutator
    config(DorianMonsterSpawner);

struct MonsterEntry
{
    var string MonsterName;
    var class<Pawn> MonsterClass;
    var int Chance;
};

var config float SpawnDelay;                // seconds between spawns, 0 disables
var config int MaxMonsters;                 // maximum monsters alive at once
var config array<MonsterEntry> MonsterTable;
var config bool bShowMonsterClass;          // draws each monster's package.class name above it

var array<PathNode> PathNodes;
var array<Pawn> Spawned;

//-----------------------------------------------------------------------------
event PostBeginPlay()
{
    local NavigationPoint N;
    local int i;

    Super.PostBeginPlay();

    for (i = 0; i < MonsterTable.Length; i++)
        if (MonsterTable[i].MonsterClass == None)
            Log("MonsterTable entry " $ MonsterTable[i].MonsterName $ " has no class (check the package is in ServerPackages)", 'DorianMonsterSpawner');

    for (N = Level.NavigationPointList; N != None; N = N.NextNavigationPoint)
        if (PathNode(N) != None && !N.IsA('FlyingPathNode'))
            PathNodes[PathNodes.Length] = PathNode(N);

    if (PathNodes.Length == 0)
    {
        Log("No path nodes found, monster spawning disabled", 'DorianMonsterSpawner');
        return;
    }

    if (SpawnDelay > 0 && MaxMonsters > 0)
        SetTimer(SpawnDelay, true);
}

//-----------------------------------------------------------------------------
event Timer()
{
    local int i;

    for (i = Spawned.Length - 1; i >= 0; i--)
        if (Spawned[i] == None || Spawned[i].Health <= 0)
            Spawned.Remove(i, 1);

    if (Spawned.Length < MaxMonsters)
        SpawnRandomMonster();
}

//-----------------------------------------------------------------------------
function class<Pawn> PickMonsterClass()
{
    local int i, Total, Roll;

    for (i = 0; i < MonsterTable.Length; i++)
        if (MonsterTable[i].MonsterClass != None && MonsterTable[i].Chance > 0)
            Total += MonsterTable[i].Chance;

    if (Total <= 0)
        return None;

    Roll = Rand(Total);
    for (i = 0; i < MonsterTable.Length; i++)
    {
        if (MonsterTable[i].MonsterClass == None || MonsterTable[i].Chance <= 0)
            continue;

        Roll -= MonsterTable[i].Chance;
        if (Roll < 0)
            return MonsterTable[i].MonsterClass;
    }
    return None;
}

//-----------------------------------------------------------------------------
function SpawnRandomMonster()
{
    local class<Pawn> C;
    local Pawn P;
    local PathNode Node;
    local int i;

    C = PickMonsterClass();
    if (C == None)
        return;

    for (i = 0; i < 5 && P == None; i++)
    {
        Node = PathNodes[Rand(PathNodes.Length)];
        P = Spawn(C,,, Node.Location);
    }

    if (P != None)
    {
        Spawned[Spawned.Length] = P;
        if (bShowMonsterClass)
            AddClassLabel(P);
    }
}

//-----------------------------------------------------------------------------
function AddClassLabel(Pawn P)
{
    local DorianMonsterLabelInv Label;

    Label = Spawn(class'DorianMonsterLabelInv');
    Label.MyMonster = P;
    Label.ClassLabel = string(P.Class);
    Label.GiveTo(P);
}

defaultproperties
{
    GroupName="DorianMonsterSpawner"
    FriendlyName="Dorian Monster Spawner"
    Description="Spawns monsters from a configurable weighted table at random path nodes."
    SpawnDelay=10.0
    MaxMonsters=10
    bShowMonsterClass=True
    bAddToServerPackages=True
}
