shader_type canvas_item;

const float DEG = 0.01745329252;
const float PHI = 1.61803398875;

uniform vec2  u_res = vec2(1280.0, 800.0);
uniform mat3  u_view;
uniform vec3  u_cam_pos = vec3(0.0, 0.0, 0.0);
uniform float u_fov = 75.0;
uniform float u_aspect = 0.0;   // 0 = free, else target w/h


uniform sampler2D u_photo : source_color, filter_linear_mipmap, hint_default_black;
uniform bool  u_use_photo = true;

// space group ops: p' = M p + t, packed with t in .w
uniform int  u_nops = 1;
uniform vec4 u_r0[48];
uniform vec4 u_r1[48];
uniform vec4 u_r2[48];

// fold stack
uniform int  u_op_count = 0;
uniform int  u_op_type[8];
uniform vec4 u_op_p[8];
uniform vec4 u_op_p2[8];
uniform vec3 u_op_rot[8];

uniform float u_cell   : hint_range(0.5, 8.0) = 2.0;
uniform vec3  u_motif  = vec3(0.18, 0.11, 0.06);
uniform int   u_prim   = 0;
uniform float u_prim_r : hint_range(0.01, 0.4) = 0.10;

// ---- incommensurate modulation — (3+1)D superspace, all intrinsic phases 0 ----
// atom (n, mu) sits at its average position rbar = n + x_mu and is pushed to
//     r = rbar + A_mu * cos( TAU * (q . rbar + t0) )
// with A_mu carried around the orbit by the site's own rotation. q irrational
// against the lattice => the structure never repeats.
uniform bool  u_mod_on = false;
uniform vec3  u_qvec   = vec3(0.0, 0.0, 0.381966);   // 1/PHI^2 — maximally irrational
uniform vec3  u_amp    = vec3(0.06, 0.0, 0.0);       // fractional, transverse to default q
uniform float u_qphase : hint_range(0.0, 1.0) = 0.0; // internal-space coord t, period 1

uniform float u_relax : hint_range(0.3, 1.0) = 0.9;
uniform int   u_color_mode = 0;
uniform float u_tri_scale : hint_range(0.2, 6.0) = 1.5;
uniform vec3  u_base_col : source_color = vec3(0.80, 0.84, 0.92);
uniform vec3  u_bg       : source_color = vec3(0.03, 0.04, 0.06);
uniform float u_vign     : hint_range(0.0, 1.0) = 0.25;
uniform vec3  u_light1 = vec3(0.4, 0.8, 0.3);
uniform vec3  u_light2 = vec3(-0.5, 0.6, -0.4);

uniform float u_disp     : hint_range(-1.0, 1.0) = 0.0;   // displacement amount
uniform float u_disp_lod : hint_range(0.0, 6.0) = 2.0;   // height-field blur

// reflection
uniform float u_crys_refl : hint_range(0.0, 1.0) = 0.0;
uniform int   u_bounces   : hint_range(1, 24) = 6;
uniform vec3  u_metal     : source_color = vec3(0.95, 0.96, 1.0);
uniform float u_fresnel   : hint_range(0.0, 5.0) = 2.0;

mat2 rot2(float a){ float c=cos(a),s=sin(a); return mat2(vec2(c,s),vec2(-s,c)); }

mat3 euler3(vec3 e){
    e *= DEG;
    float cx=cos(e.x),sx=sin(e.x), cy=cos(e.y),sy=sin(e.y), cz=cos(e.z),sz=sin(e.z);
    mat3 Rx=mat3(vec3(1,0,0),vec3(0,cx,sx),vec3(0,-sx,cx));
    mat3 Ry=mat3(vec3(cy,0,-sy),vec3(0,1,0),vec3(sy,0,cy));
    mat3 Rz=mat3(vec3(cz,sz,0),vec3(-sz,cz,0),vec3(0,0,1));
    return Rz*Ry*Rx;
}

// ---- isometry folds (dr untouched) ----
void op_polar(inout vec3 v, vec4 P){
    float seg = TAU / max(P.x, 2.0);
    float r = length(v.xz);
    float a = atan(v.z, v.x) + P.y*DEG;
    a = mod(a + 0.5*seg, seg) - 0.5*seg;
    a = abs(a);
    v.xz = r * vec2(cos(a), sin(a));
}
void op_rosette(inout vec3 v, vec4 P){
    float seg = TAU / max(P.x, 2.0);
    float r = length(v.xz);
    float a = mod(atan(v.z, v.x) + P.y*DEG, seg);
    v.xz = r * vec2(cos(a), sin(a));
}
void op_mplane(inout vec3 v, vec4 P){
    vec3 n = (P.x < 0.5) ? vec3(0,1,0) : vec3(0,-1,0);
    float t = dot(v, n);
    if (t < 0.0) v -= 2.0*t*n;
}
void op_oct(inout vec3 p){
    p = abs(p);
    if (p.x < p.y) p.xy = p.yx;
    if (p.x < p.z) p.xz = p.zx;
    if (p.y < p.z) p.yz = p.zy;
}
void op_ico(inout vec3 p){
    vec3 n1=vec3(1,0,0), n2=normalize(vec3(-1.0,PHI,1.0/PHI)), n3=vec3(0,-1,0);
    for(int i=0;i<6;i++){
        float a=dot(p,n1); if(a<0.0) p-=2.0*a*n1;
        float b=dot(p,n2); if(b<0.0) p-=2.0*b*n2;
        float c=dot(p,n3); if(c<0.0) p-=2.0*c*n3;
    }
}
void op_poly(inout vec3 v, vec4 P){
    if (P.x < 0.5) op_oct(v); else op_ico(v);
}
void op_twist(inout vec3 p, vec4 P){
    p.xz = rot2(p.y * P.x * DEG) * p.xz;
}

// ---- conformal fold: 3D Kleinian limit set ----
// iterated inversion in a ring of N spheres. each inversion has the exact
// factor R^2/|p-c|^2, so dr accumulates exactly. `lift` raises the ring off
// the plane — a degree of freedom the 2D version cannot have.
// P = (spheres, radius, iters, scale)   P2 = (bound, twist, lift, -)
void op_kleinian3(inout vec3 p, inout float dr, vec4 P, vec4 P2){
    float N   = max(floor(P.x + 0.5), 2.0);
    float kf  = clamp(P.y, 0.2, 1.8);
    int iters = int(P.z);
    float sc  = max(P.w, 0.05);
    bool bound = P2.x > 0.5;
    float tw   = P2.y * DEG;
    float lift = P2.z;

    float s   = sin(TAU / (2.0*N));
    float rho = 1.0 / (1.0 + s);
    float rc  = kf * s / (1.0 + s);
    float rc2 = rc * rc;

    vec3 z = p * sc;
    for (int i = 0; i < 24; i++){
        if (i >= iters) break;
        bool changed = false;
        if (bound){
            float l = dot(z, z);
            if (l > 1.0){
                float kk = 1.0 / max(l, 1e-6);
                z *= kk;
                dr *= kk;
                changed = true;
            }
        }
        if (!changed){
            for (int k = 0; k < 12; k++){
                if (float(k) >= N) break;
                float ang = tw + TAU * float(k) / N;
                vec3 cen = vec3(rho*cos(ang), rho*sin(ang), lift);
                vec3 dz = z - cen;
                float l2 = dot(dz, dz);
                if (l2 < rc2){
                    float kk = rc2 / max(l2, 1e-6);
                    z = cen + dz * kk;
                    dr *= kk;
                    changed = true;
                    break;
                }
            }
        }
        if (!changed) break;
    }
    p = z / sc;   // pre/post scale cancel — dr unaffected
}

// fold stack: returns the accumulated Lipschitz factor
float fold_point(inout vec3 p){
    float dr = 1.0;
    //__FOLD_SEQUENCE__
    return dr;
}

// ---- primitives ----
float sd_sphere(vec3 p, float r){ return length(p) - r; }
float sd_box(vec3 p, float r){
    vec3 q = abs(p) - vec3(r);
    return length(max(q,0.0)) + min(max(q.x,max(q.y,q.z)),0.0);
}
float sd_rod(vec3 p, float r){
    return max(length(p.xy) - r*0.6, abs(p.z) - r*1.8);
}
float prim_sdf(vec3 p, float r){
    if (u_prim == 1) return sd_box(p, r);
    if (u_prim == 2) return sd_rod(p, r);
    return sd_sphere(p, r);
}

// displaced primitive. the photo's luminance pushes the surface in/out.
// sampled in motif-local space, so every symmetry image displaces identically —
// the crystal stays symmetric. uses a deliberately blurred mip: a sharp height
// field produces a wild gradient and the normal estimate falls apart.
float prim_sdf_disp(vec3 p, float r){
    float d = prim_sdf(p, r);
    if (abs(u_disp) > 0.001 && u_use_photo){
        vec3 n = normalize(p + 1e-6);
        vec3 an = pow(abs(n), vec3(4.0));
        an /= (an.x + an.y + an.z);
        float sc = 1.0 / max(r * 2.0, 1e-4);
        vec2 uvx = p.zy * sc * 0.5 + 0.5;
        vec2 uvy = p.xz * sc * 0.5 + 0.5;
        vec2 uvz = p.xy * sc * 0.5 + 0.5;
        const vec3 LUM = vec3(0.299, 0.587, 0.114);
        float hx = dot(textureLod(u_photo, fract(uvx), u_disp_lod).rgb, LUM);
        float hy = dot(textureLod(u_photo, fract(uvy), u_disp_lod).rgb, LUM);
        float hz = dot(textureLod(u_photo, fract(uvz), u_disp_lod).rgb, LUM);
        float h = hx*an.x + hy*an.y + hz*an.z;
        d -= (h - 0.5) * u_disp * r;
    }
    return d;
}

// ---------------------------------------------------------------------------
// one orbit image: the offset from the point to the nearest image of the motif
// under op i, expressed in op i's ROTATED frame. the point is transformed and
// the motif is not, so an oriented primitive (box/rod) turns with the site.
//
// `f`  = point's fractional coord wrapped into [0,1)
// `ci` = the unwrapped lattice cell it came from. that argument is the whole
//        game: the modulation phase is a function of the atom's ABSOLUTE
//        average position, so wrapping f and throwing ci away would give every
//        cell an identical phase — a periodic crystal with a wobble in it,
//        not an incommensurate one.
//
// derivation of the modulation term, since it is not what you'd guess:
//   atom reached via op i sits at   a = R^T*(motif + m - t) + ci
//   the op carrying the base atom to it has rotation  S = R^T
//   so its displacement is          u = S * A * cos(TAU*(q.a + t0))
//   the distance test |f - a - u| gets multiplied through by R (orthogonal,
//   length-preserving), and R*S = I — the amplitude's rotation CANCELS.
//   only the phase still needs the lab frame, via  q.(R^T*w) == (R*q).w
// upshot: A goes in untransformed, q gets rotated. symmetry is still automatic.
//
// note the phase depends on the atom's AVERAGE position, not on the marching
// point — so per atom the displacement is a constant vector. this is a
// translated primitive, not a warped one: the SDF stays exact and u_relax is
// unaffected. the one real hazard is discrete — m = round(dv) picks the nearest
// AVERAGE image, and past ~half a cell of amplitude a farther atom could
// displace nearer, which overestimates and punches holes. hence the clamp.
// ---------------------------------------------------------------------------
vec3 orbit_dv(int i, vec3 f, vec3 ci){
    vec3 q;
    q.x = dot(u_r0[i].xyz, f) + u_r0[i].w;
    q.y = dot(u_r1[i].xyz, f) + u_r1[i].w;
    q.z = dot(u_r2[i].xyz, f) + u_r2[i].w;

    vec3 dv = q - u_motif;
    vec3 m  = round(dv);
    dv -= m;

    if (u_mod_on){
        vec3 tv = vec3(u_r0[i].w, u_r1[i].w, u_r2[i].w);
        vec3 w  = u_motif + m - tv;
        vec3 rq;
        rq.x = dot(u_r0[i].xyz, u_qvec);
        rq.y = dot(u_r1[i].xyz, u_qvec);
        rq.z = dot(u_r2[i].xyz, u_qvec);
        float th = TAU * (dot(rq, w) + dot(u_qvec, ci) + u_qphase);
        dv -= clamp(u_amp, vec3(-0.25), vec3(0.25)) * cos(th);
    }
    return dv;
}

float map_i(vec3 p, out int which){
    which = 0;
    float dr = fold_point(p);
    vec3 fp = p / u_cell;
    vec3 ci = floor(fp);
    vec3 f  = fp - ci;
    float best = 1e9;
    for (int i = 0; i < 48; i++){
        if (i >= u_nops) break;
        vec3 dv = orbit_dv(i, f, ci);
        float d = prim_sdf_disp(dv * u_cell, u_prim_r * u_cell);
        if (d < best){ best = d; which = i; }
    }
    return best / max(dr, 1e-6);
}
float map(vec3 p){ int w; return map_i(p, w); }

vec3 calc_normal(vec3 p){
    float e = 0.0015;
    vec2 k = vec2(1.0, -1.0);
    return normalize( k.xyy*map(p + k.xyy*e) + k.yyx*map(p + k.yyx*e)
                    + k.yxy*map(p + k.yxy*e) + k.xxx*map(p + k.xxx*e) );
}
float ao(vec3 p, vec3 n){
    float occ = 0.0, sca = 1.0;
    for (int i = 0; i < 5; i++){
        float h = 0.01 + 0.10 * float(i) / 4.0;
        occ += (h - map(p + n*h)) * sca;
        sca *= 0.85;
    }
    return clamp(1.0 - 2.0*occ, 0.0, 1.0);
}

void fragment(){
    vec2 res = u_res;
    vec2 off = vec2(0.0);
    if (u_aspect > 0.01){
        float cur = u_res.x / max(u_res.y, 1.0);
        if (cur > u_aspect){
            res.x = u_res.y * u_aspect;
            off.x = (u_res.x - res.x) * 0.5;
        } else {
            res.y = u_res.x / max(u_aspect, 0.01);
            off.y = (u_res.y - res.y) * 0.5;
        }
    }
    vec2 px = UV * u_res - off;
    bool inbox = (px.x >= 0.0 && px.y >= 0.0 && px.x <= res.x && px.y <= res.y);

    vec3 col = vec3(0.0);
    if (inbox){
        vec2 uv = (px / res) * 2.0 - 1.0;
        uv.x *= res.x / max(res.y, 1.0);
        float fl = 1.0 / tan(u_fov * 0.5 * DEG);
        vec3 rd = normalize(u_view * vec3(uv.x, -uv.y, -fl));
        vec3 ro = u_cam_pos;

        vec3 accum = vec3(1.0);
        bool done = false;
        float total = 0.0;

        for (int bnc = 0; bnc < 24; bnc++){
            if (bnc >= u_bounces || done) break;

            float t = 0.001;
            bool hit = false;
            int used = 0;
            for (int i = 0; i < 260; i++){
                vec3 p = ro + rd*t;
                float d = map(p);
                if (d < 0.0008*(total+t) + 0.0006){ hit = true; used = i; break; }
                t += d * u_relax;
                used = i;
                if (t > 60.0) break;
            }
            total += t;

            if (!hit){
                col += mix(u_bg*0.6, u_bg*1.8, smoothstep(-0.5, 0.6, rd.y)) * accum;
                done = true;
                break;
            }

            vec3 p = ro + rd*t;
            vec3 n = calc_normal(p);
            int w; map_i(p, w);
            vec3 L1 = normalize(u_light1), L2 = normalize(u_light2);
            vec3 H1 = normalize(L1-rd), H2 = normalize(L2-rd);
            float dif = 0.2 + 0.8*(0.5*clamp(dot(n,L1),0.0,1.0) + 0.5*clamp(dot(n,L2),0.0,1.0));
            float sp  = pow(clamp(dot(n,H1),0.0,1.0),50.0) + pow(clamp(dot(n,H2),0.0,1.0),50.0);
            float occ = ao(p, n);

            vec3 alb = u_base_col;
            if (u_color_mode == 1 && u_use_photo){
                // sample in motif-local space through the SAME orbit_dv the
                // geometry used — including the modulation offset — so the
                // texels ride the displaced atom instead of sliding off it
                vec3 lp = p;
                fold_point(lp);
                vec3 fp2 = lp / u_cell;
                vec3 ci2 = floor(fp2);
                vec3 lq  = orbit_dv(w, fp2 - ci2, ci2) * u_cell;

                float rr = u_prim_r * u_cell;
                float sc = 1.0 / max(rr * 2.0, 1e-4);
                vec3 an = pow(abs(normalize(lq + 1e-6)), vec3(4.0));
                an /= (an.x + an.y + an.z);
                float lod = clamp(log2(max(total,0.001)*2.0), 0.0, 8.0);
                vec3 cx = textureLod(u_photo, fract(lq.zy * sc * 0.5 + 0.5), lod).rgb;
                vec3 cy = textureLod(u_photo, fract(lq.xz * sc * 0.5 + 0.5), lod).rgb;
                vec3 cz = textureLod(u_photo, fract(lq.xy * sc * 0.5 + 0.5), lod).rgb;
                alb = cx*an.x + cy*an.y + cz*an.z;
            }
            else if (u_color_mode == 2){
                float fi = float(w) / max(float(u_nops), 1.0);
                alb = 0.5 + 0.5*cos(vec3(0.0, 2.1, 4.2) + fi*6.283);
            }

            vec3 shaded = alb * dif * occ + vec3(1.0) * sp * 0.35 * occ;

            if (u_crys_refl > 0.01){
                float cosi = clamp(dot(-rd, n), 0.0, 1.0);
                float fres = u_crys_refl + (1.0 - u_crys_refl) * pow(1.0 - cosi, u_fresnel);
                col += shaded * (1.0 - fres) * accum;
                accum *= u_metal * fres;
                rd = reflect(rd, n);
                ro = p + n * 0.004;
            } else {
                col += shaded * accum;
                done = true;
            }
        }

        vec2 vq = px / res - 0.5;
        col *= 1.0 - u_vign * smoothstep(0.35, 0.95, dot(vq,vq)*2.2);
        col = pow(max(col, 0.0), vec3(1.0/2.2));
    }
    COLOR = vec4(col, 1.0);
}