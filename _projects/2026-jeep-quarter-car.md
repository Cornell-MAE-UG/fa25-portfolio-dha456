---
layout: project
title: Jeep Cherokee Quarter Car Suspension
description: "My Jeep, Jennifer, is a car I care a lot about, so I decided to model her for my final System Dynamics project."
technologies: [MATLAB, Python, State Space Modeling, Frequency Response, Feedback Control]
image: /assets/images/mae3260-jeep-cover.png
imagealt: Body motion of a 2016 Jeep Cherokee quarter car over a 5 cm bump, passive versus velocity feedback
author: Davis Adams
published: true
---

<div style="clear: both;"></div>

*My Jeep, Jennifer, is a car I care a lot about, so I decided to model her for my final System Dynamics project. Whenever you see Jennifer on this page, that's my 2016 Jeep Cherokee.*

<video src="{{ "/assets/images/mae3260-speed-bump.mp4" | relative_url }}" autoplay loop muted playsinline controls style="width: 100%;"></video>

This is one corner of Jennifer rolling over a 5 cm bump. The regular suspension keeps on bouncing, while the one with feedback settles fast.

## Overview

I built a two mass model of one corner of my Jeep and asked one question: can adding feedback make a speed bump feel better? I picked my own car because the potholes in Ithaca are crazy, and I wanted to see what we could do, in theory, to make the ride better.

## The Model

<img src="{{ "/assets/images/mae3260-quarter_car_schematic.png" | relative_url }}" alt="Quarter car schematic" style="width: 100%; max-width: 420px;">

The body sits on the suspension spring and damper, and the wheel sits on the tire, which acts like a really stiff spring. The bump pushes up on the tire. The four states are the body's position and speed and the wheel's position and speed. The new part is a feedback force that pushes against the body's speed.

| Parameter | Value | Source |
|---|---|---|
| Body mass (one corner) | 371 kg | [1] |
| Wheel mass | 43 kg | [2] |
| Suspension spring stiffness | 26,000 N/m | [2] |
| Suspension damping | 1,544 N s/m | [2] |
| Tire stiffness | 190,000 N/m | [3] |
| Speed bump height | 5 cm step | my choice |
| Feedback gain kd | 3,000 N s/m | my choice |

## How I Did It

First I got Jennifer's numbers: her body mass, wheel mass, spring, damper and tire stiffness, from her specs and the papers I cite below. Then I wrote the equations of motion for the body and the wheel, put them into state space with four states, and ran the 5 cm bump in MATLAB for the stock suspension. After that I got the poles, natural frequency and damping ratio, and finally the Bode plot to tie it all together. Adding the velocity feedback was the easy part. I swept the gain, picked 3000, and built the animation from the results.

## Speed Bump Response

<img src="{{ "/assets/images/mae3260-step_compare.png" | relative_url }}" alt="Speed bump response, passive versus velocity feedback" style="width: 100%;">

Orange is the stock suspension and blue has the feedback. The stock suspension overshoots about 58 percent and takes about 2.4 seconds to settle. With feedback it only overshoots about 6 percent and settles in about 0.7 seconds, and the peak drops from 79 mm to 53 mm.

<img src="{{ "/assets/images/mae3260-two_modes.png" | relative_url }}" alt="Wheel and body motion, passive" style="width: 100%;">

The wheel shakes fast, at about 11 Hz, and dies out quick. The body does a slow bounce at about 1.3 Hz, and that slow bounce is what you actually feel in the seat, so that's the one I went after.

## Poles, Natural Frequency and Damping Ratio

<img src="{{ "/assets/images/mae3260-pole_map.png" | relative_url }}" alt="Pole map, passive and feedback" style="width: 100%;">

With feedback the body poles slide left but barely move up or down, so the body still bounces at about the same frequency but the bounce dies out way faster. The damping ratio goes from 0.21 to 0.68, while the natural frequency only goes from 1.26 to 1.30 Hz.

## Frequency Response

<img src="{{ "/assets/images/mae3260-bode_compare.png" | relative_url }}" alt="Bode plot, passive and feedback" style="width: 100%;">

The tall peak near 1.3 Hz is where the body bounces the most. With feedback that peak gets flattened, so bumps at that rhythm don't get amplified as much.

## Picking the Feedback Gain

<img src="{{ "/assets/images/mae3260-gain_sweep.png" | relative_url }}" alt="Damping ratio, overshoot, settling time and force versus gain" style="width: 100%;">

As the gain goes up the damping keeps improving, but the actuator has to push harder. 3000 felt right because the damping ratio is near 0.7 and the force is about 930 N. Going higher costs more force for less benefit, so this is kind of the sweet spot.

## Results

| Result | Passive | Velocity feedback, kd = 3000 |
|---|---|---|
| Body natural frequency | 1.26 Hz | 1.30 Hz |
| Body damping ratio | 0.21 | 0.68 |
| Peak body displacement | 79 mm | 53 mm |
| Overshoot | 58.5 percent | 6.4 percent |
| Settling time, 2 percent | 2.42 s | 0.68 s |
| Peak body acceleration | 10.8 m/s² | 10.0 m/s² |
| Peak actuator force | none | about 930 N |

## Try It Yourself

<iframe src="{{ "/assets/files/mae3260-quarter-car-demo.html" | relative_url }}" title="Quarter car demo" style="width: 100%; height: 720px; border: 0;"></iframe>

I built this demo with Claude's help to understand what I was dealing with. Drag the sliders and watch how the ride changes.

## What I Took Away

My biggest takeaway is that damping and stiffness trade off more than I expected. Next I'd want to try a real active suspension, on a different road, with a different car. I really liked being able to bring so much of what I learned in this class into one project, and using Claude as a learning tool was a big part of that.

## Files

- [MATLAB script]({{ "/assets/files/mae3260-jeep_quarter_car.m" | relative_url }})
<!-- Optional: add your report PDF to assets/files and link it here, like the MATLAB line above. -->

## References

1. Cars.com, 2016 Jeep Cherokee Sport specs: <https://www.cars.com/research/jeep-cherokee-2016/specs/377606>
2. M. Karahan, arXiv 2508.02906: <https://arxiv.org/abs/2508.02906>
3. S. R. Mudduluru and M. Chizari, arXiv 2101.12629: <https://arxiv.org/abs/2101.12629>
