shader_type sky;
uniform vec3 top : source_color = vec3(.12,.53,.78);
uniform vec3 rim : source_color = vec3(1.,.87,.66);
uniform bool simple=false;
uniform float dusk=0.;
uniform float night=0.;
uniform float daylight=1.;
float seed(vec2 p){
	return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
float cloud(vec2 p){
	vec2 i=floor(p), u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(seed(i),seed(i+vec2(1,0)),u.x),mix(seed(i+vec2(0,1)),seed(i+vec2(1)),u.x),u.y);
}
void sky(){
	float y = max(EYEDIR.y,0.);
	COLOR = mix(rim,top,pow(smoothstep(-.03,.72,y),.52));
	if (!simple && y>.02 && !AT_CUBEMAP_PASS){
		vec2 p=EYEDIR.xz/(.08+y)*vec2(1.7,3.)+vec2(TIME*.006,0.);
		float v=cloud(p)*.55+cloud(p*2.12)*.27+cloud(p*4.6)*.12+cloud(p*8.3)*.06;
		COLOR=mix(COLOR,vec3(.98,.91,.83)*daylight,.72*smoothstep(.53,.78,v)*smoothstep(.025,.2,y));
		COLOR+=step(.9986,seed(floor(p*86.)))*.6*(1.-daylight);
	}
	if(dusk>.5 && !AT_CUBEMAP_PASS){
		vec3 light=normalize(vec3(-.19,.134,-.981));
		float d=distance(EYEDIR,light);
		vec2 p=EYEDIR.xz/(.08+y)*vec2(1.3,5.)+vec2(TIME*.005,0.);
		float band=cloud(p)*.61+cloud(p*2.13)*.24+cloud(p*5.1)*.15;
		COLOR=mix(rim,top,pow(smoothstep(-.03,.65,y),.69));
		COLOR=mix(COLOR,mix(vec3(.57,.19,.29),vec3(.041,.04,.12),night),smoothstep(.48,.79,band)*.53*smoothstep(.0,.09,y));
		COLOR+=night*smoothstep(.997,.999,seed(floor(EYEDIR.xy*310.)))*smoothstep(.03,.4,y);
		COLOR+=mix(vec3(1.45,.35,.05),vec3(.16,.195,.48),night)*exp(-d*7.);
		COLOR+=mix(vec3(3.4,1.68,.43),vec3(1.67,1.63,2.),night)*(1.-smoothstep(.060,.0613,d));
	} else if(LIGHT0_ENABLED){
		float s=max(dot(EYEDIR,LIGHT0_DIRECTION),0.);
		COLOR+=vec3(1.,.69,.36)*(pow(s,22.)*.45+pow(s,460.)*.8+smoothstep(.99969,.99978,s)*5.)*daylight;
	}
}
