extends RefCounted
## Menilai papan 3x3: 8 garis (3 baris, 3 kolom, 2 diagonal).
## Wildcard cocok dengan apa pun; void tidak pernah cocok.

const LINES: Array = [
	[0, 1, 2], [3, 4, 5], [6, 7, 8],  # baris
	[0, 3, 6], [1, 4, 7], [2, 5, 8],  # kolom
	[0, 4, 8], [2, 4, 6],             # diagonal
]

static func evaluate(board: Array) -> Dictionary:
	if board.size() < 9:
		return {"lines": [], "line_count": 0, "jackpot": false}
	var lines: Array = []
	for line in LINES:
		var a = board[line[0]]
		var b = board[line[1]]
		var c = board[line[2]]
		var symbol_id := _match_id(a, b, c)
		if symbol_id != "":
			lines.append({"kind": _match_kind(a, b, c), "cells": line.duplicate(), "symbol_id": symbol_id})
	var all_wild := true
	for cell in board:
		if cell.kind != "wild":
			all_wild = false
			break
	return {"lines": lines, "line_count": lines.size(), "jackpot": all_wild or lines.size() >= 3}

static func _match_id(a, b, c) -> String:
	for s in [a, b, c]:
		if s.kind == "void":
			return ""
	var base := ""
	for s in [a, b, c]:
		if s.kind == "wild":
			continue
		if base == "":
			base = s.id
		elif s.id != base:
			return ""
	return base if base != "" else "gate_wild"

static func _match_kind(a, b, c) -> String:
	for s in [a, b, c]:
		if s.kind != "wild":
			return s.kind
	return "wild"
