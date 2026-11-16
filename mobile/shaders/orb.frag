#version 460 core
#include <flutter/runtime_effect.glsl>

// Raymarched liquid-chrome orb: a displaced SDF sphere lit by a procedural
// studio environment. Real 3D shading, driven by time + touch/gyro tilt.
uniform vec2 uSize;
uniform float uTime;
uniform vec2 uTilt; // roughly -1..1

out vec4 fragColor;

mat2 rot(float a) {
  float s = sin(a);
  float c = cos(a);
  return mat2(c, -s, s, c);
}

float map(vec3 p) {
  p.xz *= rot(uTime * 0.22 + uTilt.x * 1.3);
  p.yz *= rot(uTilt.y * 1.1 + 0.25);
  // Sized safely within the viewport box to prevent bounding-box clipping
  float d = length(p) - 0.58;
  float disp = sin(p.x * 3.1 + uTime * 0.9) *
               sin(p.y * 3.3 - uTime * 0.7) *
               sin(p.z * 2.9 + uTime * 0.5);
  d += disp * 0.08;
  d += 0.012 * sin(p.x * 9.0 + uTime * 1.3) * sin(p.y * 8.0) * sin(p.z * 9.0);
  return d * 0.75;
}

vec3 calcNormal(vec3 p) {
  vec2 e = vec2(0.0025, 0.0);
  return normalize(vec3(
    map(p + e.xyy) - map(p - e.xyy),
    map(p + e.yxy) - map(p - e.yxy),
    map(p + e.yyx) - map(p - e.yyx)));
}

vec3 env(vec3 d) {
  float y = d.y * 0.5 + 0.5;
  vec3 col = mix(vec3(0.015, 0.015, 0.02), vec3(0.55, 0.53, 0.50), smoothstep(0.35, 1.0, y));
  col += vec3(1.0, 0.97, 0.90) * pow(max(dot(d, normalize(vec3(-0.5, 0.8, 0.6))), 0.0), 24.0) * 2.2;
  col += vec3(0.82, 1.0, 0.30) * pow(max(dot(d, normalize(vec3(0.8, -0.2, -0.5))), 0.0), 10.0) * 0.9;
  col += vec3(0.80, 0.70, 0.55) * pow(max(dot(d, normalize(vec3(0.0, -1.0, 0.3))), 0.0), 5.0) * 0.4;
  return col;
}

void main() {
  vec2 uv = (FlutterFragCoord().xy - 0.5 * uSize) / min(uSize.x, uSize.y);
  uv.y = -uv.y;

  vec3 ro = vec3(0.0, 0.0, -3.0);
  vec3 rd = normalize(vec3(uv, 1.8));

  float t = 0.0;
  float minD = 10.0;
  bool hit = false;
  for (int i = 0; i < 64; i++) {
    float d = map(ro + rd * t);
    minD = min(minD, d);
    if (d < 0.0012) {
      hit = true;
      break;
    }
    t += d;
    if (t > 6.0) break;
  }

  vec3 col = vec3(0.0);
  float alpha = 0.0;

  if (hit) {
    vec3 p = ro + rd * t;
    vec3 n = calcNormal(p);
    vec3 r = reflect(rd, n);
    float fres = pow(clamp(1.0 + dot(rd, n), 0.0, 1.0), 3.0);
    col = env(r) * (0.78 + 0.45 * fres);
    col += vec3(0.82, 1.0, 0.30) * fres * 0.28;
    col = col / (1.0 + col);
    col = pow(col, vec3(0.92));
    alpha = 1.0;
  } else {
    float halo = exp(-max(minD, 0.0) * 12.0) * 0.25;
    col = vec3(0.82, 1.0, 0.30) * halo;
    alpha = halo;
  }

  // Smooth circular edge vignette ensures no ray hits the square bounding box edges
  float edgeMask = smoothstep(0.48, 0.40, length(uv));
  alpha *= edgeMask;

  fragColor = vec4(col * alpha, alpha);
}
