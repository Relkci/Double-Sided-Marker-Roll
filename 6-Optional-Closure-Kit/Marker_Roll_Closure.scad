// Roll closure for the existing articulated acrylic marker holder.
// All dimensions in mm. Chain X, marker/pin axis Y, print bed Z=0.
// Select adapter_fork, adapter_single, or strap_buckle.
part="adapter_fork";
$fn=80;
pitch=23.5;
base_h=2.6;
hinge_z=3.5;
hinge_r=3.45;
bore_d=3.35;
knuckle_end=15;
male_half=5.55;
fork_inner=6.00;

// Hinge profile copied from Marker_Holder_11_95.scad, unchanged.
module prism_y(y0,y1) {
    translate([0,y1,0]) rotate([90,0,0]) linear_extrude(height=y1-y0,convexity=6) children();
}
module teardrop(r) {
    union() {
        circle(r=r);
        polygon([[-r/sqrt(2),r/sqrt(2)],[0,r*sqrt(2)],[r/sqrt(2),r/sqrt(2)]]);
    }
}
module knuckle(side,y0,y1){
    hx=side*pitch/2;
    prism_y(y0,y1) difference(){
        hull(){
            translate([hx,hinge_z]) circle(r=hinge_r);
            translate([min(side*4.2,hx),0]) square([abs(hx-side*4.2),1.1]);
            translate([side*4.2-0.65,0]) square([1.3,base_h]);
        }
        translate([hx,hinge_z]) teardrop(bore_d/2);
    }
}

module rounded_rect(w,l,r) {
    hull() for(x=[-w/2+r,w/2-r],y=[-l/2+r,l/2-r]) translate([x,y]) circle(r=r,$fn=36);
}
module rr_layer(w,l,r,z) {
    translate([0,0,z]) linear_extrude(.02) rounded_rect(w,l,r);
}
// Rounds in plane and small bevels on the top and underside of strap openings.
module bevel_plate(w,l,r,h,c=.4){
    hull(){
        rr_layer(w-2*c,l-2*c,r-c,0);
        rr_layer(w,l,r,c);
        rr_layer(w,l,r,h-c-.02);
        rr_layer(w-2*c,l-2*c,r-c,h-.02);
    }
}
module strap_slot(w=5,l=23,h=3.4,c=.55){
    union(){
        translate([0,0,-.1]) linear_extrude(h+.2) rounded_rect(w,l,1.5);
        hull(){
            rr_layer(w+2*c,l+2*c,1.5+c,-.04);
            rr_layer(w,l,1.5,c);
        }
        hull(){
            rr_layer(w,l,1.5,h-c-.02);
            rr_layer(w+2*c,l+2*c,1.5+c,h+.04);
        }
    }
}
// Positive-X hinge; plate extends towards negative X. The fork version mirrors
// ONLY the plate; the original negative-X fork is retained unchanged.
module anchor_plate(){
    difference(){
        translate([-5.6,0,0]) bevel_plate(24.8,38,3.2,3.4);
        for(x=[-12.5,-3.5]) translate([x,0,0]) strap_slot();
    }
}
module adapter(fork=false){
    union(){
        if(fork){
            mirror([1,0,0]) anchor_plate();
            knuckle(-1,-knuckle_end,-fork_inner);
            knuckle(-1,fork_inner,knuckle_end);
        } else {
            anchor_plate();
            knuckle(1,-male_half,male_half);
        }
    }
}
// Optional three-bar friction slider, for nominal 15-20mm flat webbing.
// Use a fixed/sewn loop or other anchor plus a doubled-back returning tail.
// Smooth webbing/leather can slip: use hook-and-loop as primary retention.
module buckle(){
    difference(){
        bevel_plate(24,34,3.4,3.8,.45);
        for(x=[-4.75,4.75]) translate([x,0,0]) strap_slot(5.5,23,3.8,.55);
    }
}
if(part=="adapter_fork") adapter(true);
else if(part=="adapter_single") adapter(false);
else if(part=="strap_buckle") buckle();
