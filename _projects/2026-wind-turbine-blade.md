---
layout: project
title: Wind Turbine Blade Design (MAE 4272)
description: "Designed, 3D printed and wind tunnel tested a 6 inch SD7037 wind turbine blade. I owned the CAD and the structural checks."
technologies: [Fusion 360, MATLAB, Blade Element Momentum Theory, Python Finite Element Analysis, 3D Printing, Wind Tunnel Testing]
image: /assets/images/mae4272-blade-cover.png
imagealt: Fusion 360 model of our 6 inch SD7037 wind turbine blade, with the root blended into the keyhole mount
author: Davis Adams
published: true
---

<div style="clear: both;"></div>

*Group 3, Section 406, with Reggie Harris and Joshua DeLaney. MAE 4272 Fluids and Heat Transfer Laboratory, Cornell, Fall 2026.*

## Overview

Our team was asked to design, 3D print and wind tunnel test a small wind turbine blade for a rotor rig with tight limits: a 6 inch blade, under 2 inches of axial depth, a 2000 rpm rotor cap, a 0.245 inch keyhole mount, and a particle brake that can only take 5 oz in of torque. The goal was to capture as much power as possible over a realistic spread of wind (a Weibull distribution where most of the energy sits between 4 and 5.5 m/s), peak at a rotor speed we chose, and survive repeated tunnel runs without any damage.

## Design Process

Instead of hand picking a shape, we wrote a MATLAB script that built candidate blades for 10 airfoils and lengths from 2.5 to 6 inches. Each blade was split into 20 sections, every section was twisted to its best lift to drag angle, and blade element momentum theory gave torque and power from 0.5 to 11 m/s. Any design that went over the brake torque or our 27.5 MPa stress limit (half of Accura 25's flexural strength) got thrown out, and the rest were scored by power weighted by how often each wind speed actually happens. The SD7037 airfoil won at a 6° angle of attack, with the chord tapering from 1.63 to 0.51 inches and the twist going from 27.4° at the root to 1.6° at the tip, for a predicted 2.5 W near 4.75 m/s.

<img src="{{ "/assets/images/mae4272-chord-twist.png" | relative_url }}" alt="Chord and twist distributions along the blade" style="width: 100%;">

*Chord and twist along the blade. The root sees the wind coming in steep, so it needs a lot of twist, and the tip moves fast, so it sits almost flat.*

## My Part: CAD and Structural Checks

I owned the CAD and the structural checks. I built the blade in Fusion 360 from 15 stations between 1.45 and 7.00 inches of radius: at each station I scaled the airfoil by the chord, rotated it by the twist, stacked it on the 35 percent chord point, and lofted it all into one solid. I blended the root straight into the keyhole so the blade and mount are a single body with no joint to fail, and thickened the trailing edge so it would print cleanly. The final blade came out 5.985 inches long with 0.63 to 0.76 inches of axial depth, and it printed and fit the hub on the first try. For the structure, a Python finite element check at 1800 rpm and the worst case thrust at 6.5 m/s put the peak stress at 2.8 MPa at midspan, and a beam theory hand check agreed at 2.9 MPa, roughly ten times under our limit.

<img src="{{ "/assets/images/mae4272-blade-stress.png" | relative_url }}" alt="Von Mises stress on the blade at 1800 rpm and 6.5 m/s" style="width: 100%;">

*Stress at 1800 rpm and 6.5 m/s. The highest stress lands at midspan, not at the keyhole, which is what we wanted.*

## Testing and Results

We tested at 3, 5 and 6 m/s in the lab wind tunnel. The brake sets torque instead of speed, so at each wind speed we started with a light brake load, stepped it up, let the rotor settle, and logged speed and torque until it stalled, with power equal to rotor speed times brake torque. Peak power was 0.10 W at 3 m/s, 1.3 W at 5 m/s and 3.3 W at 6 m/s, which works out to power coefficients of 0.06, 0.18 and 0.25. Max brake torque was 2.2 oz in, under half the limit, and the blade had no visible damage after any run.

<img src="{{ "/assets/images/mae4272-power-curves.png" | relative_url }}" alt="Measured power versus rotor speed at 3, 5 and 6 m/s" style="width: 100%;">

*Measured power curves. The peaks shift to higher rpm as the wind picks up.*

## What I Took Away

The blade met every size and strength limit, but the power peaks landed at 1900 to 2300 rpm instead of our 1300 rpm target, and at 5 m/s we got about half of what the model predicted. The two big lessons were to let the model find the best rotor speed instead of picking it up front, and to use airfoil data at the low Reynolds numbers a blade this small actually sees, since our data started at 50,000 while the tip was closer to 10,000. A second version would center the design on the 2000 to 2500 rpm band, use finer brake steps so every peak gets measured, and add a repeated cycle fatigue test.

*Reggie led the optimization script and Joshua led the testing and data. I wrote this page with help from Claude, working from our team's final design report.*
