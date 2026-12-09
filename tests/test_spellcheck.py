"""Editorial rules that can alter published prose."""

from __future__ import annotations

from conftest import load_repo_module

spellcheck = load_repo_module("scripts/check-spelling.py")


def amount_fix(text: str) -> str:
    changes: list = []
    text = spellcheck.apply_zh_fixes(text, fix=True, changes=changes)
    text = spellcheck.apply_currency_zh(text, fix=True, changes=changes)
    text = spellcheck.apply_cjk_latin_spacing(text, fix=True, changes=changes)
    text = spellcheck.apply_zh_fixes_after_spacing(text, fix=True, changes=changes)
    return spellcheck.apply_chinese_amount_format(text, fix=True, changes=changes)


def emphasis_fix(text: str) -> str:
    return spellcheck.apply_emphasis_hygiene(text, fix=True, changes=[], flags=[])


def test_amounts_are_spaced_without_breaking_colloquial_amounts():
    assert "22.5 萬澳幣" in amount_fix("22.5萬澳幣")
    assert "約 450 萬台幣" in amount_fix("約450萬台幣")
    assert "澳幣六萬五" in amount_fix("澳幣 6 萬 5")


def test_bold_amounts_and_english_are_unwrapped():
    assert emphasis_fix("一間 **house** 的頭期款") == "一間 house 的頭期款"
    assert emphasis_fix("**20% 的頭期款**") == "20% 的頭期款"


def test_rhetorical_bold_becomes_chinese_quotes():
    assert emphasis_fix("而是：**要怎麼存出二十幾萬澳幣現金？**") == "而是：「要怎麼存出二十幾萬澳幣現金？」"


def test_bold_list_labels_followed_by_full_width_colon_are_preserved():
    original = "1. **有收據不代表就會全額獲賠**：仍可能扣除折舊。"
    assert emphasis_fix(original) == original


def test_exchange_rate_note_bold_survives_spellcheck_fix(tmp_path):
    post = tmp_path / "index.md"
    note = "{{< exchange-note >}}\n本文以 **1 澳幣≈22 台幣** 粗略換算。\n{{< /exchange-note >}}"
    post.write_text(note + "\n\n一間 **house**。\n", encoding="utf-8")
    spellcheck.process_file(post, fix=True)
    content = post.read_text(encoding="utf-8")
    assert note in content
    assert "**house**" not in content


def test_chinese_punctuation_is_full_width_without_touching_english():
    fix = lambda s: spellcheck.apply_zh_punctuation(s, fix=True, changes=[])  # noqa: E731
    assert fix("真的嗎? 好棒!!! 然後, 我說: 「好」") == "真的嗎？好棒！！！然後，我說：「好」"
    assert fix("一起玩 Kahoot! 吧") == "一起玩 Kahoot! 吧"
    assert fix("What did we (Mr. M & D) do well? Not bad, right?") == "What did we (Mr. M & D) do well? Not bad, right?"
    assert fix("時間是 4:45，網址 https://x.com") == "時間是 4:45，網址 https://x.com"
    assert fix("好吃~ OK~ 換你了，0.5~1 小時😆~") == "好吃～OK～換你了，0.5～1 小時😆～"
    assert fix("(EC~ Good luck)") == "(EC~ Good luck)"


def test_parentheses_are_half_width_and_spaced_outside_except_next_to_chinese_punctuation():
    style = spellcheck.style_parentheses
    assert style("就讀 Bootcamp（六個月）了") == "就讀 Bootcamp (六個月) 了"
    assert style("我的位子（嗚嗚～）。") == "我的位子 (嗚嗚～)。"
    assert style("「加油！（You are so close!）」") == "「加油！(You are so close!)」"
    assert style("看了😂(笑)XD") == "看了😂(笑)XD"
    assert style("工程師( SDE )的") == "工程師 (SDE) 的"
