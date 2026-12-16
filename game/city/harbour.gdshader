shader_type spatial;
varying vec3 wp;
uniform bool lite=false;
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	if(!lite) VERTEX.y += .073*sin(wp.z*.8+TIME*1.6)+.052*sin(wp.x*1.4+wp.z*.4-TIME);
}
void fragment(){
	vec2 p = wp.xz;
	if(lite){ ALBEDO=vec3(.015,.28,.34)+.018*abs(fract(p.y*.42+p.x*.05)-.5); ROUGHNESS=.8; }else{
	float a = sin(p.y*4.+sin(p.x*2.+TIME)*1.9+TIME*2.);
	float b = sin(p.x*7.+p.y*2.4-TIME*1.4+sin(p.y*1.8));
	float c = sin(p.y*9.+TIME*3.+sin(p.x*.8+TIME)*5.);
	NORMAL = normalize(NORMAL+vec3((a+b)*.075,0.,c*.085));
	ALBEDO=mix(vec3(.01,.115,.185),vec3(.012,.4,.38),.35+.19*sin(p.x*.15+p.y*.15)+.08*a);
	ALBEDO += .24*smoothstep(2.31,2.9,a+b+c);
	METALLIC=.36;
	ROUGHNESS=.19;
	}
}
