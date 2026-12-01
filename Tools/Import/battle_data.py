"""Import the AVM1 monster table, pickup messages and combat art from FFDec exports.

Usage: python Tools/Import/battle_data.py --scripts build/flash/scripts
The scripts must be exported with FFDec -charset Big5. Generated Lua is owned by Ludork.
"""
import argparse
import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
FIELDS = {
    "hp": "MAXHP", "at": "ATK", "df": "DEF", "miss": "MISS", "heavy": "CRIT",
    "times": "HITS", "pri": "POISON", "cheap": "WEAKEN", "gold": "GOLD",
    "exp": "EXP", "attype": "ATTACK_STYLE",
}
PICKUP_SPRITES = {
    **dict(zip(range(56, 59), (138, 141, 144))),
    **dict(zip(range(59, 75), range(599, 645, 3))),
    75: 147, **dict(zip(range(76, 82), range(647, 663, 3))),
    82: 667, 83: 670, 84: 673, 85: 676, 86: 679, 87: 682, 88: 685,
}
def write_json(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def source_frame(scripts, sprite, frame):
    return (scripts / f"DefineSprite_{sprite}" / f"frame_{frame}" / "DoAction.as").read_text()


def import_specials(locale):
    path = ROOT / "Data/General/Special.json"
    catalog = json.loads(path.read_text())
    members = catalog["members"]

    # The original has one poison/weakness state and an armour rule specific to the iron monster.
    # Keep Ludork's short names and icons, with descriptions matching these rules.
    descriptions = {
        "Poisoning": "物理攻击未被闪避时，若勇者状态正常，掷数（1～99）不超过 {value} 即会中毒。中毒后每走一格失去 5 点体力。",
        "Weaken": "物理攻击未被闪避时，若勇者状态正常，掷数（1～99）不超过 {value} 即会衰弱。胜利后攻击、防御和敏捷减半，半点进位。",
        "Hard": "实战防御不低于勇者攻击，手册所列防御不低于勇者防御。勇者之证的额外伤害对它无效。",
    }
    for member, description in descriptions.items():
        key = "TOWER_SPECIAL_" + member.upper() + "_DESC"
        members[member]["desc"] = "{" + key + "}"
        locale[key] = description

    additions = {
        "KillingSword": ("必杀剑", "普通攻击命中后，在 0～99 中抽取整数，不高于 {value} 时本次伤害翻倍。"),
        "TimingBattle": ("特殊战斗", "攻击栏显示勇者攻击加 {value}。两框重合时确认可反击，使敌人体力减 1。错过时机损失 {value} 点体力。"),
        "CharmWeakness": ("惧护符", "持有魔法护符时，敌人防御减少勇者防御的三分之一，四舍五入，最低为 0。"),
        "CounterImmune": ("免反", "最高级霸者之证触发反击时，双方体力均不变。"),
        "ArmorBreakImmune": ("抗破甲", "最高级霸者之证攻击时触发的削防效果对它无效。"),
    }
    for member, (name, description) in additions.items():
        key = "TOWER_SPECIAL_" + member.upper()
        locale[key] = name
        locale[key + "_DESC"] = description
        members[member] = {"name": "{" + key + "}", "desc": "{" + key + "_DESC}", "icon": ""}
    write_json(path, catalog)


def import_data(scripts):
    locale = {}
    import_specials(locale)
    src = source_frame(scripts, 1408, 1)
    names = dict((int(i), name) for i, name in re.findall(r'monstername\[(\d+)\] = "([^"]+)";', src))
    values = {(field, int(i)): int(v) for field, i, v in re.findall(r'monster(\w+)\[(\d+)\] = (-?\d+);', src)}
    assert len(names) == 48 and len(values) == 48 * len(FIELDS)
    path = ROOT / "Data/General/Enemy.json"
    enemies = json.loads(path.read_text())
    enemies["params"]["name"]["defaultValue"] = ""
    enemies["params"]["desc"]["defaultValue"] = ""
    for key in ("HITS", "POISON", "WEAKEN"):
        enemies["params"].pop(key, None)
    for key in ["MISS", "CRIT", "ATTACK_STYLE"]:
        enemies["params"][key] = {"type": "int", "defaultValue": 0}
    enemies["params"]["TIMING_HITS"] = {
        "type": "int", "defaultValue": 1,
        "comment": "Hit count in the original handbook's timing-battle estimate."
    }
    members = {}
    magic = {4, 5, 6, 7, 8, 24, 38, 39}
    for i, name in sorted(names.items()):
        key = f"Monster{i:02}"
        label = f"TOWER_MONSTER_{i:02}"
        locale[label] = name
        a = {key: values[field, i] for field, key in FIELDS.items()}
        specials = {}
        if 29 <= i <= 31:
            specials["KillingSword"] = ""
        if i == 31:
            specials["Compete"] = ""
        if i == 20:
            specials["Hard"] = ""
        if i in (36, 37):
            specials["TimingBattle"] = 250 if i == 36 else 400
        if i in (2, 41, 42):
            specials["CounterImmune"] = ""
        if i in (37, 42):
            specials["ArmorBreakImmune"] = ""
        if i in magic and i != 24:
            specials["CharmWeakness"] = ""
        if a["HITS"] > 1 and i not in (36, 37):
            specials["MultiHit"] = a["HITS"]
        if i in magic:
            specials["Magic"] = ""
        if a["POISON"] > 0 and i not in magic:
            specials["Poisoning"] = a["POISON"]
        if a["WEAKEN"] > 0:
            specials["Weaken"] = a["WEAKEN"]
        if i in (22, 23):
            specials["Reborn"] = f"Data.Blueprints.Tower.Monsters.BP_Monster{i - 1:02}"
        desc = "NONE"
        for match, key_name in [
            (a["POISON"] > 0, "POISON"), (a["WEAKEN"] > 0, "WEAK"),
            (i in magic, "MAGIC"), (i in (9, 10, 44, 45), "MULTI"),
            (29 <= i <= 31, "KILL"), (i in (22, 23), "REBORN"),
            (i == 20, "STEEL"), (i in (36, 37), "SPECIAL"),
        ]:
            if match:
                desc = key_name
        a["TIMING_HITS"] = a["HITS"] if i in (36, 37) else 1
        for field in ("HITS", "POISON", "WEAKEN"):
            del a[field]
        summary = "" if desc == "NONE" and specials else "{TOWER_DESC_" + desc + "}"
        members[key] = dict(name="{" + label + "}", desc=summary,
                            **a, drops={}, special=specials, ANIMATION_KEY="")
    enemies["members"] = members
    write_json(path, enemies)
    player_path = ROOT / "Data/General/Player.json"
    player = json.loads(player_path.read_text())
    initial = {"MISS": 2, "CRIT": 5, "HITS": 1, "STATUS": 0, "ATTACK_STYLE": 2,
               "NEAR_AT": 0, "NEAR_DF": 30, "BRAVE": 0, "KING": 0, "INTTER": 0,
               "BETTER_DF": 0, "LIFE": 0, "LOST_AT": 0, "LOST_DF": 0, "LOST_MISS": 0}
    for key, value in initial.items():
        player["params"][key] = {"type": "float" if key in {"BRAVE", "KING", "INTTER"} else "int", "defaultValue": value}
    player["members"]["Bravor"].update(initial, HP=1000, ATK=10, DEF=10, LEVEL=1, GOLD=0, EXP=0)
    write_json(player_path, player)
    for tile, sprite in PICKUP_SPRITES.items():
        action = source_frame(scripts, sprite, 9 if sprite == 667 else 2)
        message = re.search(r'_root.getitem.itemname = "(.+?)";', action).group(1)
        locale[f"TOWER_PICKUP_{tile}"] = message
    descriptions = re.findall(r'\.special = "([^"]+)";', source_frame(scripts, 1408, 231))
    for name, value in zip(("POISON", "WEAK", "NONE", "MAGIC", "MULTI", "KILL", "REBORN", "STEEL", "SPECIAL"), descriptions, strict=True):
        locale["TOWER_DESC_" + name] = value
    locale.update(BATTLE_HP="體力", BATTLE_ATK="攻擊力", BATTLE_DEF="防禦力", BATTLE_MISS="敏捷",
                  BATTLE_HERO="勇者", BATTLE_RETREAT="撤退(Q)", BATTLE_VS="VS", BATTLE_CONFIRM="-Enter-",
                  BATTLE_VICTORY="勝利!!", BATTLE_EXP="經驗值:", BATTLE_GOLD="金幣:", BATTLE_TIMING="-SpaceBar-",
                  BATTLE_INFINITY="Infinity", BATTLE_NAN="NaN", BATTLE_MISSED="MISS!!",
                  BATTLE_ENERGY="收集的能量,HP回復{value}")
    for prop in ("HP", "ATK", "DEF", "MISS"):
        key = "BATTLE_" + prop
        label = locale.pop(key)
        locale[key + "_LEFT"] = label + ":"
        locale[key + "_RIGHT"] = ":" + label
    write_json(ROOT / "Tools/Locale/combat.json", locale)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--scripts", type=Path, required=True)
    args = parser.parse_args()
    import_data(args.scripts)
