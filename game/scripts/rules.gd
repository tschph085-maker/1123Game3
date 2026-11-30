extends RefCounted
# Pure, deterministic rules. All currency values are integer teaching dollars.
const INITIAL = 500
const BUDGET_KEYS = ["need", "want", "save", "emergency"]
const BADGES = ["陀螺", "豆干", "收銀機", "守護傘"]
static func budget_checks(b: Dictionary) -> Array:
	var values_ok = true
	var total = 0
	for key in BUDGET_KEYS:
		var n = b.get(key, -1)
		if not (n is int or n is float) or n < 0 or n > INITIAL or int(n) != n or int(n) % 10 != 0:
			values_ok = false
		else:
			total += int(n)
	return [values_ok and total == INITIAL, values_ok and int(b.get("need", 0)) >= 180, values_ok and int(b.get("save", 0)) >= 50, values_ok and int(b.get("emergency", 0)) >= 40, values_ok]
static func valid_budget(b: Dictionary) -> bool:
	return not budget_checks(b).has(false)
static func can_buy(b: Dictionary, category: String, price: int) -> bool:
	return category in ["need", "want"] and price >= 0 and int(b.get(category, 0)) >= price
static func spend(b: Dictionary, category: String, price: int) -> Dictionary:
	var result = b.duplicate()
	if can_buy(b, category, price): result[category] = int(result[category]) - price
	return result
static func classify_points(first_correct: bool) -> int:
	return 2 if first_correct else 0
static func decision_points(first_correct: bool) -> int:
	return 3 if first_correct else 0
static func checkout_points(total_ok: bool, change_ok: bool, advice_ok: bool) -> int:
	return int(total_ok) + int(change_ok) + 2 * int(advice_ok)
static func clamp_score(n: int) -> int:
	return clampi(n, 0, 25)
static func sum_scores(scores: Array) -> int:
	var result = 0
	for n in scores: result += clamp_score(int(n))
	return result
static func progress(completed: int) -> int:
	return clampi(completed, 0, 4) * 25
