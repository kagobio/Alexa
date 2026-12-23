// Báscula de café v4 - rediseño: consola inclinada, plataforma con faldón (escurre fuera), tope de sobrecarga.
// Para el Hario V60 Termo acero inox. 800 ml (cuerpo ~135 mm). OpenSCAD 2021.01. NO impreso todavía: empieza por "panel" y "test_ajuste".
//
// pieza: base | carcasa | plataforma | tapa | anillos | separador | panel | cristal | brida_pantalla | pomo | boton | test_ajuste | todo
//        (solo para verlas/comprobar choques: x_celda x_pantalla x_encoder x_mx x_pcb x_esp x_hx x_bateria x_cargador x_interruptor x_zumbador)
pieza = "todo";
$fn = 64;

// ============ DATOS A VERIFICAR CON TUS PIEZAS REALES ============
pantalla_19 = true;            // true: 1,9" 170x320 (Waveshare); false: 1,47" 172x320 (DFRobot DFR0995)
disp_w = pantalla_19 ? 43.2 : 34.2;      // ventana. Área visible: 42,72 x 22,70 (1,9") / 33,8 x 19,1 (1,47")
disp_h = pantalla_19 ? 23.2 : 19.2;
disp_mod_l = pantalla_19 ? 51.2 : 44.5;  // contorno del módulo (fabricante)
disp_mod_w = pantalla_19 ? 27.3 : 19.5;
disp_t = 5;                    // ESTIMADO: grosor del módulo sin la regleta. MIDE.
enc_hole = 7.5;                // casquillo del encoder KY-040. MIDE.
mx_hole = 14.0;                // interruptor MX low profile. MIDE.
cell_L = 80; cell_w = 12.7; cell_h = 12.7;   // celda de barra de 5 kg. MIDE.
fix_holes = [6, 21]; free_holes = [5, 15];   // taladros M5 (extremo fijo) y M4 (extremo libre), distancia a su extremo. MIDE.
pcb_l = 70; pcb_w = 50; pcb_hx = 33; pcb_hy = 23;   // placa perforada 5x7 cm; semidistancias entre agujeros ESTIMADAS. MIDE.
esp_l = 55; esp_w = 28;        // ESTIMADO: ESP32 DevKit soldado a la placa (sin zócalo hembra: no cabría el USB)
hx_l = 34; hx_w = 21;          // ESTIMADO: módulo HX711
bat_l = 50; bat_w = 34; bat_t = 6;       // ESTIMADO: LiPo 603450
mod_l = 36; mod_w = 17; mod_t = 5;       // ESTIMADO: cargador + elevador 5 V
sw_l = 13.6; sw_h = 8.8;       // ESTIMADO: hueco del interruptor basculante mini KCD11 (marco ~15 x 10,5)
buz_d = 12;                    // zumbador pasivo de 12 mm (opcional)
// =================================================================

// --- Volumen general ---
W = 152; D = 188; R = 14;
base_t = 3; foot_h = 3; pared = 2.4;
ang = 22;                      // inclinación de la consola hacia el usuario
y_con = -51;                   // cara trasera de la consola
y_pl0 = -49;                   // borde delantero de la plataforma (2 mm de canal de desagüe)

// --- Celda, plataforma y laberinto antisalpicaduras ---
cell_angle = 135;              // extremo libre hacia atrás-izquierda; fijo hacia delante-derecha
boss = 4;
spacer = 5;                    // separador celda-plataforma. SU GROSOR AJUSTA EL TOPE: ver rim_gap
rim_gap = 0.8;                 // recorrido hasta el tope: la plataforma apoya en el brocal antes de romper la celda
plat_t = 5; tapa_t = 2.4;
skirt_t = 2.4; skirt_gap = 2; rim_t = 2;     // faldón | holgura | brocal
rim_h = 5;                     // altura del brocal sobre la cubierta
skirt_clear = 1.5;             // el faldón queda a 1,5 mm de la cubierta (nunca la toca: antes actúa el tope)
deck_t = 2.4;
rib_deep = 2; rib_w = 2.4;
peg_d = 5.4; peg_hole = 5.0; peg_len = 4;

zc = base_t + boss;            // base de la celda
zp = zc + cell_h + spacer;     // cara inferior de la plataforma
rim_z = zp - rim_gap;          // canto del brocal
deck_z = rim_z - rim_h;        // cubierta bajo el faldón
zt = zp + plat_t + tapa_t - 0.6;             // canto trasero de la consola
plat_w = W; plat_d = D/2 - y_pl0; cy = (D/2 + y_pl0)/2;
free_sp = free_holes[1] - free_holes[0];
free_mid = cell_L - (free_holes[0] + free_holes[1])/2;

// --- Consola (coordenadas locales: z=0 es la cara exterior inclinada) ---
yc = -72.5;
panel_w = 139; panel_h = 35; panel_t = 4; ledge = 2.5; ledge_t = 2;
enc_x = -(panel_w/2 - panel_h/2); btn_x = -enc_x;
glass_l = disp_w + 4.8; glass_w = disp_h + 4.8; glass_t = 1;      // cristal/acrílico de 1 mm enrasado
land_z = -2.4;                 // cara en la que apoya el módulo de pantalla
br_x = disp_mod_l/2 + 5;       // postes de la brida
pt = [[-36,14],[36,14],[-36,-14],[36,-14]];   // 4 tornillos M2x5 que sujetan el panel desde dentro

// --- Electrónica ---
pcb_x = 37; pcb_y = 57; pcb_lift = 3;
esp_x = 41.5; esp_y = 64; esp_z = base_t + pcb_lift + 1.6 + 2.5;  // cara inferior de la placa del ESP32
hx_x = -45; hx_y = 60;
bat_x = -43; bat_y = -29;
mod_x = -54.3; mod_y = 14; mod_wall = 1.6;
sw_y = 36; sw_z = 9.8;
buz_x = -16; buz_y = 74;
usb_w = 13; usb_h = 8;
nest_wall = 2; nest_wh = 4;

// --- Mandos ---
pomo_d = 26; pomo_h = 14; shaft_d = 6; shaft_flat = 4.6;
boton_d = 18; boton_h = 7;
ring_r = [22, 41, 60]; ring_w = 3; ring_in = 1; ring_out = 0.8;   // anillos rojos: encajan 1 mm y sobresalen 0,8

// ================= utilidades =================
module rr2(w,d,r) { offset(r) square([w-2*r,d-2*r],center=true); }
module rrect(w,d,h,r) { linear_extrude(h) rr2(w,d,r); }
module body2d() { rr2(W,D,R); }
module front2d() { offset(3) offset(delta=-3) intersection() { body2d(); translate([-W,-D]) square([2*W, D+y_con]); } }
module plat2d()  { offset(3) offset(delta=-3) intersection() { body2d(); translate([-W,y_pl0]) square([2*W, D]); } }   // en coordenadas globales
module below(off) { translate([0,y_con,zt]) rotate([ang,0,0]) translate([-200,-200,-400-off]) cube([400,400,400]); }
module on_panel() { translate([0,yc,zt+(yc-y_con)*tan(ang)]) rotate([ang,0,0]) children(); }
module cell_frame() { translate([0,cy,0]) rotate(cell_angle) translate([-free_mid,0,0]) children(); }
module capsula(g=0) { rr2(panel_w+2*g, panel_h+2*g, panel_h/2+g-0.01); }
module fillet_ext(h,f,n=8) {   // extrusión del hijo 2D (convexo) con el canto superior redondeado
  hull() { linear_extrude(h-f) children();
    for (i=[1:n]) { a=90*i/n; linear_extrude(h-f+f*sin(a)) offset(delta=-f*(1-cos(a))) children(); } }
}
function screw_pts() = [[-67.9,-85.9],[67.9,-85.9],[-70.4,-2],[70.4,-2],[-50,88.2],[50,88.2]];
function foot_pts() = [[-60,-78],[60,-78],[-60,78],[60,78]];
function peg_pts() = [for (x=[-60,60], y=[-55,55]) [x,y]];
module nest(l,w,lift,wall=2,wh=4) {
  translate([-l/2,-w/2,0]) cube([l,w,lift]);
  for (sg=[-1,1]) translate([-l/2, sg>0 ? w/2 : -w/2-wall, 0]) cube([l,wall,lift+wh]);
  translate([-l/2-wall,-w/2-wall,0]) cube([wall,w+2*wall,lift+wh]);
}

// ================= piezas =================
module base() {
  difference() {
    union() {
      translate([0,0,2.2]) mirror([0,0,1]) fillet_ext(2.2,1.2) body2d();
      translate([0,0,2.19]) linear_extrude(0.81) offset(delta=-0.8) body2d();          // junta de sombra
      translate([0,0,base_t-0.01]) cell_frame() translate([-2,-cell_w/2-2,0]) cube([fix_holes[1]+12,cell_w+4,boss+0.01]);
      for (p=foot_pts()) translate([p[0],p[1],-foot_h]) cylinder(d1=16,d2=18,h=foot_h+0.01);
      for (sx=[-1,1], sy=[-1,1]) translate([pcb_x+sx*pcb_hx,pcb_y+sy*pcb_hy,base_t-0.01]) cylinder(d=6,h=pcb_lift+0.01,$fn=32);
      translate([hx_x,hx_y,base_t-0.01]) rotate(180) nest(hx_l+0.4,hx_w+0.4,2,nest_wall,nest_wh);
      translate([bat_x,bat_y,base_t-0.01]) nest(bat_l+0.4,bat_w+0.4,1,nest_wall,bat_t-1);
      translate([mod_x,mod_y,base_t-0.01]) rotate(180) nest(mod_l+0.4,mod_w+0.4,1,mod_wall,mod_t);
      translate([buz_x,buz_y,base_t-0.01]) difference() { cylinder(d=buz_d+3.4,h=5); translate([0,0,-1]) cylinder(d=buz_d+0.4,h=8); }
    }
    for (sg=[-1,1]) {          // ranuras para bridas
      translate([hx_x-1.9, hx_y+sg*((hx_w+0.4)/2+nest_wall+1.5)-0.8,-1]) cube([3.8,1.6,base_t+2]);
      translate([bat_x-1.9,bat_y+sg*((bat_w+0.4)/2+nest_wall+1.5)-0.8,-1]) cube([3.8,1.6,base_t+2]);
      translate([mod_x-1.9,mod_y+sg*((mod_w+0.4)/2+mod_wall+1.5)-0.8,-1]) cube([3.8,1.6,base_t+2]);
    }
    cell_frame() for (p=fix_holes) translate([p,0,-1]) { cylinder(d=5.4,h=base_t+boss+3,$fn=32); cylinder(d=9.5,h=1+1.5,$fn=32); }
    for (p=screw_pts()) translate([p[0],p[1],-1]) { cylinder(d=3,h=base_t+2,$fn=24); cylinder(d=5.4,h=2,$fn=24); }
    for (sx=[-1,1], sy=[-1,1]) translate([pcb_x+sx*pcb_hx,pcb_y+sy*pcb_hy,1]) cylinder(d=1.7,h=8,$fn=20);
    for (p=foot_pts()) translate([p[0],p[1],-foot_h-1]) cylinder(d=12.6,h=2.2);        // alojamiento del taco de silicona de 12 mm
    for (i=[0:4]) translate([-33+i*5,mod_y-8,-1]) linear_extrude(base_t+2) rr2(2,14,0.99);   // ventilación junto al cargador
    for (i=[-1:1]) translate([buz_x+i*3.5,buz_y,-1]) linear_extrude(base_t+2) rr2(1.6,8,0.79); // salida de sonido
  }
}

module carcasa() {
  difference() {
    union() {
      difference() {
        cuerpo_ext();
        // cavidad: bajo la cubierta y bajo la consola
        intersection() { translate([0,0,-1]) linear_extrude(deck_z-deck_t+1) offset(delta=-pared) body2d(); below(panel_t+ledge_t); }
        intersection() { translate([0,0,-1]) linear_extrude(60) offset(delta=-pared) front2d(); below(panel_t+ledge_t); }
        translate([0,0,1]) linear_extrude(60) offset(delta=-(skirt_t+skirt_gap+rim_t)) plat2d();   // ventana de la plataforma
      }
      // columnas de los tornillos de la base
      intersection() {
        union() { for (p=screw_pts()) translate([p[0],p[1],base_t]) cylinder(d=p[1]>80?7:8,h=deck_z-base_t-1,$fn=32); }
        linear_extrude(60) body2d(); below(1.5);
      }
    }
    linear_extrude(base_t) square(400,center=true);
    for (p=screw_pts()) translate([p[0],p[1],base_t-1]) cylinder(d=2.2,h=9.5,$fn=20);
    on_panel() {
      translate([0,0,-panel_t]) linear_extrude(20) capsula(0.3);              // bolsillo del panel
      translate([0,0,-panel_t-ledge_t-0.5]) linear_extrude(10) difference() { capsula(-ledge); for (p=pt) translate(p) circle(d=7,$fn=32); }
      for (p=pt) translate([p[0],p[1],-20]) cylinder(d=2.3,h=20,$fn=20);
    }
    translate([W/2-6,esp_y,esp_z+1.6+1.6]) rotate([90,0,90]) linear_extrude(10) rr2(usb_w,usb_h,2);       // USB-C del ESP32 (derecha)
    translate([-W/2-4,mod_y,base_t+1+1.6+1.6]) rotate([90,0,90]) linear_extrude(8) rr2(usb_w,usb_h,2);     // USB-C de carga (izquierda)
    translate([-W/2-4,sw_y,sw_z]) rotate([90,0,90]) linear_extrude(8) square([sw_l,sw_h],center=true);     // interruptor (izquierda)
  }
}
module cuerpo_ext() {
  f = 2; n = 10;      // canto redondeado de 2 mm; ambos cuerpos son convexos
  hull() for (i=[0:n]) { a=90*i/n; intersection() { linear_extrude(deck_z) offset(delta=-f*(1-cos(a))) body2d(); below(f*(1-sin(a))); } }
  hull() for (i=[0:n]) { a=90*i/n; intersection() { linear_extrude(60) offset(delta=-f*(1-cos(a))) front2d(); below(f*(1-sin(a))); } }
  linear_extrude(rim_z) difference() {                                        // brocal: para el agua y hace de tope
    offset(delta=-(skirt_t+skirt_gap)) plat2d();
    offset(delta=-(skirt_t+skirt_gap+rim_t)) plat2d();
  }
}

module plataforma() {   // global en X/Y; z=0 en su cara inferior. Se imprime boca abajo, sin soportes.
  difference() {
    union() {
      fillet_ext(plat_t,1.6) plat2d();
      translate([0,0,-(rim_h-skirt_clear+rim_gap)]) linear_extrude(rim_h-skirt_clear+rim_gap+0.01) difference() { plat2d(); offset(delta=-skirt_t) plat2d(); }
      translate([0,cy,-rib_deep]) difference() {
        union() for (k=[-2,-1,1,2]) {
          translate([k*28-rib_w/2,-plat_d/2+10,0]) cube([rib_w,plat_d-20,rib_deep+0.01]);
          translate([-plat_w/2+10,k*28-rib_w/2,0]) cube([plat_w-20,rib_w,rib_deep+0.01]);
        }
        translate([0,0,-1]) cylinder(d=40,h=rib_deep+2);
        for (sx=[-1,1]) translate([sx*(plat_w/2),plat_d/2,-1]) cylinder(d=36,h=rib_deep+2);
      }
    }
    translate([0,cy,0]) {
      rotate(cell_angle) for (s=[-1,1]) translate([s*free_sp/2,0,-1]) { cylinder(d=4.4,h=20,$fn=28); translate([0,0,1+plat_t-2.5]) cylinder(d=8.4,h=10,$fn=32); }
      for (p=peg_pts()) translate([p[0],p[1],plat_t-peg_len-0.4]) cylinder(d=peg_hole,h=10,$fn=28);
    }
  }
}
module peg() { difference() {
    union() { cylinder(d1=peg_hole-0.4,d2=peg_d,h=1,$fn=28); translate([0,0,1]) cylinder(d=peg_d,h=peg_len-1,$fn=28); }
    translate([-0.4,-peg_d,-0.01]) cube([0.8,2*peg_d,peg_len*0.7]); translate([-peg_d,-0.4,-0.01]) cube([2*peg_d,0.8,peg_len*0.7]);
} }
module tapa() {   // global; z=0 en la cara superior de la plataforma. Se imprime boca abajo.
  difference() {
    fillet_ext(tapa_t,0.8,4) offset(delta=-3) plat2d();
    translate([0,cy,tapa_t-ring_in]) for (r=ring_r) difference() { cylinder(r=r+ring_w/2+0.1,h=5,$fn=160); translate([0,0,-1]) cylinder(r=r-ring_w/2-0.1,h=7,$fn=160); }
  }
  translate([0,cy,0]) for (p=peg_pts()) translate([p[0],p[1],-peg_len+0.01]) peg();   // punta hacia abajo
}
module anillos() { // TPU (o PETG) rojo; z=0 en el fondo de la ranura
  for (r=ring_r) rotate_extrude($fn=160) translate([r,0]) polygon([[-ring_w/2,0],[ring_w/2,0],[ring_w/2,ring_in+ring_out-0.5],[ring_w/2-0.5,ring_in+ring_out],[-ring_w/2+0.5,ring_in+ring_out],[-ring_w/2,ring_in+ring_out-0.5]]);
}
module separador() { difference() {
    hull() for (s=[-1,1]) translate([s*free_sp/2,0,0]) cylinder(d=cell_w-0.7,h=spacer,$fn=40);
    for (s=[-1,1]) translate([s*free_sp/2,0,-1]) cylinder(d=4.4,h=spacer+2,$fn=28);
} }

module panel() {   // lleva pantalla, encoder e interruptor: se cablea fuera de la caja. Se imprime con la cara vista en la cama.
  difference() {
    union() {
      translate([0,0,-panel_t]) linear_extrude(panel_t) capsula(0);
      for (s=[-1,1]) translate([s*br_x,0,land_z-disp_t]) cylinder(d=6,h=disp_t+land_z+panel_t+0.5,$fn=32);
    }
    translate([0,0,-10]) linear_extrude(20) rr2(disp_w,disp_h,1.5);
    translate([0,0,-glass_t]) linear_extrude(5) rr2(glass_l+0.3,glass_w+0.3,2.2);
    translate([0,0,-panel_t-10]) linear_extrude(panel_t+land_z+10) square([disp_mod_l+0.4,disp_mod_w+0.4],center=true);
    for (s=[-1,1]) translate([s*br_x,0,land_z-disp_t-1]) cylinder(d=1.7,h=disp_t+2.4,$fn=20);
    translate([enc_x,0,-10]) { cylinder(d=enc_hole,h=20,$fn=40); translate([0,0,2]) linear_extrude(6) rr2(16,16,1); }
    translate([btn_x,0,-10]) { linear_extrude(20) square(mx_hole,center=true); translate([0,0,2]) linear_extrude(6.5) rr2(17,17,1); }
    for (p=pt) translate([p[0],p[1],-panel_t-1]) cylinder(d=1.7,h=1+3,$fn=20);
  }
}
module cristal() { translate([0,0,-glass_t]) linear_extrude(glass_t) rr2(glass_l,glass_w,2); }
module brida_pantalla() { // z=0: cara que aprieta el módulo por detrás (cuerpo hacia -z)
  translate([0,0,-2.4]) difference() {
    linear_extrude(2.4) hull() for (s=[-1,1]) translate([s*br_x,0]) circle(d=9,$fn=32);
    for (s=[-1,1]) translate([s*br_x,0,-1]) cylinder(d=2.3,h=5,$fn=20);
  }
}
module pomo() {
  r = pomo_d/2; fl = 2.5;
  difference() {
    rotate_extrude($fn=96) polygon(concat([[0,0],[r,0]],[for (a=[0:10:90]) [r-fl+fl*cos(a),pomo_h-fl+fl*sin(a)]],[[0,pomo_h]]));
    for (i=[0:23]) rotate(i*15) translate([r+0.5,0,-1]) cylinder(d=2.2,h=pomo_h+2,$fn=20);
    translate([0,0,pomo_h-0.9+60]) sphere(r=60,$fn=120);
    translate([0,0,-1]) cylinder(d=12,h=4.6,$fn=48);
    translate([0,0,-1]) linear_extrude(12.5) difference() { circle(d=shaft_d+0.2,$fn=40); translate([shaft_flat-shaft_d/2+0.1,-5]) square(10); }
  }
}
module boton() { difference() {
    hull() { rrect(boton_d,boton_d,boton_h-2.5,4.5); translate([0,0,boton_h-2.5]) rrect(boton_d-2.4,boton_d-2.4,2.5,3.6); }
    translate([-2.075,-0.65,-1]) cube([4.15,1.3,6]); translate([-0.65,-2.075,-1]) cube([1.3,4.15,6]);
} }
module test_ajuste() {   // plantilla de la celda + marcos (HX711, cargador, interruptor). El panel se prueba imprimiendo "panel".
  difference() { rrect(cell_L+16,cell_w+10,3,3);
    translate([0,0,2]) linear_extrude(5) square([cell_L+0.6,cell_w+0.6],center=true);
    for (p=fix_holes) translate([-cell_L/2+p,0,-1]) cylinder(d=5.4,h=5,$fn=28);
    for (p=free_holes) translate([cell_L/2-p,0,-1]) cylinder(d=4.4,h=5,$fn=28); }
  translate([-48,16,0]) difference() { cube([hx_l+4.4,hx_w+4.4,4]); translate([2,2,1.2]) cube([hx_l+0.4,hx_w+0.4,5]); }
  translate([-6,16,0]) difference() { cube([mod_l+4.4,mod_w+4.4,4]); translate([2,2,1.2]) cube([mod_l+0.4,mod_w+0.4,5]); }
  translate([-48,-32,0]) difference() { cube([24,17,pared]); translate([12-sw_l/2,8.5-sw_h/2,-1]) cube([sw_l,sw_h,5]); }
}

// ================= piezas compradas (volumen aproximado: vista y choques) =================
module x_celda() { translate([0,0,zc]) cell_frame() difference() { translate([0,-cell_w/2,0]) cube([cell_L,cell_w,cell_h]);
  for (p=fix_holes) translate([p,0,-1]) cylinder(d=5,h=20,$fn=24); for (p=free_holes) translate([cell_L-p,0,-1]) cylinder(d=4,h=20,$fn=24);
  for (s=[-6,6]) translate([cell_L/2+s,-20,cell_h/2]) rotate([-90,0,0]) cylinder(d=8,h=40,$fn=32); } }
module x_pantalla() { on_panel() translate([-disp_mod_l/2,-disp_mod_w/2,land_z-disp_t]) cube([disp_mod_l,disp_mod_w,disp_t]); }
module x_encoder() { on_panel() translate([enc_x,0,0]) { translate([-6,-6.5,-8.5]) cube([12,13,6.5]); translate([-9.5,-13,-10.1]) cube([19,26,1.6]); translate([0,0,-2.1]) cylinder(d=7,h=7,$fn=32); translate([0,0,-2]) cylinder(d=6,h=12,$fn=32); } }
module x_mx() { on_panel() translate([btn_x,0,0]) { translate([-6.9,-6.9,-5]) cube([13.8,13.8,7.5]); translate([-7.5,-7.5,0]) cube([15,15,1]); } }
module x_pcb() { translate([pcb_x-pcb_l/2,pcb_y-pcb_w/2,base_t+pcb_lift]) { cube([pcb_l,pcb_w,1.6]);
  for (i=[0:4]) translate([5+i*13,3,1.6]) cube([10,6,9]); } }
module x_esp() { translate([esp_x-esp_l/2,esp_y-esp_w/2,esp_z]) { cube([esp_l,esp_w,1.6]); translate([4,5,1.6]) cube([25,18,3]); translate([esp_l-7,esp_w/2-4.5,1.6]) cube([7.5,9,3.2]);
  for (s=[1,esp_w-3.5]) translate([3,s,-2.5]) cube([esp_l-8,2.5,2.5]); } }
module x_hx() { translate([hx_x-hx_l/2,hx_y-hx_w/2,base_t+2]) { cube([hx_l,hx_w,1.6]); translate([12,6,1.6]) cube([10,6,1.6]); } }
module x_bateria() { translate([bat_x-bat_l/2,bat_y-bat_w/2,base_t+1]) cube([bat_l,bat_w,bat_t]); }
module x_cargador() { translate([mod_x-mod_l/2,mod_y-mod_w/2,base_t+1]) { cube([mod_l,mod_w,1.6]); translate([-0.5,mod_w/2-4.5,1.6]) cube([7.5,9,3.2]); translate([16,4,1.6]) cube([9,9,3]); } }
module x_interruptor() { translate([-W/2,sw_y,sw_z]) { translate([-1.6,-7.5,-5.2]) cube([1.6,15,10.4]); translate([-0.01,-sw_l/2+0.1,-sw_h/2+0.1]) cube([13,sw_l-0.2,sw_h-0.2]); translate([-3,-5,-3]) cube([2,10,6]); } }
module x_zumbador() { translate([buz_x,buz_y,base_t]) cylinder(d=buz_d,h=9,$fn=40); }

// ================= colocación =================
module P(n) {
  if (n=="base") base(); else if (n=="carcasa") carcasa();
  else if (n=="plataforma") translate([0,0,zp]) plataforma();
  else if (n=="tapa") translate([0,0,zp+plat_t]) tapa();
  else if (n=="anillos") translate([0,cy,zp+plat_t+tapa_t-ring_in]) anillos();
  else if (n=="separador") translate([0,cy,zc+cell_h]) rotate(cell_angle) separador();
  else if (n=="panel") on_panel() panel(); else if (n=="cristal") on_panel() cristal();
  else if (n=="brida_pantalla") on_panel() translate([0,0,land_z-disp_t]) brida_pantalla();
  else if (n=="pomo") on_panel() translate([enc_x,0,0.5]) pomo();
  else if (n=="boton") on_panel() translate([btn_x,0,2.6]) boton();
  else if (n=="x_celda") x_celda(); else if (n=="x_pantalla") x_pantalla(); else if (n=="x_encoder") x_encoder(); else if (n=="x_mx") x_mx();
  else if (n=="x_pcb") x_pcb(); else if (n=="x_esp") x_esp(); else if (n=="x_hx") x_hx(); else if (n=="x_bateria") x_bateria();
  else if (n=="x_cargador") x_cargador(); else if (n=="x_interruptor") x_interruptor(); else if (n=="x_zumbador") x_zumbador();
}
montada = false;   // true: exporta la pieza en su posición de montaje (para choques y visor)
if (pieza=="todo") {
  color("#e8e8e8") { P("base"); P("carcasa"); } color("#f2efe6") { P("plataforma"); P("tapa"); } color("#d62d2d") P("anillos");
  color("#1a1a1a") P("panel"); color("#0c1020") P("cristal"); color("#f5c518") P("pomo"); color("#2a6fdb") P("boton");
  color("#b8bec4") P("x_celda"); color("#8a8f96") P("separador");
}
else if (montada) P(pieza);
// orientación de impresión
else if (pieza=="base") translate([0,0,foot_h]) base();
else if (pieza=="carcasa") translate([0,0,-base_t]) carcasa();
else if (pieza=="plataforma") translate([0,0,plat_t]) rotate([180,0,0]) translate([0,-cy,0]) plataforma();
else if (pieza=="tapa") translate([0,0,tapa_t]) rotate([180,0,0]) translate([0,-cy,0]) tapa();
else if (pieza=="anillos") anillos();
else if (pieza=="separador") separador();
else if (pieza=="panel") rotate([180,0,0]) panel();
else if (pieza=="cristal") translate([0,0,glass_t]) cristal();
else if (pieza=="brida_pantalla") translate([0,0,2.4]) brida_pantalla();
else if (pieza=="pomo") pomo();
else if (pieza=="boton") boton();
else if (pieza=="test_ajuste") test_ajuste();
