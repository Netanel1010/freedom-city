shader_type spatial;
varying vec3 wp;
uniform bool simple=false;
uniform int kind = 0;
uniform float wet = 0.;
float grain(vec2 p) {
	vec3 t = fract(vec3(p.xyx) * .1031);
	t += dot(t,t.yzx + 33.33);
	return fract((t.x + t.y) * t.z);
}
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 q = wp.xz;
	float grit = simple ? .5 : grain(floor(q*65.));
	vec3 col;
	if(kind == 0){
		col = vec3(.075,.092,.11) * (.82+.34*grit+.038*(simple ? .5 : grain(floor(q*4.))));
		float track = min(abs(mod(q.x+30.,60.)-30.),abs(mod(q.y+30.,60.)-30.));
		col *= 1.0-.05*smoothstep(.6,2.,track);
	}else{
		if(kind==2) q*=vec2(3.,.25);
		q.x+=mod(floor(q.y),2.)*.5;
		vec2 edge = abs(fract(q)-.5);
		vec2 line = smoothstep(vec2(.484)-fwidth(q)*.5,vec2(.495)+fwidth(q)*.5,edge);
		col = kind==1?vec3(.49,.45,.385):vec3(.37,.183,.089);
		col *= (.82+.17*(simple ? .5 : grain(floor(q)))+.13*grit)*(1.-.36*max(line.x,line.y));
	}
	ALBEDO=col*(1.-.27*wet);
	ROUGHNESS=.89-.65*wet;
}
