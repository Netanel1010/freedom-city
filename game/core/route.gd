extends RefCounted
# Candidate access points on the six boulevards. Pick the shortest orthogonal
# connection via an intersection. The last few metres are walked.
static func closest(p):
	var x=clampf(roundf(p.x/70.),-1.,1.)*70.
	var z=clampf(roundf(p.y/60.),-1.,1.)*60.
	if absf(x-p.x)<absf(z-p.y):
		return Vector2(x,p.y)
	return Vector2(p.x,z)

static func path(start,finish):
	if start.distance_to(finish)<18.: return [start,finish]
	var a=closest(start)
	var b=closest(finish)
	var result=[start,a]
	if a.x!=b.x and a.y!=b.y:
		var vertical_a=is_equal_approx(fposmod(abs(a.x),70.),0.)
		var vertical_b=is_equal_approx(fposmod(abs(b.x),70.),0.)
		if vertical_a and not vertical_b: result.append(Vector2(a.x,b.y))
		elif not vertical_a and vertical_b: result.append(Vector2(b.x,a.y))
		elif vertical_a:
			var z=clampf(roundf((a.y+b.y)/120.),-1.,1.)*60.
			result.append_array([Vector2(a.x,z),Vector2(b.x,z)])
		else:
			var x=clampf(roundf((a.x+b.x)/140.),-1.,1.)*70.
			result.append_array([Vector2(x,a.y),Vector2(x,b.y)])
	result.append_array([b,finish])
	return result
