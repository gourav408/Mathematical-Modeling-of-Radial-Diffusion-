close all;
clear;
clc;

%%
%defining parameters
r0 = 1;      %initial radius after putting the drop of HCl
Rmax = 5;   %max size of petri dish
CA0 = 1;     %Initial concentration of HCl in the radius r0
CB = 0.005;   %initial concentration of NaOH in the dish
z = 1;       %stoichiometric ratio of HCl to NaOH
Dab = 0.000217;  %coefficient of diffusion in cm2/seconds
dt = 0;      %time taken for diffusion from the initial radius

%%
%the variables
r = linspace(r0,Rmax,100);
theta = linspace(0,2*pi,100);

%%
%The variation of concentration in the initial radius volume as a function of boundary radius r
CA = CA0 - z*CB*((r/r0).^2-1);

%definig the residual function whose integration gives total time taken to
%reach a radius r
res =  z*CB*r.*log(r/r0)./(Dab*(CA0 - z*CB*((r/r0).^2-1)));

%%
%integrating residual function with respect to r cumulatively to get
%total time taken to reach a radius r at each r 
t = cumtrapz(r,res); %in seconds

%%
%Plotting Concentration in the well with respect to the radius of diffusion
%and time
figure('Name','Concentration of HCl at the centre vs Radius of Diffusion');
plot(r,CA,'r-','LineWidth',1.5);
title('Variation of concentration of HCl at the centre with Radius of Diffusion');
xlabel('Radius of Diffusion (in cm)');
ylabel('Concentration of HCl at the centre (in mol/L)');
grid on;
hold off;

figure('Name','Concentration of HCl at the centre vs Time');
plot(t,CA,'b-','LineWidth',1.5);
title('Variation of concentration of HCl at the centre with time');
xlabel('Time (in seconds)');
ylabel('Concentration of HCl at the centre (in mol/L)');
grid on;
hold off;

figure('Name','Radius of diffusion vs Time');
plot(t,r,'g-','LineWidth',1.5);
title('Change in radius of diffusion with time');
xlabel('Time (in seconds)');
ylabel('Radius of diffusion (in cm)');
grid on;
hold off;
%%
%defining the boundaries of the system at addition of HCl into the system
x_bg = Rmax * cos(theta);
y_bg = Rmax * sin(theta);

x_well = r0 * cos(theta);
y_well = r0 * sin(theta);

%drawing the initial system by filling the entire boundary with the
%particles of NaOH and phenophthalin giving purple colour and the initial
%hcl in the r0 radius with blue

h4 = figure('Name','Diffusion of HCl in NaOH','Color','w');
fill(x_bg, y_bg, [1 0 1]);
fill(x_well,y_well,'b');
hold on;

%%
j=0;% a variable to change RGB shade of the centre well

for i = 1:length(r)-1
    figure(h4)
    %the boundary of the diffusing hcl
    x = r(i)*cos(theta);
    y = r(i)*sin(theta);

    j = j + 1/length(r);% increment in RG shades to neutralise blue

    %Plotting
    fill(x_bg, y_bg, [1 0 1]);%The NaOH solution
    fill(x,y,'w');%The neutralized solution
    fill(x_well,y_well,[j j 1]);%The well filled with hcl
    hold on;

    %Plot formatting
    title('Diffusion Process Over Time');
    xlabel('Distance from centre');
    ylabel('Distance from centre');
    legend('Hcl','unnutralised solution','nutralised solution');
    axis equal;
    grid on;

    % Changing time of diffusion between current and next radius
    dt = t(i+1)-t(i); %updating dt time for the pause
    pause(dt);
end
fill(x_bg, y_bg, 'w'); %neutralising final r = Rmax with HCl



