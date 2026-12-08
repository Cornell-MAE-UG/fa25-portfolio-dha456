%% MAE 3260 Final Project: Quarter Car Suspension of a 2016 Jeep Cherokee
% Davis Adams (dha45)
% Run this in MATLAB Online. Needs the Control System Toolbox (ss, step, bode),
% same toolbox we've used in the class livescripts.
% Sections:
%   1. Parameters
%   2. Passive state space model                         (Group Work 7W, two masses like 8F)
%   3. Speed bump (step) response, natural frequency
%      and damping ratio                                 (Group Work 10W, HW3, Prelim 2 poles)
%   4. Bode plots, road height to body                   (Group Works 5F, 6W, 6F)
%   5. Velocity feedback (the D part of PID) vs passive  (HW2, Group Works 10F and 11F, Labs 1 and 4)
%   6. Animation: both quarter cars over the speed bump (screen record this)

clear; clc; close all;

%% 1. Parameters (one corner of the Jeep)
% Every number below has a source link. Same order as the Sources list in the writeup.
%
% [1] Cars.com, 2016 Jeep Cherokee Sport FWD specs: "Base Curb Weight 3,655 lbs"
%     https://www.cars.com/research/jeep-cherokee-2016/specs/377606
% [2] M. Karahan, active suspension LQR paper, Table 1: ms 234 kg, mus 43 kg,
%     ks 26000 N/m, bs 1544 Ns/m, kus 100000 N/m
%     https://arxiv.org/pdf/2508.02906
% [3] S. R. Mudduluru and M. Chizari, genetic algorithm suspension paper, Table 1
%     quarter car: Ms 375 kg, Mu 59 kg, Ks 35000 N/m, Cs 1000 N s/m, Kt 190000 N/m
%     https://arxiv.org/pdf/2101.12629

curbLb = 3655;                 % curb weight of the Jeep [lb]           source [1]
curbKg = curbLb*0.4536;        % convert to kg, about 1658 kg

mu = 43;                       % unsprung (wheel) mass [kg]               source [2]
ms = curbKg/4 - mu;            % sprung (body) mass for one corner [kg], about 371 kg
                               % = a quarter of the Jeep minus the wheel. My own step,
                               % based on [1]. Karahan's 234 kg is a lighter car.
ks = 26000;                    % suspension spring stiffness [N/m]        source [2]
cs = 1544;                     % suspension damping coefficient [N s/m]   source [2]
kt = 190000;                   % tire vertical stiffness [N/m]            source [3]
                               % Taken from [3] because that paper's body mass (375 kg)
                               % is almost the same as my Jeep corner (371 kg).
                               % Karahan's 100000 N/m tire goes with his lighter car.

h = 0.05;                      % speed bump height as a step [m]. My choice, like the
                               % 5 cm bump in Group Work 6F.

cP = [0.96 0.45 0.19];         % plot color for the passive car (orange)
cF = [0.15 0.49 0.88];         % plot color for the car with feedback (blue)

%% 2. Passive state space model
% States:  x1 = zs  (body displacement)
%          x2 = zs dot (body velocity)
%          x3 = zu  (wheel displacement)
%          x4 = zu dot (wheel velocity)
% Input:   zr (road height)
% Outputs: y1 = body displacement, y2 = body acceleration

A = [ 0        1          0             0;
     -ks/ms   -cs/ms      ks/ms         cs/ms;
      0        0          0             1;
      ks/mu    cs/mu     -(ks+kt)/mu   -cs/mu];

B = [0; 0; 0; kt/mu];       % road height enters through the tire

% Body acceleration is just row 2 of the state equation
C = [1 0 0 0;
     A(2,:)];
D = [0; 0];

sysP = ss(A, B, C, D);      % passive: road height in, body motion out

disp('A matrix (passive):'); disp(A)

%% 3. Speed bump response, natural frequency and damping ratio
% Poles are the eigenvalues of A. Each complex pair is
% minus sigma plus or minus j omega d, so
% natural frequency = sqrt(sigma^2 + omega d^2) and damping ratio = sigma / natural frequency.
% The body mode is the slow pair, the wheel hop is the fast pair (around 11 Hz).
p = eig(A);
disp('Poles of the passive system:'); disp(p)

wnBody = 1e9;
zetaBody = 0;
for i = 1:length(p)
    if imag(p(i)) > 0
        sigma = -real(p(i));
        wd = imag(p(i));
        wnTry = sqrt(sigma^2 + wd^2);
        if wnTry < wnBody
            wnBody = wnTry;
            zetaBody = sigma/wnTry;
        end
    end
end
fprintf('Body mode: natural frequency %.2f rad/s (%.2f Hz), damping ratio %.3f\n', ...
        wnBody, wnBody/(2*pi), zetaBody);

% Quick hand check: treat the body as one mass on the spring and tire in series
kEq = ks*kt/(ks + kt);
wnHand = sqrt(kEq/ms);
zetaHand = cs/(2*sqrt(kEq*ms));
fprintf('Hand estimate: natural frequency %.2f rad/s (%.2f Hz), damping ratio %.3f\n', ...
        wnHand, wnHand/(2*pi), zetaHand);

t = (0:0.001:3)';
yP = h*step(sysP, t);        % scale the unit step by the bump height
zsP = yP(:,1);
asP = yP(:,2);

% Step metrics like Group Work 10W: peak, percent overshoot, 2 percent settling time
peakP = max(zsP);
overP = 100*(peakP - h)/h;
lastOut = 1;
for i = 1:length(t)
    if abs(zsP(i) - h) > 0.02*h
        lastOut = i;
    end
end
tsP = t(lastOut + 1);
fprintf('Passive: peak body displacement %.1f mm, overshoot %.1f percent, settling time %.2f s\n', ...
        1000*peakP, overP, tsP);
fprintf('Passive: peak body acceleration %.2f m/s^2 (%.2f g)\n', max(abs(asP)), max(abs(asP))/9.81);

figure;
subplot(2,1,1);
plot(t, 1000*zsP, 'Color', cP, 'LineWidth', 1.5); grid on;
ylabel('Body displacement (mm)');
title('Passive suspension, 5 cm speed bump as a step');
subplot(2,1,2);
plot(t, asP, 'Color', cP, 'LineWidth', 1.5); grid on;
xlabel('Time (s)'); ylabel('Body acceleration (m/s^2)');

%% 4. Bode plots: road height to body displacement and to body acceleration
w = logspace(-1, 3, 800);    % rad/s
% One input and one output at a time, like the Bode group works
sysPdisp = ss(A, B, C(1,:), 0);     % road height to body displacement
sysPacc  = ss(A, B, C(2,:), 0);     % road height to body acceleration
[magDP, phaseDP] = bode(sysPdisp, w);
[magAP, phaseAP] = bode(sysPacc, w);
magDispP = squeeze(magDP);
magAccP  = squeeze(magAP);
phaseDispP = squeeze(phaseDP);

figure;
subplot(2,1,1);
semilogx(w/(2*pi), 20*log10(magDispP), 'Color', cP, 'LineWidth', 1.5); grid on;
ylabel('Magnitude (dB)');
title('Road height to body displacement (passive)');
subplot(2,1,2);
semilogx(w/(2*pi), phaseDispP, 'Color', cP, 'LineWidth', 1.5); grid on;
xlabel('Frequency (Hz)'); ylabel('Phase (deg)');

figure;
semilogx(w/(2*pi), 20*log10(magAccP), 'Color', cP, 'LineWidth', 1.5); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB, (m/s^2)/m)');
title('Road height to body acceleration (passive)');

%% 5. Velocity feedback (the D part of PID)
% Goal: keep the body at zero. Error e = 0 - zs.
% Derivative control like Group Work 11F: actuator force u = kd * de/dt = -kd * zs dot.
% The actuator sits between body and wheel, so it pushes the body with +u
% and the wheel with -u.
% Plugging the control law into the equations of motion (same move as HW2):
%   body:  ms zs''  = -ks(zs - zu) - cs(zs' - zu') - kd zs'
%   wheel: mu zu''  =  ks(zs - zu) + cs(zs' - zu') - kt(zu - zr) + kd zs'
kd = 3000;                   % derivative (velocity) gain [N s/m]

Acl = [ 0              1               0             0;
       -ks/ms   -(cs + kd)/ms          ks/ms         cs/ms;
        0              0               0             1;
        ks/mu    (cs + kd)/mu    -(ks+kt)/mu   -cs/mu];
Ccl = [1 0 0 0;
       Acl(2,:)];            % body acceleration row now includes the actuator force
sysF = ss(Acl, B, Ccl, D);

pF = eig(Acl);
wnBodyF = 1e9;
zetaBodyF = 0;
for i = 1:length(pF)
    if imag(pF(i)) > 0
        sigma = -real(pF(i));
        wd = imag(pF(i));
        wnTry = sqrt(sigma^2 + wd^2);
        if wnTry < wnBodyF
            wnBodyF = wnTry;
            zetaBodyF = sigma/wnTry;
        end
    end
end
fprintf('Velocity feedback body mode: natural frequency %.2f Hz, damping ratio %.3f\n', ...
        wnBodyF/(2*pi), zetaBodyF);

% How the body damping ratio changes as the gain goes up (like picking K in HW2)
gains = [0 1000 2000 3000 4000];
disp('Gain kd [N s/m]   body damping ratio');
for j = 1:length(gains)
    g = gains(j);
    Aj = [ 0              1               0             0;
          -ks/ms   -(cs + g)/ms           ks/ms         cs/ms;
           0              0               0             1;
           ks/mu    (cs + g)/mu     -(ks+kt)/mu   -cs/mu];
    pj = eig(Aj);
    wb = 1e9; zb = 0;
    for i = 1:length(pj)
        if imag(pj(i)) > 0
            sigma = -real(pj(i));
            wnTry = sqrt(sigma^2 + imag(pj(i))^2);
            if wnTry < wb
                wb = wnTry; zb = sigma/wnTry;
            end
        end
    end
    fprintf('%10.0f %20.3f\n', g, zb);
end

yF = h*step(sysF, t);
zsF = yF(:,1);
asF = yF(:,2);
peakF = max(zsF);
overF = 100*(peakF - h)/h;
lastOut = 1;
for i = 1:length(t)
    if abs(zsF(i) - h) > 0.02*h
        lastOut = i;
    end
end
tsF = t(lastOut + 1);
fprintf('Velocity feedback: peak body displacement %.1f mm, overshoot %.1f percent, settling time %.2f s\n', ...
        1000*peakF, overF, tsF);
fprintf('Velocity feedback: peak body acceleration %.2f m/s^2 (%.2f g)\n', max(abs(asF)), max(abs(asF))/9.81);

% Biggest force the actuator has to make during the bump (gain times peak body velocity)
vsF = h*step(ss(Acl, B, [0 1 0 0], 0), t);
fprintf('Velocity feedback: peak actuator force %.0f N\n', kd*max(abs(vsF)));

figure;
subplot(2,1,1);
plot(t, 1000*zsP, 'Color', cP, 'LineWidth', 1.5); hold on;
plot(t, 1000*zsF, 'Color', cF, 'LineWidth', 1.5); grid on; hold off;
ylabel('Body displacement (mm)');
legend('Passive', 'Velocity feedback');
title('Speed bump response: passive vs velocity feedback');
subplot(2,1,2);
plot(t, asP, 'Color', cP, 'LineWidth', 1.5); hold on;
plot(t, asF, 'Color', cF, 'LineWidth', 1.5); grid on; hold off;
xlabel('Time (s)'); ylabel('Body acceleration (m/s^2)');
legend('Passive', 'Velocity feedback');

[magDF, phaseDF] = bode(ss(Acl, B, Ccl(1,:), 0), w);
[magAF, phaseAF] = bode(ss(Acl, B, Ccl(2,:), 0), w);
magDispF = squeeze(magDF);
magAccF  = squeeze(magAF);

figure;
subplot(2,1,1);
semilogx(w/(2*pi), 20*log10(magDispP), 'Color', cP, 'LineWidth', 1.5); hold on;
semilogx(w/(2*pi), 20*log10(magDispF), 'Color', cF, 'LineWidth', 1.5); grid on; hold off;
ylabel('Magnitude (dB)'); legend('Passive', 'Velocity feedback');
title('Road height to body displacement');
subplot(2,1,2);
semilogx(w/(2*pi), 20*log10(magAccP), 'Color', cP, 'LineWidth', 1.5); hold on;
semilogx(w/(2*pi), 20*log10(magAccF), 'Color', cF, 'LineWidth', 1.5); grid on; hold off;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)'); legend('Passive', 'Velocity feedback');
title('Road height to body acceleration');

%% 6. Animation: both quarter cars over the speed bump
% Uses the same step responses as sections 3 and 5, just drawn as moving blocks.
% Run this section by itself after the others, then screen record the figure window.
% Motion is drawn 4 times bigger so it is easy to see.
tA = 0:0.02:3;                                   % animation time [s]
yAP = h*step(ss(A,   B, [1 0 0 0; 0 0 1 0], [0; 0]), tA);    % passive: body and wheel
yAF = h*step(ss(Acl, B, [1 0 0 0; 0 0 1 0], [0; 0]), tA);    % with velocity feedback
sc = 4;                                          % exaggeration factor
names = {'Passive', 'Velocity feedback'};
colors = {cP, cF};

figure('Color', 'w');
for k = 1:length(tA)
    subplot(2,2,[3 4]); cla;                     % redraw the traces each frame
    for c = 1:2
        if c == 1
            zsK = yAP(k,1); zuK = yAP(k,2);
            zsAll = yAP(1:k,1);
        else
            zsK = yAF(k,1); zuK = yAF(k,2);
            zsAll = yAF(1:k,1);
        end
        subplot(2,2,c); cla; hold on;
        plot([-0.6 0.6], [sc*h sc*h], 'k', 'LineWidth', 3);               % road after the bump
        wy = 0.25 + sc*zuK;                                                % wheel bottom
        by = 0.85 + sc*zsK;                                                % body bottom
        plot([0 0], [sc*h wy], 'Color', [0.5 0.5 0.5], 'LineWidth', 2);    % tire spring
        rectangle('Position', [-0.15 wy 0.3 0.2], 'FaceColor', [0.35 0.35 0.35]);
        rectangle('Position', [-0.35 by 0.7 0.3], 'FaceColor', colors{c});
        plot([-0.12 -0.12], [wy+0.2 by], 'k', 'LineWidth', 1.5);           % suspension spring
        plot([0.15 0.15], [wy+0.2 by], 'k', 'LineWidth', 5);               % damper (and actuator)
        axis equal; axis([-0.6 0.6 -0.1 1.7]); axis off;
        title(sprintf('%s   t = %.2f s   body %.0f mm', names{c}, tA(k), 1000*zsK));
        subplot(2,2,[3 4]); hold on;
        plot(tA(1:k), 1000*zsAll, 'Color', colors{c}, 'LineWidth', 2);
    end
    subplot(2,2,[3 4]);
    axis([0 3 -5 85]); grid on;
    xlabel('Time (s)'); ylabel('Body displacement (mm)');
    drawnow;
    pause(0.03);
end

