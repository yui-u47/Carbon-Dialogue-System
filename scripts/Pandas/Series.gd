class_name Series
extends RefCounted

var values: Array = []
var index: Array = []
var name: String = ""

var size: int:
	get: return values.size()

var empty: bool:
	get: return values.is_empty()

var shape: Array[int]:
	get: return [values.size()]

var dtype: String:
	get:
		for v in values:
			if v != null:
				return type_string(typeof(v))
		return "Nil"


func _init(p_values: Array = [], p_index: Array = [], p_name: String = "") -> void:
	values = p_values.duplicate()
	name = p_name
	if p_index.is_empty():
		index = range(values.size())
	else:
		assert(p_index.size() == values.size(), "Series index length must match values length.")
		index = p_index.duplicate()


# --- Indexing ---

func at(label: Variant) -> Variant:
	var pos: int = index.find(label)
	assert(pos != -1, "Index label not found: %s" % str(label))
	return values[pos]


func iat(pos: int) -> Variant:
	return values[pos]


func head(n: int = 5) -> Series:
	var count: int = mini(n, size)
	return Series.new(values.slice(0, count), index.slice(0, count), name)


func tail(n: int = 5) -> Series:
	var start: int = maxi(0, size - n)
	return Series.new(values.slice(start, size), index.slice(start, size), name)


# --- Missing Data & Filtering ---

func isnull() -> Series:
	var mask: Array = []
	for v in values:
		mask.append(v == null)
	return Series.new(mask, index, name)


func dropna() -> Series:
	var new_vals: Array = []
	var new_idx: Array = []
	for i in range(size):
		if values[i] != null:
			new_vals.append(values[i])
			new_idx.append(index[i])
	return Series.new(new_vals, new_idx, name)


func fillna(fill_value: Variant) -> Series:
	var new_vals: Array = []
	for v in values:
		new_vals.append(fill_value if v == null else v)
	return Series.new(new_vals, index, name)


func filter(predicate: Callable) -> Series:
	var new_vals: Array = []
	var new_idx: Array = []
	for i in range(size):
		if predicate.call(values[i]):
			new_vals.append(values[i])
			new_idx.append(index[i])
	return Series.new(new_vals, new_idx, name)


func apply(fn: Callable) -> Series:
	var new_vals: Array = []
	for v in values:
		new_vals.append(fn.call(v))
	return Series.new(new_vals, index, name)


# --- Aggregations & Uniques ---

func sum() -> float:
	var total: float = 0.0
	for v in values:
		if v is int or v is float:
			total += float(v)
	return total


func mean() -> float:
	var total: float = 0.0
	var count: int = 0
	for v in values:
		if v is int or v is float:
			total += float(v)
			count += 1
	return total / float(count) if count > 0 else NAN


func min_val() -> Variant:
	var best: Variant = null
	for v in values:
		if v != null and (best == null or v < best):
			best = v
	return best


func max_val() -> Variant:
	var best: Variant = null
	for v in values:
		if v != null and (best == null or v > best):
			best = v
	return best


func unique() -> Array:
	var seen: Dictionary = {}
	var result: Array = []
	for v in values:
		if not seen.has(v):
			seen[v] = true
			result.append(v)
	return result


func value_counts() -> Dictionary:
	var counts: Dictionary = {}
	for v in values:
		counts[v] = counts.get(v, 0) + 1
	return counts


# --- Element-wise Math (Scalar or Series) ---

func add(other: Variant) -> Series:
	return _binary_op(other, func(a, b): return a + b)

func sub(other: Variant) -> Series:
	return _binary_op(other, func(a, b): return a - b)

func mul(other: Variant) -> Series:
	return _binary_op(other, func(a, b): return a * b)

func div(other: Variant) -> Series:
	return _binary_op(other, func(a, b): return float(a) / float(b) if b != 0 else NAN)


func _binary_op(other: Variant, op: Callable) -> Series:
	var out: Array = []
	if other is Series:
		assert(other.size == size, "Series lengths must match.")
		for i in range(size):
			var a = values[i]
			var b = other.values[i]
			out.append(null if (a == null or b == null) else op.call(a, b))
	else:
		for a in values:
			out.append(null if (a == null or other == null) else op.call(a, other))
	return Series.new(out, index, name)


func _to_string() -> String:
	var lines: PackedStringArray = []
	for i in range(size):
		lines.append("%s\t%s" % [str(index[i]), str(values[i])])
	if not name.is_empty():
		lines.append("Name: %s, dtype: %s" % [name, dtype])
	else:
		lines.append("dtype: %s" % dtype)
	return "\n".join(lines)

func set_at(label: Variant, val: Variant) -> void:
	var pos: int = index.find(label)
	if pos != -1:
		values[pos] = val
	else:
		index.append(label)
		values.append(val)
