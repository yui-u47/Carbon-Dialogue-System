class_name DataFrame
extends RefCounted

var columns: Array[String] = []
var index: Array = []
var _data: Dictionary = {} # String -> Array

var shape: Array[int]:
	get: return [index.size(), columns.size()]

var size: int:
	get: return index.size() * columns.size()

var empty: bool:
	get: return index.is_empty() or columns.is_empty()

var dtypes: Dictionary:
	get:
		var types: Dictionary = {}
		for c in columns:
			types[c] = col(c).dtype
		return types

var values: Array[Array]:
	get:
		var rows: Array[Array] = []
		for r in range(index.size()):
			var row_arr: Array = []
			for c in columns:
				row_arr.append(_data[c][r])
			rows.append(row_arr)
		return rows


func _init(data: Variant = {}, p_columns: Array[String] = [], p_index: Array = []) -> void:
	if data is Dictionary and not data.is_empty():
		if p_columns.is_empty():
			columns.assign(data.keys())
		else:
			columns = p_columns.duplicate()

		var row_count: int = data[columns[0]].size()
		for c in columns:
			assert(data.has(c), "Missing column: %s" % c)
			assert(data[c].size() == row_count, "Column '%s' length mismatch." % c)
			_data[c] = data[c].duplicate()

		index = range(row_count) if p_index.is_empty() else p_index.duplicate()

	elif data is Array and not data.is_empty():
		# Construct from Array[Dictionary] (records)
		if p_columns.is_empty():
			columns.assign(data[0].keys())
		else:
			columns = p_columns.duplicate()

		for c in columns:
			_data[c] = []
		for record in data:
			for c in columns:
				_data[c].append(record.get(c, null))

		index = range(data.size()) if p_index.is_empty() else p_index.duplicate()


# --- CSV I/O ---

static func read_csv(path: String, delimiter: String = ",", has_header: bool = true) -> DataFrame:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("DataFrame.read_csv failed to open '%s': %s" % [path, error_string(FileAccess.get_open_error())])
		return DataFrame.new()

	var cols: Array[String] = []
	var col_arrays: Dictionary = {}
	var row_count: int = 0
	var first_line: bool = true

	while file.get_position() < file.get_length():
		var raw_line: PackedStringArray = file.get_csv_line(delimiter)
		if raw_line.size() == 1 and raw_line[0].is_empty():
			continue

		if first_line:
			first_line = false
			if has_header:
				for h in raw_line:
					var col_name: String = h.strip_edges()
					cols.append(col_name)
					col_arrays[col_name] = []
				continue
			else:
				for i in range(raw_line.size()):
					var col_name := "col_%d" % i
					cols.append(col_name)
					col_arrays[col_name] = []

		for i in range(cols.size()):
			var raw_cell: String = raw_line[i] if i < raw_line.size() else ""
			col_arrays[cols[i]].append(_parse_cell(raw_cell))
		row_count += 1

	return DataFrame.new(col_arrays, cols, range(row_count))


func to_csv(path: String, delimiter: String = ",", include_header: bool = true) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	if include_header:
		file.store_csv_line(PackedStringArray(columns), delimiter)

	for r in range(index.size()):
		var row_strings := PackedStringArray()
		for c in columns:
			var val: Variant = _data[c][r]
			row_strings.append("" if val == null else str(val))
		file.store_csv_line(row_strings, delimiter)

	return OK


static func _parse_cell(raw: String) -> Variant:
	var s: String = raw.strip_edges()
	if s.is_empty() or s.to_lower() in ["null", "nan", "none", "na"]:
		return null
	if s.is_valid_int():
		return s.to_int()
	if s.is_valid_float():
		return s.to_float()
	var lower: String = s.to_lower()
	if lower == "true":
		return true
	if lower == "false":
		return false
	return s


# --- Selection & Mutation ---

func col(col_name: String) -> Series:
	assert(_data.has(col_name), "Column not found: %s" % col_name)
	return Series.new(_data[col_name], index, col_name)


func cols(col_names: Array[String]) -> DataFrame:
	var subset: Dictionary = {}
	for c in col_names:
		assert(_data.has(c), "Column not found: %s" % c)
		subset[c] = _data[c]
	return DataFrame.new(subset, col_names, index)


func set_col(col_name: String, val: Variant) -> void:
	var row_count: int = index.size()
	var arr: Array = []

	if val is Series:
		assert(val.size == row_count, "Series length must match DataFrame row count.")
		arr = val.values.duplicate()
	elif val is Array:
		assert(val.size() == row_count, "Array length must match DataFrame row count.")
		arr = val.duplicate()
	else:
		arr.resize(row_count)
		arr.fill(val)

	if not _data.has(col_name):
		columns.append(col_name)
	_data[col_name] = arr


func drop(labels: Array, axis: int = 1) -> DataFrame:
	if axis == 1:
		var kept_cols: Array[String] = []
		for c in columns:
			if not labels.has(c):
				kept_cols.append(c)
		return cols(kept_cols)
	else:
		var keep_positions: Array[int] = []
		for i in range(index.size()):
			if not labels.has(index[i]):
				keep_positions.append(i)
		return _slice_rows(keep_positions)


func loc(label: Variant) -> Series:
	var pos: int = index.find(label)
	assert(pos != -1, "Index label not found: %s" % str(label))
	return iloc(pos)


func iloc(row_pos: int) -> Series:
	var row_vals: Array = []
	for c in columns:
		row_vals.append(_data[c][row_pos])
	return Series.new(row_vals, columns, str(index[row_pos]))


func head(n: int = 5) -> DataFrame:
	var count: int = mini(n, index.size())
	var positions: Array[int] = []
	positions.assign(range(count))
	return _slice_rows(positions)


func tail(n: int = 5) -> DataFrame:
	var start: int = maxi(0, index.size() - n)
	var positions: Array[int] = []
	positions.assign(range(start, index.size()))
	return _slice_rows(positions)


# --- Filtering, Sorting & Cleaning ---

func query(predicate: Callable) -> DataFrame:
	var matching_positions: Array[int] = []
	for r in range(index.size()):
		var row_dict: Dictionary = {}
		for c in columns:
			row_dict[c] = _data[c][r]
		if predicate.call(row_dict):
			matching_positions.append(r)
	return _slice_rows(matching_positions)


func sort_values(by: String, ascending: bool = true) -> DataFrame:
	assert(_data.has(by), "Column not found: %s" % by)
	var order: Array[int] = []
	order.assign(range(index.size()))
	var sort_col: Array = _data[by]

	order.sort_custom(func(a: int, b: int) -> bool:
		var va: Variant = sort_col[a]
		var vb: Variant = sort_col[b]
		if va == null and vb == null:
			return false
		if va == null:
			return false
		if vb == null:
			return true
		return va < vb if ascending else va > vb
	)
	return _slice_rows(order)


func dropna(subset: Array[String] = []) -> DataFrame:
	var check_cols: Array[String] = columns if subset.is_empty() else subset
	var valid_positions: Array[int] = []

	for r in range(index.size()):
		var has_null := false
		for c in check_cols:
			if _data[c][r] == null:
				has_null = true
				break
		if not has_null:
			valid_positions.append(r)

	return _slice_rows(valid_positions)


func fillna(fill_value: Variant) -> DataFrame:
	var new_data: Dictionary = {}
	for c in columns:
		new_data[c] = col(c).fillna(fill_value).values
	return DataFrame.new(new_data, columns, index)


func rename(mapper: Dictionary) -> DataFrame:
	var new_cols: Array[String] = []
	var new_data: Dictionary = {}
	for c in columns:
		var target: String = mapper.get(c, c)
		new_cols.append(target)
		new_data[target] = _data[c]
	return DataFrame.new(new_data, new_cols, index)


func groupby(by: String) -> Dictionary:
	assert(_data.has(by), "Column not found: %s" % by)
	var groups: Dictionary = {} # Variant -> Array[int]
	var key_col: Array = _data[by]

	for r in range(index.size()):
		var key: Variant = key_col[r]
		if not groups.has(key):
			var pos_list: Array[int] = []
			groups[key] = pos_list
		groups[key].append(r)

	var result: Dictionary = {} # Variant -> DataFrame
	for key in groups:
		result[key] = _slice_rows(groups[key])
	return result


func describe() -> DataFrame:
	var numeric_cols: Array[String] = []
	for c in columns:
		var dt: String = col(c).dtype
		if dt == "int" or dt == "float":
			numeric_cols.append(c)

	var stats_index: Array = ["count", "mean", "min", "max"]
	var stats_data: Dictionary = {}
	for c in numeric_cols:
		var clean_s: Series = col(c).dropna()
		stats_data[c] = [clean_s.size, clean_s.mean(), clean_s.min_val(), clean_s.max_val()]

	return DataFrame.new(stats_data, numeric_cols, stats_index)


# --- Internal Helpers & Formatting ---

func _slice_rows(positions: Array[int]) -> DataFrame:
	var new_data: Dictionary = {}
	var new_index: Array = []
	for c in columns:
		new_data[c] = []
	for pos in positions:
		new_index.append(index[pos])
		for c in columns:
			new_data[c].append(_data[c][pos])
	return DataFrame.new(new_data, columns, new_index)


func _to_string() -> String:
	if empty:
		return "Empty DataFrame (Columns: %s)" % str(columns)

	var all_headers: Array[String] = [""]
	all_headers.append_array(columns)

	var widths: Array[int] = []
	for h in all_headers:
		widths.append(h.length())

	var row_count: int = index.size()
	var display_rows: Array[int] = []
	if row_count <= 20:
		display_rows.assign(range(row_count))
	else:
		display_rows.assign(range(10))
		display_rows.append(-1) # Ellipsis marker
		for r in range(row_count - 10, row_count):
			display_rows.append(r)

	for r in display_rows:
		if r == -1:
			continue
		widths[0] = maxi(widths[0], str(index[r]).length())
		for i in range(columns.size()):
			var cell_str: String = "null" if _data[columns[i]][r] == null else str(_data[columns[i]][r])
			widths[i + 1] = maxi(widths[i + 1], cell_str.length())

	var out: PackedStringArray = []
	out.append(_format_row(all_headers, widths))

	for r in display_rows:
		if r == -1:
			out.append("...")
			continue
		var cells: Array[String] = [str(index[r])]
		for c in columns:
			var v: Variant = _data[c][r]
			cells.append("null" if v == null else str(v))
		out.append(_format_row(cells, widths))

	out.append("\n[%d rows x %d columns]" % [shape[0], shape[1]])
	return "\n".join(out)


func _format_row(cells: Array[String], widths: Array[int]) -> String:
	var parts: PackedStringArray = []
	for i in range(cells.size()):
		parts.append(cells[i].rpad(widths[i] + 2))
	return "".join(parts)
	
func append_row(row: Series, index_label: Variant = null) -> void:
	if columns.is_empty():
		for col_label in row.index:
			var c := str(col_label)
			columns.append(c)
			_data[c] = []

	var label: Variant = index_label
	if label == null:
		if not row.name.is_empty():
			label = row.name
		else:
			label = index.size()

	index.append(label)
	for c in columns:
		var pos: int = row.index.find(c)
		_data[c].append(row.values[pos] if pos != -1 else null)
