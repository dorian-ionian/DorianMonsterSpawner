# DorianMonsterSpawner

UT2004 mutator that spawns monsters from a weighted table at random path nodes.

## Config

`System\DorianMonsterSpawner.ini`, section `[DorianMonsterSpawner.DorianMonsterSpawner]`:

- `SpawnDelay`: seconds between spawns (0 disables spawning)
- `MaxMonsters`: maximum monsters alive at once
- `MonsterTable`: one line per monster
- `bShowMonsterClass`: when True (default), draws each spawned monster's full `package.classname` above its head

```
MonsterTable=(MonsterName="SkaarjPupae",MonsterClass=class'SkaarjPupae',Chance=1)
```

`Chance` is an integer relative weight. A monster with `Chance=4` is picked four times as often as one with `Chance=1`. Entries with `Chance=0` or with a class that fails to load are skipped (a log line names them).

The monster packages must be in `ServerPackages`.
