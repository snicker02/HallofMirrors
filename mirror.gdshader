shader_type canvas_item;

const float DEG = 0.01745329252;

uniform vec2  u_res = vec2(1280.0, 800.0);
uniform mat3  u_view;
uniform vec3  u_cam_pos = vec3(0.0, 0.0, 0.0);
uniform float u_fov = 75.0;
uniform float u_aspect = 0.0;   // 0 = free, else target w/h

uniform sampler2D u_photo : source_color, filter_linear_mipmap, hint_default_black;
uniform bool  u_use_photo = true;

// ---- mirror ring ----
uniform int   u_sides   : hint_range(2, 12) = 3;
uniform float u_radius  : hint_range(0.5, 6.0) = 2.0;
uniform float u_tilt    : hint_range(-45.0, 45.0) = 0.0;
uniform float u_spin    : hint_range(-180.0, 180.0) = 0.0;
uniform bool  u_ring_on = true;
uniform bool  u_floor_on = true;
uniform bool  u_ceil_on  = false;
uniform float u_height  : hint_range(0.5, 8.0) = 3.0;

// ---- spherical mirror ----
uniform bool  u_ball_on     = true;
uniform vec3  u_ball_pos    = vec3(0.0, 0.0, 0.0);
uniform float u_ball_r      : hint_range(0.1, 3.0) = 0.7;
uniform bool  u_ball_inside = false;
uniform bool  u_facet_on    = false;
uniform float u_facet_n     : hint_range(2.0, 24.0) = 8.0;

// ---- cylinder mirror ----
uniform bool  u_cyl_on     = false;
uniform float u_cyl_r      : hint_range(0.1, 3.0) = 0.5;
uniform vec2  u_cyl_pos    = vec2(0.0, 0.0);
uniform bool  u_cyl_inside = false;

// ---- torus mirror ----
uniform bool  u_tor_on = false;
uniform float u_tor_R  : hint_range(0.3, 3.0) = 1.2;
uniform float u_tor_r  : hint_range(0.05, 1.0) = 0.3;

// ---- cone mirror ----
uniform bool  u_cone_on  = false;
uniform float u_cone_ang : hint_range(5.0, 80.0) = 30.0;
uniform float u_cone_h   : hint_range(0.5, 4.0) = 2.0;

uniform int   u_bounces : hint_range(1, 48) = 24;

// ---- surface ----
uniform float u_reflect : hint_range(0.0, 1.0) = 0.95;
uniform vec3  u_metal   : source_color = vec3(0.95, 0.96, 1.0);
uniform float u_fresnel : hint_range(0.0, 5.0) = 2.0;
uniform float u_spec    : hint_range(0.0, 2.0) = 0.6;
uniform float u_lodbias : hint_range(0.5, 8.0) = 2.0;

// ---- content ----
uniform int   u_objects     : hint_range(0, 8) = 5;
uniform float u_obj_size    : hint_range(0.05, 1.0) = 0.3;
uniform float u_obj_reflect : hint_range(0.0, 1.0) = 0.4;
uniform float u_seed        : hint_range(0.0, 100.0) = 7.0;

uniform float u_vign : hint_range(0.0, 1.0) = 0.25;
uniform vec3  u_bg   : source_color = vec3(0.02, 0.03, 0.05);
uniform vec3  u_light1 = vec3(0.4, 0.8, 0.3);
uniform vec3  u_light2 = vec3(-0.5, 0.6, -0.4);

mat2 rot2(float a){ float c=cos(a),s=sin(a); return mat2(vec2(c,s),vec2(-s,c)); }
float hash(float n){ return fract(sin(n*127.1 + u_seed)*43758.5453); }
vec3 hash3(float n){ return vec3(hash(n), hash(n+1.7), hash(n+3.3)); }

// ---------------------------------------------------------------
// mirror set — all real reflective surfaces, exact analytic normals
// ---------------------------------------------------------------
float mirror_sdf(vec3 p, out vec3 mn){
    float best = 1e9;
    mn = vec3(0,1,0);

    // flat mirror ring
    if (u_ring_on){
        int n = int(max(float(u_sides), 2.0));
        for (int i = 0; i < 12; i++){
            if (i >= n) break;
            float a = TAU * float(i) / float(n) + u_spin * DEG;
            vec3 nrm = vec3(cos(a), 0.0, sin(a));
            float tl = u_tilt * DEG;
            nrm = normalize(vec3(nrm.x * cos(tl), sin(tl), nrm.z * cos(tl)));
            float d = u_radius - dot(p, nrm);
            if (d < best){ best = d; mn = -nrm; }
        }
    }

    if (u_floor_on){
        float d = p.y + u_height * 0.5;
        if (d < best){ best = d; mn = vec3(0,1,0); }
    }
    if (u_ceil_on){
        float d = u_height * 0.5 - p.y;
        if (d < best){ best = d; mn = vec3(0,-1,0); }
    }

    // spherical mirror (witch ball) — optionally faceted
    if (u_ball_on){
        vec3 dz = p - u_ball_pos;
        float l = length(dz);
        float d; vec3 bn;
        if (u_ball_inside){
            d = u_ball_r - l;
            bn = (l > 1e-5) ? -dz / l : vec3(0,1,0);
        } else {
            d = l - u_ball_r;
            bn = (l > 1e-5) ?  dz / l : vec3(0,1,0);
        }
        if (u_facet_on){
            bn = normalize(floor(bn * u_facet_n + 0.5) / u_facet_n + 1e-6);
        }
        if (d < best){ best = d; mn = bn; }
    }

    // cylinder mirror
    if (u_cyl_on){
        vec2 dz = p.xz - u_cyl_pos;
        float l = length(dz);
        float d; vec3 cn;
        if (u_cyl_inside){
            d = u_cyl_r - l;
            cn = (l > 1e-5) ? normalize(vec3(-dz.x, 0.0, -dz.y)) : vec3(1,0,0);
        } else {
            d = l - u_cyl_r;
            cn = (l > 1e-5) ? normalize(vec3(dz.x, 0.0, dz.y)) : vec3(1,0,0);
        }
        if (d < best){ best = d; mn = cn; }
    }

    // torus mirror
    if (u_tor_on){
        float rr = length(p.xz);
        vec2 q2 = vec2(rr - u_tor_R, p.y);
        float d = length(q2) - u_tor_r;
        if (d < best){
            best = d;
            vec3 axis = (rr > 1e-5) ? vec3(p.x, 0.0, p.z) / rr : vec3(1,0,0);
            vec3 ring = axis * u_tor_R;
            vec3 tn = p - ring;
            mn = (length(tn) > 1e-5) ? normalize(tn) : vec3(0,1,0);
        }
    }

    // cone mirror
    if (u_cone_on){
        float a = u_cone_ang * DEG;
        vec2 c = vec2(sin(a), cos(a));
        float rr = length(p.xz);
        vec2 q2 = vec2(rr, p.y);
        float d = max(dot(c, q2), -q2.y - u_cone_h);
        if (d < best){
            best = d;
            vec3 rad = (rr > 1e-5) ? vec3(p.x, 0.0, p.z)/rr : vec3(1,0,0);
            mn = normalize(rad * c.y - vec3(0,1,0) * c.x);
        }
    }

    return best;
}

// ---------------------------------------------------------------
// content — the objects that get reflected
// ---------------------------------------------------------------
float content_sdf(vec3 p, float t, out vec3 alb, out float refl){
    alb = vec3(0.6);
    refl = u_obj_reflect;
    float best = 1e9;
    float lod = clamp(log2(max(t, 0.001) * u_lodbias), 0.0, 8.0);

    for (int i = 0; i < 8; i++){
        if (i >= u_objects) break;
        float fi = float(i);
        vec3 h = hash3(fi * 11.3);
        vec3 c = vec3(
            (h.x - 0.5) * u_radius * 1.2,
            (h.y - 0.5) * u_height * 0.6,
            (h.z - 0.5) * u_radius * 1.2
        );
        float sz = u_obj_size * (0.6 + 0.8 * hash(fi * 5.1));
        vec3 q = p - c;
        float d;
        if (hash(fi * 3.7) > 0.5){
            d = length(q) - sz;
        } else {
            vec3 b = abs(q) - vec3(sz * 0.8);
            d = length(max(b, 0.0)) + min(max(b.x, max(b.y, b.z)), 0.0) - 0.02;
        }
        if (d < best){
            best = d;
            if (u_use_photo){
                vec3 nq = normalize(q + 1e-6);
                vec3 an = abs(nq);
                an = pow(an, vec3(6.0));
                an /= (an.x + an.y + an.z);
                vec2 uvx = q.zy / (sz * 2.0) * 0.5 + 0.5;
                vec2 uvy = q.xz / (sz * 2.0) * 0.5 + 0.5;
                vec2 uvz = q.xy / (sz * 2.0) * 0.5 + 0.5;
                vec3 cx = textureLod(u_photo, fract(uvx + h.xy), lod).rgb;
                vec3 cy = textureLod(u_photo, fract(uvy + h.xy), lod).rgb;
                vec3 cz = textureLod(u_photo, fract(uvz + h.xy), lod).rgb;
                alb = cx*an.x + cy*an.y + cz*an.z;
            } else {
                alb = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + fi * 1.3);
            }
        }
    }
    return best;
}

vec3 content_normal(vec3 p, float t){
    float e = 0.0015;
    vec3 a; float r;
    float b  = content_sdf(p, t, a, r);
    float bx = content_sdf(p + vec3(e,0,0), t, a, r);
    float by = content_sdf(p + vec3(0,e,0), t, a, r);
    float bz = content_sdf(p + vec3(0,0,e), t, a, r);
    vec3 g = vec3(bx-b, by-b, bz-b);
    float gl = length(g);
    return gl > 1e-6 ? g / gl : vec3(0,1,0);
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

        for (int bnc = 0; bnc < 48; bnc++){
            if (bnc >= u_bounces || done) break;
            float t = 0.02;
            bool hitc = false, hitm = false;
            vec3 mn = vec3(0,1,0), alb = vec3(0.5);
            float refl = 0.0;
            for (int i = 0; i < 180; i++){
                vec3 p = ro + rd * t;
                vec3 cn; float cr;
                float dc = content_sdf(p, total + t, cn, cr);
                vec3 mnl; float dm = mirror_sdf(p, mnl);
                float d = min(dc, dm);
                if (d < 0.001 + 0.0008 * (total + t)){
                    if (dc < dm){ hitc = true; alb = cn; refl = cr; }
                    else { hitm = true; mn = mnl; }
                    ro = p; break;
                }
                t += d;
                if (t > 80.0) break;
            }
            total += t;

            if (hitc){
                vec3 nrm = content_normal(ro, total);
                vec3 L1 = normalize(u_light1), L2 = normalize(u_light2);
                vec3 H1 = normalize(L1 - rd), H2 = normalize(L2 - rd);
                float dif = 0.25 + 0.75*(0.5*clamp(dot(nrm,L1),0.0,1.0)
                                       + 0.5*clamp(dot(nrm,L2),0.0,1.0));
                float sp = pow(clamp(dot(nrm,H1),0.0,1.0), 50.0)
                         + pow(clamp(dot(nrm,H2),0.0,1.0), 50.0);
                vec3 shaded = alb * dif + vec3(1.0) * sp * u_spec;
                if (refl > 0.01){
                    col += shaded * (1.0 - refl) * accum;
                    accum *= refl;
                    rd = reflect(rd, nrm);
                    ro += nrm * 0.004;
                } else {
                    col += shaded * accum;
                    done = true;
                }
            }
            else if (hitm){
                vec3 n = normalize(mn);
                float ci = clamp(dot(-rd, n), 0.0, 1.0);
                float fres = u_reflect + (1.0 - u_reflect) * pow(1.0 - ci, u_fresnel);
                vec3 r = reflect(rd, n);
                float g1 = pow(clamp(dot(r, normalize(u_light1)), 0.0, 1.0), 150.0);
                float g2 = pow(clamp(dot(r, normalize(u_light2)), 0.0, 1.0), 150.0);
                col += (g1 + g2) * u_spec * accum;
                accum *= u_metal * fres;
                rd = r;
                ro += n * 0.004;
            }
            else { col += u_bg * accum; done = true; }
        }

        vec2 vq = px / res - 0.5;
        col *= 1.0 - u_vign * smoothstep(0.35, 0.95, dot(vq, vq)*2.2);
        col = pow(max(col, 0.0), vec3(1.0/2.2));
    }
    COLOR = vec4(col, 1.0);
}