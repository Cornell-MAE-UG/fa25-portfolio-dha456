---
layout: project
title: Jeep Cherokee Quarter Car Suspension
description: "[WRITE: one line on the project, shown in your projects gallery]"
technologies: [MATLAB, Python, State Space Modeling, Frequency Response, Feedback Control]
image: /assets/images/mae3260-jeep-cover.png
imagealt: Body motion of a 2016 Jeep Cherokee quarter car over a 5 cm bump, passive versus velocity feedback
author: Davis Adams
published: true
---

<!-- Same front matter keys as your Cube Craze page. The layout already prints the title and
     the cover image, so they are not repeated below. Everything marked [WRITE: ...] is yours
     to write (Campbell's rule: the words are yours). Delete each note once you fill it in. -->

<div style="clear: both;"></div>

<video src="{{ "/assets/images/mae3260-speed-bump.mp4" | relative_url }}" autoplay loop muted playsinline controls style="width: 100%;"></video>

[WRITE: caption for the animation, one sentence]

## Overview

[WRITE: what the project is and why you picked your own Jeep, 2 to 3 sentences]

## The Model

<img src="{{ "/assets/images/mae3260-quarter_car_schematic.png" | relative_url }}" alt="Quarter car schematic" style="width: 100%; max-width: 420px;">

[WRITE: the two masses, the springs and damper, the road input, and the four states]

| Parameter | Value | Source |
|---|---|---|
| Body mass (one corner) | 371 kg | [1] |
| Wheel mass | 43 kg | [2] |
| Suspension spring stiffness | 26,000 N/m | [2] |
| Suspension damping | 1,544 N s/m | [2] |
| Tire stiffness | 190,000 N/m | [3] |
| Speed bump height | 5 cm step | my choice |
| Feedback gain kd | 3,000 N s/m | my choice |

## Speed Bump Response

<img src="{{ "/assets/images/mae3260-step_compare.png" | relative_url }}" alt="Speed bump response, passive versus velocity feedback" style="width: 100%;">

[WRITE: what changes between the orange and blue lines]

<img src="{{ "/assets/images/mae3260-two_modes.png" | relative_url }}" alt="Wheel and body motion, passive" style="width: 100%;">

[WRITE: the fast wheel hop versus the slow body bounce]

## Poles, Natural Frequency and Damping Ratio

<img src="{{ "/assets/images/mae3260-pole_map.png" | relative_url }}" alt="Pole map, passive and feedback" style="width: 100%;">

[WRITE: how the body poles move with feedback]

## Frequency Response

<img src="{{ "/assets/images/mae3260-bode_compare.png" | relative_url }}" alt="Bode plot, passive and feedback" style="width: 100%;">

[WRITE: the resonance peak and what happens to it]

## Picking the Feedback Gain

<img src="{{ "/assets/images/mae3260-gain_sweep.png" | relative_url }}" alt="Damping ratio, overshoot, settling time and force versus gain" style="width: 100%;">

[WRITE: why 3000, and what you give up at higher gain]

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

[WRITE: one line telling people to move the sliders]

## What I Took Away

[WRITE: your takeaways, 2 to 4 sentences]

## Files

- [MATLAB script]({{ "/assets/files/mae3260-jeep_quarter_car.m" | relative_url }})
- [WRITE: link to your report PDF if you add it]

## References

1. Cars.com, 2016 Jeep Cherokee Sport specs: <https://www.cars.com/research/jeep-cherokee-2016/specs/377606>
2. M. Karahan, arXiv 2508.02906: <https://arxiv.org/abs/2508.02906>
3. S. R. Mudduluru and M. Chizari, arXiv 2101.12629: <https://arxiv.org/abs/2101.12629>
