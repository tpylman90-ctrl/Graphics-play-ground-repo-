shader_type spatial;
varying vec3 local;
varying float roof;
void vertex() {
    local = VERTEX; roof = abs(NORMAL.y);
}
void fragment() {
    vec2 panel = vec2(roof > 0.9 ? local.z : local.x + local.z, local.y);
    vec2 grid = fract(panel / vec2(2.8, 3.3));
    float pane = step(.13, grid.x) * step(grid.x, .87) * step(.2, grid.y) * step(grid.y, .86);
    pane *= 1.0 - step(.5, roof);
    float lit = step(.66, fract(sin(dot(floor(panel / vec2(2.8, 3.3)), vec2(12.9898,78.233))) * 4375.545));
    ALBEDO = mix(vec3(.17,.19,.22), vec3(.07,.14,.20), pane);
    ROUGHNESS = mix(.82,.26,pane);
    EMISSION = vec3(.94,.53,.22) * pane * lit;
}
