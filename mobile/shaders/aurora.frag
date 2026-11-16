#version 460 core
#include <flutter/runtime_effect.glsl>

// Slow, domain-warped "aurora" field used as the living background of hero
// surfaces. Dark graphite base, champagne bloom and a whisper of acid accent.
uniform vec2 uSize;
uniform float uTime;
uniform vec2 uPointer; // 0..1 (touch / gyro driven)

out vec4 fragColor;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  float a = hash(i);
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 4; i++) {
    v += a * noise(p);
    p = p * 2.03 + vec2(17.0, 9.0);
    a *= 0.5;
  }
  return v;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float aspect = uSize.x / uSize.y;
  vec2 p = (uv - 0.5) * vec2(aspect, 1.0) * 2.0;

  float t = uTime * 0.05;
  vec2 q = vec2(fbm(p + vec2(0.0, t)), fbm(p + vec2(5.2, 1.3) - t));
  float f = fbm(p + 2.6 * q + vec2(1.7, 9.2) + 0.4 * t);

  vec2 pp = (uPointer - 0.5) * vec2(aspect, 1.0) * 2.0;
  float glow = exp(-dot(p - pp, p - pp) * 2.2);

  vec3 base = vec3(0.957, 0.941, 0.910); // Warm Ivory #F4F0E8
  vec3 paper = vec3(0.922, 0.902, 0.863); // Paper Surface #EBE6DC
  vec3 olive = vec3(0.486, 0.502, 0.392); // Muted Olive #7C8064
  vec3 terracotta = vec3(0.714, 0.424, 0.314); // Terracotta #B66C50

  vec3 col = mix(base, paper, smoothstep(0.2, 0.8, f));
  col = mix(col, terracotta, smoothstep(0.75, 1.0, q.x) * 0.08);
  col = mix(col, olive, smoothstep(0.70, 1.0, q.y * f * 1.5) * 0.06);
  col += olive * 0.03 * glow;

  float vig = smoothstep(1.7, 0.2, length(uv - 0.5) * 1.4);
  col = mix(paper, col, vig);

  fragColor = vec4(col, 1.0);
}

