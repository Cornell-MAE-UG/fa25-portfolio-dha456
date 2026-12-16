---
layout: project
title: Wind Turbine Blade Design (MAE 4272)
description: "My team designed, 3D printed and wind tunnel tested a 6 inch wind turbine blade, and I owned the CAD and the structural checks."
technologies: [Fusion 360, MATLAB, Blade Element Momentum Theory, Python Finite Element Analysis, 3D Printing, Wind Tunnel Testing]
image: /assets/images/mae4272-blade-cover.png
imagealt: Fusion 360 model of our 6 inch SD7037 wind turbine blade, with the root blended into the keyhole mount
author: Davis Adams
published: true
---

<div style="clear: both;"></div>

*Group 3, Section 406, with Reggie Harris and Joshua DeLaney, for MAE 4272 Fluids and Heat Transfer Laboratory at Cornell, Fall 2026.*

## Overview

For our final lab project, my team had to design a small wind turbine blade, 3D print it, and test it in the wind tunnel. The rig came with a lot of limits. The blade could only be 6 inches long and under 2 inches deep, the rotor couldn't go past 2000 rpm, it had to lock into a 0.245 inch keyhole on the hub, and the brake loading it could only take about 5 oz in of torque. We wanted to pull as much power as we could out of the wind it would actually see, which is mostly between 4 and 5.5 m/s, peak at a rotor speed we picked, and not break after a bunch of runs.

## How We Designed It

Instead of guessing at a shape, we wrote a MATLAB script that built a ton of blades for us. It tried 10 different airfoils and lengths from 2.5 to 6 inches, split each blade into 20 slices, and twisted every slice so it hit the wind at its best lift to drag angle. Then it used blade element momentum theory to get the torque and power from 0.5 to 11 m/s. Anything that went over the brake's torque limit or our 27.5 MPa stress limit (half of what the Accura 25 resin can take) got thrown out, and the rest got scored on power weighted by how often each wind speed actually happens. The SD7037 airfoil won. It sits at a 6° angle of attack, the chord shrinks from 1.63 inches at the root to 0.51 at the tip, the twist goes from 27.4° down to 1.6°, and the model predicted about 2.5 W near 4.75 m/s.

<img src="{{ "/assets/images/mae4272-chord-twist.png" | relative_url }}" alt="Chord and twist distributions along the blade" style="width: 100%;">

*The root moves slow, so the wind hits it steep and it needs a lot of twist. The tip moves fast, so it sits almost flat.*

## What I Worked On

My part was the CAD and making sure the blade wouldn't break. I built it in Fusion 360 from 15 cross sections between 1.45 and 7 inches out from the center. At each one I scaled the airfoil to the right chord, rotated it by the twist, lined them all up at 35 percent of the chord, and lofted everything into one solid. I blended the root straight into the keyhole so the blade and the mount are one piece with no joint to snap, and I thickened the trailing edge so it would print clean. The final blade came out 5.985 inches long and 0.63 to 0.76 inches deep, and it printed and fit the hub on the first try. For strength, I ran a Python finite element model at 1800 rpm with the worst thrust at 6.5 m/s and got a peak stress of 2.8 MPa in the middle of the blade. A beam theory hand calc gave 2.9 MPa, so the two agreed, and we were about ten times under our limit.

<img src="{{ "/assets/images/mae4272-blade-stress.png" | relative_url }}" alt="Von Mises stress on the blade at 1800 rpm and 6.5 m/s" style="width: 100%;">

*The highest stress shows up in the middle of the blade, not at the keyhole, which is exactly where we wanted it.*

## Testing

We ran it in the wind tunnel at 3, 5 and 6 m/s. The brake controls torque, not speed, so at each wind speed we started with a light load, bumped it up step by step, let the rotor settle, and logged the speed and torque until it stalled. Power is just rotor speed times torque. We peaked at 0.10 W at 3 m/s, 1.3 W at 5 m/s and 3.3 W at 6 m/s, which works out to power coefficients of 0.06, 0.18 and 0.25. The most torque we ever put on the brake was 2.2 oz in, less than half the limit, and the blade showed no damage after any run.

<img src="{{ "/assets/images/mae4272-power-curves.png" | relative_url }}" alt="Measured power versus rotor speed at 3, 5 and 6 m/s" style="width: 100%;">

*Our measured power curves. As the wind picks up, the peak moves to higher rpm.*

## What I Took Away

The blade hit every size and strength limit, but the power peaked at 1900 to 2300 rpm instead of the 1300 rpm we designed for, and at 5 m/s we got about half of what the model said. Looking back, we picked 1300 rpm before the model could tell us where the best speed really was, and the airfoil data we used was measured at bigger Reynolds numbers than a blade this small actually sees. If I did it again, I'd let the model pick the rotor speed, use airfoil data that matches a small blade, take smaller brake steps so we actually catch every peak, and run a repeated test to check fatigue.

*Reggie led the optimization script and Josh led the testing and data. I wrote this page with Claude's help, working from our team's final design report.*
