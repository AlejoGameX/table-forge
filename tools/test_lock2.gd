extends SceneTree

func _init():
	var a := Image.new()
	a.create(32, 32, false, Image.FORMAT_RGBA8)
	a.lock()
	a.fill(Color(0, 0, 0, 0))
	a.set_pixel(5, 5, Color(1, 0, 0, 1))
	print("TEST_A_FILL_THEN_PIXEL_DONE")
	a.unlock()
	var b := Image.new()
	b.create(32, 32, false, Image.FORMAT_RGBA8)
	b.lock()
	b.fill_rect(Rect2(0, 0, 8, 8), Color(0, 1, 0, 1))
	b.set_pixel(5, 5, Color(1, 0, 0, 1))
	print("TEST_B_FILLRECT_THEN_PIXEL_DONE")
	b.unlock()
	quit()
