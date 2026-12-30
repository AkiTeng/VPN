"""读取 VPN 项目资料，或在本地追加一条已整理的开发记录。"""

import argparse
import re
from datetime import date
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GUIDES = ("PRODUCT.md", "DESIGN.md", "DECISIONS.md")
PROGRESS = ROOT / "PROGRESS.md"


def read():
    for name in GUIDES:
        print((ROOT / name).read_text(encoding="utf-8").rstrip(), end="\n\n")
    history = PROGRESS.read_text(encoding="utf-8")
    intro, *entries = re.split(r"(?m)(?=^## )", history)
    print(intro + "".join(entries[-5:]), end="")


def field(value):
    value = value.strip()
    if not value or len(value.splitlines()) != 1:
        raise argparse.ArgumentTypeError("请填写一行非空的公开摘要")
    return value


def record(title, result, checks, next_step):
    entry = (
        f"## {date.today().isoformat()} · {title}\n\n"
        f"- 结果：{result}\n"
        f"- 验证：{checks}\n"
        f"- 下一步：{next_step}\n"
    )
    history = PROGRESS.read_text(encoding="utf-8")
    if history.rstrip().endswith(entry.rstrip()):
        print("最新记录已包含相同内容，未重复写入。")
        return
    gap = "" if history.endswith("\n\n") else "\n"
    if history and not history.endswith("\n"):
        gap = "\n\n"
    with PROGRESS.open("a", encoding="utf-8") as stream:
        stream.write(gap + entry)
    print("已追加到 PROGRESS.md，尚未提交。")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("read", help="输出项目资料和最近五条进度")
    add = commands.add_parser("record", help="追加一条公开交接记录")
    add.add_argument("title", type=field, metavar="标题")
    add.add_argument("result", type=field, metavar="结果")
    add.add_argument("checks", type=field, metavar="验证")
    add.add_argument("next_step", type=field, metavar="下一步")
    args = parser.parse_args()
    if args.command == "read":
        read()
    else:
        record(args.title, args.result, args.checks, args.next_step)
