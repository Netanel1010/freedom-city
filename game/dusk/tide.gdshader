shader_type spatial;
render_mode unshaded;
uniform float night=0.;
varying vec3 wp;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=.04*sin(1.7*TIME+wp.z*.62);
}
void fragment(){
	vec2 p=wp.xz;
	float t=TIME*.7;
	float a=sin(p.y*5.+sin(1.22*p.x+t)*2.+t*2.);
	float b=sin(p.x*3.1+p.y*9.4-t*1.4+sin(p.x*.8));
	float c=sin(p.y*17.+t*3.+sin(p.x*1.7+t)*2.);
	float v=(a+b+c)/3.;
	vec3 ray=normalize(wp-CAMERA_POSITION_WORLD);
	float dist=1.-smoothstep(.025,.34,-ray.y);
	vec3 base=mix(vec3(.018,.105,.17),vec3(.24,.128,.28),dist);
	base=mix(base,vec3(.012,.032,.098),.81*night);
	base+=vec3(.06,.095,.14)*(v+.24)*(.8-.45*night);
	float d=abs(ray.x+.19+v*.16);
	float streak=exp(-6.*d)*(.56+.44*v);
	base+=mix(vec3(.97,.29,.12),vec3(.46,.27,.58),night)*streak*(.26+.69*dist);
	base+=smoothstep(.36,.73,v)*(1.-smoothstep(.015,.145,d))*mix(vec3(2.8,1.35,.42),vec3(.76,.79,1.),night);
	base+=vec3(.42,.22,.19)*smoothstep(.59,.91,v)*dist;
	ALBEDO=base;
}
