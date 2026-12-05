extends Control

# Nested (2 levels): 2b -> 2a -> tilemap
const NESTED := preload("res://2b.tres")
# Single level: 1a -> tilemap
const SINGLE := preload("res://1a.tres")

func _ready() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 16
	root.offset_top = 16
	root.offset_right = -16
	root.offset_bottom = -16
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var title := Label.new()
	title.text = "Nested AtlasTexture MRP (live vs baked ImageTexture reference)"
	root.add_child(title)

	_add_section(root, "Nested (2 levels): AtlasTexture -> AtlasTexture -> Texture2D", NESTED)
	_add_section(root, "Single level (control): AtlasTexture -> Texture2D", SINGLE)

	var nested_margin: AtlasTexture = NESTED.duplicate()
	nested_margin.margin = Rect2(2, 2, 2, 2)
	_add_section(root, "Nested outer with non-zero margin (2px)", nested_margin)

	var single_margin: AtlasTexture = SINGLE.duplicate()
	single_margin.margin = Rect2(2, 2, 2, 2)
	_add_section(root, "Single with non-zero margin (2px)", single_margin)

func _add_section(root: VBoxContainer, section_name: String, tex: Texture2D) -> void:
	var label := Label.new()
	label.text = section_name
	root.add_child(label)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	root.add_child(grid)

	_add_texrect_row(grid, tex)
	_add_ninepatch_row(grid, tex)
	_add_stylebox_row(grid, tex)
	_add_progress_row(grid, tex)
	_add_draw_row(grid, tex)

func _add_label(grid: GridContainer, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(220, 0)
	grid.add_child(l)

func _add_texrect_row(grid: GridContainer, tex: Texture2D) -> void:
	_add_label(grid, "TextureRect TILE (live)")
	grid.add_child(_make_texrect(tex, true))
	_add_label(grid, "baked ref")
	grid.add_child(_make_texrect(_bake(tex), true))

func _add_ninepatch_row(grid: GridContainer, tex: Texture2D) -> void:
	_add_label(grid, "NinePatchRect (live)")
	grid.add_child(_make_ninepatch(tex))
	_add_label(grid, "baked ref")
	grid.add_child(_make_ninepatch(_bake(tex)))

func _add_stylebox_row(grid: GridContainer, tex: Texture2D) -> void:
	_add_label(grid, "StyleBoxTexture Panel (live)")
	grid.add_child(_make_panel(tex))
	_add_label(grid, "baked ref")
	grid.add_child(_make_panel(_bake(tex)))

func _add_progress_row(grid: GridContainer, tex: Texture2D) -> void:
	_add_label(grid, "TextureProgressBar (live)")
	grid.add_child(_make_progress(tex))
	_add_label(grid, "baked ref")
	grid.add_child(_make_progress(_bake(tex)))

func _make_texrect(tex: Texture2D, tile: bool) -> TextureRect:
	var n := TextureRect.new()
	n.texture = tex
	n.stretch_mode = TextureRect.STRETCH_TILE if tile else TextureRect.STRETCH_SCALE
	n.custom_minimum_size = Vector2(180, 80)
	return n

func _make_ninepatch(tex: Texture2D) -> NinePatchRect:
	var n := NinePatchRect.new()
	n.texture = tex
	n.patch_margin_left = 4
	n.patch_margin_top = 4
	n.patch_margin_right = 4
	n.patch_margin_bottom = 4
	n.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	n.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	n.custom_minimum_size = Vector2(180, 80)
	return n

func _make_panel(tex: Texture2D) -> Panel:
	var n := Panel.new()
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 4
	sb.texture_margin_top = 4
	sb.texture_margin_right = 4
	sb.texture_margin_bottom = 4
	n.add_theme_stylebox_override("panel", sb)
	n.custom_minimum_size = Vector2(180, 80)
	return n

func _make_progress(tex: Texture2D) -> TextureProgressBar:
	var n := TextureProgressBar.new()
	n.texture_under = tex
	n.texture_progress = tex
	n.min_value = 0
	n.max_value = 100
	n.value = 60
	n.nine_patch_stretch = true
	n.stretch_margin_left = 4
	n.stretch_margin_top = 4
	n.stretch_margin_right = 4
	n.stretch_margin_bottom = 4
	n.custom_minimum_size = Vector2(180, 48)
	return n

func _add_draw_row(grid: GridContainer, tex: Texture2D) -> void:
	_add_label(grid, "draw_texture_rect(tile=true) (live)")
	grid.add_child(_make_draw_tile(tex))
	_add_label(grid, "baked ref")
	grid.add_child(_make_draw_tile(_bake(tex)))

func _make_draw_tile(tex: Texture2D) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(180, 80)
	c.draw.connect(func():
		c.draw_texture_rect(tex, Rect2(Vector2.ZERO, c.size), true)
	)
	c.queue_redraw()
	return c

func _bake(tex: Texture2D) -> Texture2D:
	if tex is AtlasTexture:
		var img := tex.get_image()
		if img != null:
			return ImageTexture.create_from_image(img)
	return tex
