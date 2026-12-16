shader_type canvas_item;
render_mode unshaded;
float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711056,.00583715))));}
float noise(vec2 p){
	vec2 f=fract(p),i=floor(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
vec3 rock(vec3 base, vec2 p, vec2 o,float size,float angle,vec3 tint){
	vec2 v=(p-o)/size;
	float shadow=length((v-vec2(.15,.24))*vec2(.94,1.1));
	float c=cos(angle),s=sin(angle);
	v=mat2(vec2(c,s),vec2(-s,c))*v;
	v.y*=1.26;
	float d=length(v)+.04*sin(v.x*4.+v.y*2.)+.009*sin(v.y*11.);
	base*=.6+.4*smoothstep(.82,1.34,shadow);
	float n=noise(p*.28)*.23+noise(p*.022)*.42;
	float stripe=1.-smoothstep(0.,.017,abs(v.y+.25+sin(v.x*3.)*.08+.03*n));
	float light=clamp(.73-.44*v.y-.17*v.x-.32*d+n*.46,0.,1.);
	vec3 color=tint*light+.045*n+.14*stripe;
	color+=.17*exp(-6.*length(v+vec2(.18,.46)));
	return mix(base,color,1.-smoothstep(.985,1.,d));
}
void fragment(){
	vec2 dim=vec2(1600.,900.);
	vec2 p=UV*dim;
	float grit=hash(floor(p))*.077+noise(p*.43)*.053+noise(p*.042)*.027;
	float grain=sin(.49*p.y+sin(p.x*.012)*1.52+sin(.026*p.y))*.012;
	vec2 u=vec2(1.8,2.3)/dim;
	float h=texture(TEXTURE,UV).r;
	float a=texture(TEXTURE,UV+u).r-texture(TEXTURE,UV-u).r;
	float b=texture(TEXTURE,UV+u*.44).r-texture(TEXTURE,UV-u*.44).r;
	vec3 sand=vec3(.895,.771,.593)*(1.+.39*a+.41*b+.53*(h-.5)+grain+grit);
	sand*=.925+.061*sin(p.x*.0039+1.)+.048*noise(p*.003);
	vec3 slate=vec3(.32,.36,.36);
	sand=rock(sand,p,vec2(365,357),95.,-.39,slate);
	sand=rock(sand,p,vec2(505,418),51.,.7,vec3(.54,.46,.41));
	sand=rock(sand,p,vec2(1220,553),83.,.44,slate);
	sand=rock(sand,p,vec2(1294,469),39.,-.18,vec3(.54,.46,.41));
	sand=rock(sand,p,vec2(1134,608),36.,.22,slate);
	float shade=noise(p*.006+vec2(.09,0.)*TIME)+.25*noise(p*.032+sin(TIME*.27));
	sand*=1.-.25*smoothstep(.48,.89,shade)*smoothstep(.29,.59,length(UV-.5));
	float edge=min(min(p.x,1600.-p.x),min(p.y,900.-p.y));
	sand*=.67+.33*smoothstep(16.,52.,edge);
	if(edge<16.) sand=vec3(.43,.245,.17)*(.86+.15*noise(vec2(edge*.9,p.x*.06+p.y*.05)));
	COLOR=vec4(sand,1.);
}
