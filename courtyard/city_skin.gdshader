shader_type spatial;
varying vec3 point;
varying vec3 face;
varying vec3 tint;
void vertex(){
	point = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	face = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	tint = COLOR.rgb;
}
void fragment(){
	vec2 uv = vec2(abs(face.x)>abs(face.z)?point.z:point.x,point.y)/vec2(2.45,3.05);
	vec2 bay=fract(uv);
	float pane=smoothstep(.12,.16,bay.x)*(1.0-smoothstep(.83,.87,bay.x))*smoothstep(.22,.26,bay.y)*(1.0-smoothstep(.79,.84,bay.y));
	float blind=fract(dot(floor(uv),vec2(.271,.613))+floor(point.x*.01)*.13);
	vec3 glass=mix(vec3(.058,.102,.132),vec3(.22,.29,.32),blind*.7+bay.y*.3);
	glass=mix(glass,vec3(.33,.29,.21),step(.85,blind)*step(.51,bay.y)*.72);
	float jamb=smoothstep(.012,.038,abs(bay.x-.52));
	vec3 wall=tint*(.80+.20*smoothstep(.035,.085,bay.y));
	float detail=1.0-smoothstep(.15,.5,max(fwidth(uv.x),fwidth(uv.y)));
	vec3 front=mix(wall*.80,mix(wall,glass,pane*jamb),detail);
	ALBEDO=mix(front,tint*.62,step(.6,abs(face.y)));
	float glazing = pane*jamb*detail*(1.0-step(.6,abs(face.y)));
	ROUGHNESS=mix(.85,.32,glazing);
	SPECULAR=mix(.35,.56,glazing);
}
