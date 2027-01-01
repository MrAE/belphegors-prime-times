// triangle-fig.pov -- main image for Belphegor's Prime Times, issue -2
//
//  An equilateral triangle (one vertex on the y axis, at (0, 2)) whose inscribed circle is
//  the unit circle centred at the origin, and the vertical line x = 0, all in polished
//  metal.  The line has the same cross-section as the triangle's and the ring's bars.
//
//  Render (needs POV-Ray 3.7):
//     povray +Itriangle-fig.pov +Otriangle-fig-gold.png   +W2400 +H1000 +A0.003 +AM2 +R3 +UA +FN
//     povray +Itriangle-fig.pov +Otriangle-fig-silver.png +W2400 +H1000 +A0.003 +AM2 +R3 +UA +FN Declare=Metal=1
//  (+UA = transparent background, so the picture sits on the paper.)
//
//  The geometry: the sides are the tangent lines to the unit circle at the angles
//  TA[0], TA[1], TA[2] (degrees).  The tangents at angles a and b meet at
//      ( cos m , sin m ) / cos d ,     m = (a+b)/2 ,  d = (b-a)/2 ,
//  so the circle is inscribed exactly when no gap between consecutive tangent angles
//  reaches 180 degrees.  Change the three angles to change the triangle.

#version 3.7;
global_settings { assumed_gamma 1.0 max_trace_level 30 }

#ifndef (Metal) #declare Metal = 0; #end        // 0 = gold, 1 = silver

// ---- geometry -------------------------------------------------------------------
#declare TA = array[3] { 30, 150, 270 };        // tangent angles in degrees: equilateral, apex on the y axis

#macro Vtx(a, b)
  #local m = radians((a + b) / 2);
  #local d = radians((b - a) / 2);
  (<cos(m), sin(m), 0> / cos(d))
#end
#declare P0 = Vtx(TA[0], TA[1]);
#declare P1 = Vtx(TA[1], TA[2]);
#declare P2 = Vtx(TA[2], TA[0] + 360);

#declare Hw   = 0.055;                          // half-width of the triangle's bar and of the ring
#declare Tz   = 0.16;                           // half-thickness (depth) of the bars

// ---- materials --------------------------------------------------------------------
#declare Gold = texture {
  pigment { rgb <1.00, 0.76, 0.30> }
  finish { ambient 0.05 diffuse 0.35 brilliance 3
           specular 1.0 roughness 0.015 metallic 1.0
           reflection { rgb <1.00, 0.80, 0.42> metallic } }
}
#declare Silver = texture {
  pigment { rgb <0.82, 0.84, 0.88> }
  finish { ambient 0.05 diffuse 0.30 brilliance 3
           specular 1.0 roughness 0.012 metallic 1.0
           reflection { rgb <0.88, 0.90, 0.93> metallic } }
}
#if (Metal) #declare Skin = Silver; #else #declare Skin = Gold; #end

// ---- the figure ------------------------------------------------------------------
// The triangle is a flat bar (an outer triangle minus an inner one, both centred on the
// true sides) pushed Tz either way in z, so it has real thickness.  A prism sweeps along y,
// so we draw it in the x-z plane and rotate it into the x-y plane.
#declare Sout = 1 + Hw;                          // the true triangle is scaled about the origin
#declare Sin  = 1 - Hw;                          //   (the incircle is centred there) ...
#macro Tri(S) #local Q0 = P0 * S; #local Q1 = P1 * S; #local Q2 = P2 * S;
  <Q0.x, -Q0.y>, <Q1.x, -Q1.y>, <Q2.x, -Q2.y>, <Q0.x, -Q0.y>
#end
#declare Frame = prism {
  linear_sweep linear_spline -Tz, Tz, 8
  Tri(Sout), Tri(Sin)
  rotate x * 90
}
#declare Ring = difference {
  cylinder { <0, 0, -Tz>, <0, 0, Tz>, 1 + Hw }
  cylinder { <0, 0, -Tz - 0.01>, <0, 0, Tz + 0.01>, 1 - Hw }
}
union {
  object { Frame }
  object { Ring }
  box { <-Hw, -200, -Tz>, <Hw, 200, Tz> }          // the line x = 0, same cross-section as the other bars; it runs off the picture
  // two rivets pin the ring to the triangle, at the tangent points on the two slanted sides.
  // Each is a domed head on a wide face of the bar (the face the camera can see).
  #macro Head(R, DEG) sphere { 0, 1 scale <0.05, 0.095, 0.095> translate <R, 0, 0> rotate z * DEG } #end
  Head(1 + Hw, TA[0])                              // 30 degrees: outer face of the right-hand side
  Head(1 - Hw, TA[1])                              // 150 degrees: inner face of the left-hand side
  texture { Skin }
}

// ---- the world: visible only in reflections (no_image), so the background stays transparent ----
sphere {
  0, 400 hollow
  no_image
  texture {
    pigment {
      gradient y
      color_map {
        [0.00 rgb <0.03, 0.02, 0.02>]            // near-black floor
        [0.40 rgb <0.20, 0.12, 0.07>]
        [0.49 rgb <1.00, 0.95, 0.85>]            // bright horizon line
        [0.52 rgb <0.55, 0.62, 0.75>]
        [0.80 rgb <0.85, 0.90, 1.00>]            // sky
        [1.00 rgb <0.30, 0.42, 0.65>]
      }
      scale 800 translate -400 * y
    }
    finish { ambient 1 diffuse 0 }
  }
}
// two soft "windows" to give long highlights on the tubes
box { <-30, 20, 60>, <30, 40, 61> no_image
      texture { pigment { rgb 1 } finish { ambient 3 diffuse 0 } } }
box { <60, -10, -20>, <61, 30, 20> no_image
      texture { pigment { rgb <1, 0.95, 0.85> } finish { ambient 2 diffuse 0 } } }

// ---- lights and camera ------------------------------------------------------------
light_source { <-6, 9, -9> rgb 1.1 area_light <3, 0, 0>, <0, 0, 3>, 5, 5 adaptive 1 jitter }
light_source { < 9, 3, -6> rgb 0.4 }

camera {
  location <7.6, 2.6, -7.2>
  look_at  <0, 0.50, 0>
  right x * 2.4                                   // picture is 2.4 : 1
  up y
  angle 66
}
