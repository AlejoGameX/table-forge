extends SceneTree

func _init():
	var img := Image.new()
	img.create(32, 32, false, Image.FORMAT_RGBA8)
	img.lock()
	img.set_pixel(5, 5, Color(1, 0, 0, 1))
	print("SET_PIXEL_AFTER_LOCK_OK")
	img.unlock()
	var img2 := Image.new()
	img2.create(8, 8, false, Image.FORMAT_RGBA8)
	img2.fill_rect(Rect2(0, 0, 4, 4), Color(0, 1, 0, 1))
	print("FILL_RECT_NO_LOCK_OK")
	quit()
