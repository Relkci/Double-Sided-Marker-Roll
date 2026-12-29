// Modular roll-up acrylic marker holder, millimeters.
// Select part below or override with openscad -D 'part="..."'.
// Link axis: Y (parallel to marker), chain grows along X, clips open +Z.
part = "end_petg_fork"; // end_petg_fork, end_petg_single, end_pla_fork, end_pla_single, link_petg, link_pla, wall_mount, pin, test_petg, test_pla, hinge_test
$fn = 80;
pitch = 23.5;
barrel_d = 11.35;  // smallest test coupon, selected for this revision
clip_z = 8.65;
clip_width = 9.5;
clip_spacing = 60;
base_w = 11;
base_l = 76;
base_h = 2.6;
hinge_z = 3.5;
hinge_r = 3.45;
bore_d = 3.35;
// 30 mm total hinge span; 0.45 mm axial gap between knuckles.
knuckle_end = 15;
male_half = 5.55;
fork_inner = 6.00;

module prism_y(y0,y1) {
    translate([0,y1,0]) rotate([90,0,0]) linear_extrude(height=y1-y0,convexity=6) children();
}
module rounded_rect(w,l,r) {
    hull() for(x=[-w/2+r,w/2-r], y=[-l/2+r,l/2-r]) translate([x,y]) circle(r=r,$fn=36);
}
// Self-supporting 45-degree roof over horizontal pin bore.
module teardrop(r) {
    union() {
        circle(r=r);
        polygon([[-r/sqrt(2),r/sqrt(2)],[0,r*sqrt(2)],[r/sqrt(2),r/sqrt(2)]]);
    }
}
module ring_profile(d,wall,gap) {
    ri=d/2; ro=ri+wall; rm=(ri+ro)/2;
    // Angular limits set by rounded tips, not by the inner arc alone.
    a=asin((gap+wall)/(2*rm));
    n=120;
    union(){
        polygon(concat([for(i=[0:n]) let(t=a+(360-2*a)*i/n) [ro*sin(t),clip_z+ro*cos(t)]],
                       [for(i=[n:-1:0]) let(t=a+(360-2*a)*i/n) [ri*sin(t),clip_z+ri*cos(t)]]));
        for(s=[-1,1]) translate([s*rm*sin(a),clip_z+rm*cos(a)]) circle(r=wall/2,$fn=36);
    }
}
module clip(y,d,wall,gap){
    prism_y(y-clip_width/2,y+clip_width/2) ring_profile(d,wall,gap);
}
module knuckle(side,y0,y1){
    hx=side*pitch/2;
    prism_y(y0,y1) difference(){
        hull(){
            translate([hx,hinge_z]) circle(r=hinge_r);
            // Broad root that overlaps central base, and reaches print bed.
            translate([min(side*4.2,hx),0]) square([abs(hx-side*4.2),1.1]);
            translate([side*4.2-0.65,0]) square([1.3,base_h]);
        }
        translate([hx,hinge_z]) teardrop(bore_d/2);
    }
}
module hinges(){
    knuckle(1,-male_half,male_half);
    knuckle(-1,-knuckle_end,-fork_inner);
    knuckle(-1,fork_inner,knuckle_end);
}
module spine(){
    linear_extrude(base_h) rounded_rect(base_w,base_l,2);
}
// keep: 0 = both hinges; -1 = fork only; +1 = single center knuckle only.
module link(pla=false, keep=0){
    wall=pla?1.5:1.65; gap=pla?10.65:10.0;
    union(){
        spine();
        for(y=[-clip_spacing/2,clip_spacing/2]) clip(y,barrel_d,wall,gap);
        if(keep==0 || keep==1) knuckle(1,-male_half,male_half);
        if(keep==0 || keep==-1) {
            knuckle(-1,-knuckle_end,-fork_inner);
            knuckle(-1,fork_inner,knuckle_end);
        }
    }
}
module keyhole(){
    // Center admits <=8.3 mm head; both directions have a 4.5 mm shank slot.
    union(){
        circle(d=8.8);
        hull() for(x=[-6,6]) translate([x,0]) circle(d=4.5);
    }
}
module wall_mount(){
    difference(){
        union(){
            linear_extrude(3.2) rounded_rect(19,84,3);
            hinges();
        }
        for(y=[-30,30]) translate([0,y,-0.5]) linear_extrude(5) keyhole();
    }
}
// Pin built on its side; flat underside, two flexible split-tip tines.
// Print PETG if available. PLA+ variant is same geometry but less forgiving.
module pin_cyl(y0,y1,r0,r1){
    translate([0,y0,1.18]) rotate([-90,0,0]) cylinder(h=y1-y0,r1=r0,r2=r1,$fn=64);
}
module pin(){
    difference(){
        intersection(){
            union(){
                pin_cyl(-2.2,0.15,2.65,2.65);
                pin_cyl(0,30.75,1.45,1.45);
                pin_cyl(30.65,31.2,1.45,1.85);
                pin_cyl(31.2,34.0,1.85,1.05);
            }
            translate([-5,-3,0]) cube([10,40,7]);
        }
        translate([-0.35,25.0,-0.5]) cube([0.70,10,6]);
    }
}
module test(pla=false){
    // Left to right: 11.35, 11.65, 11.95 mm bores. Same gap as production.
    // Separate pads (joined by low bridges). The smallest (left) is the production fit.
    wall=pla?1.5:1.65; gap=pla?10.65:10.0;
    union(){
        for(i=[0:2]) translate([(i-1)*20,0,0]) {
            linear_extrude(base_h) rounded_rect(12,13,1.5);
            clip(0,11.35+i*0.30,wall,gap);
        }
        translate([-20,-6,0]) cube([40,2,1]);
    }
}
module hinge_test(){
    // Two short link stubs; print as two loose pieces then join with a pin.
    for(x=[-17,17]) translate([x,0,0]) union(){
        linear_extrude(base_h) rounded_rect(base_w,34,1.5);
        if(x<0) knuckle(1,-male_half,male_half);
        else {knuckle(-1,-knuckle_end,-fork_inner);knuckle(-1,fork_inner,knuckle_end);}
    }
}
if(part=="end_petg_fork") link(false,-1);
else if(part=="end_petg_single") link(false,1);
else if(part=="end_pla_fork") link(true,-1);
else if(part=="end_pla_single") link(true,1);
else if(part=="link_petg") link(false);
else if(part=="link_pla") link(true);
else if(part=="wall_mount") wall_mount();
else if(part=="pin") pin();
else if(part=="test_petg") test(false);
else if(part=="test_pla") test(true);
else if(part=="hinge_test") hinge_test();
// Optional print plates, laid out with 4 mm or more clearance.
if(part=="plate8_petg" || part=="plate8_pla")
    for(ix=[0:3],iy=[0:1]) translate([ix*35,iy*81,0]) link(part=="plate8_pla");
if(part=="pins8") for(ix=[0:7]) translate([ix*8,0,0]) pin();
