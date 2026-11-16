#version 460 core
#include <flutter/runtime_effect.glsl>

// Film grain overlay. Output is premultiplied: bright grains are white,
// dark grains are black, both with very low alpha.
uniform vec2 uSize;
uniform float uTime;

out vec4 fragColor;

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

void main() {
  vec2 px = floor(FlutterFragCoord().xy);
  float frame = floor(uTime * 18.0);
  float n = hash(px + frame * vec2(37.0, 17.0));
  float a = abs(n - 0.5) * 0.025;
  float w = step(0.5, n);
  fragColor = vec4(vec3(w * a), a);
}

