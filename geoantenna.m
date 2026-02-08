% Define transmitter site at MathWorks (3 Apple Hill Dr, Natick, MA)
fq = 10e9; % 6 GHz
tx = txsite("Name","MathWorks", ...
    "Latitude",42.3001, ...
    "Longitude",-71.3504, ...
    "Antenna",design(dipole,fq), ...
    "AntennaHeight",60, ...   % Units: meters
    "TransmitterFrequency",fq, ... % Units: Hz
    "TransmitterPower",15);    % Units: Watts

% Define receiver sites in several surrounding towns and cities
rxNames = [...
"Boston, MA","Lexington, MA","Concord, MA","Marlborough, MA", ...
"Hopkinton, MA","Holliston, MA","Foxborough, MA","Quincy, MA"];

rxLocations = [...
    42.3601	-71.0589; ... %	Boston
    42.4430	-71.2290; ... %	Lexington
    42.4604	-71.3489; ... %	Concord
    42.3459	-71.5523; ... %	Marlborough
    42.2287	-71.5226; ... %	Hopkinton
    42.2001	-71.4245; ... %	Holliston
    42.0654	-71.2478; ... %	Foxborough
    42.2529	-71.0023];	%	Quincy

% Define receiver sensitivity. Sensitivity is the minimum signal strength in
% power that is necessary for the receiver to accurately detect the signal. 
rxSensitivity = -90; % Units: dBm

rxs = rxsite("Name",rxNames, ...
"Latitude",rxLocations(:,1), ...
"Longitude",rxLocations(:,2), ...
"Antenna",design(dipole,tx.TransmitterFrequency), ...
"ReceiverSensitivity",rxSensitivity); % Units: dBm

viewer = siteviewer;
show(tx)
show(rxs)


viewer.Basemap = "openstreetmap";

%Idealized coverage map
coverage(tx,"freespace", ...
    "SignalStrengths",rxSensitivity)

%Communication Links
sc = [0 0.3 0];
link(rxs,tx,"freespace","SuccessColor",sc)


%Rain Propagation Model
coverage(tx,"fog","SignalStrengths", rxSensitivity)
link(rxs,tx,"fog","SuccessColor",sc)



% Define Yagi-Uda antenna designed for transmitter frequency
yagiAnt = design(yagiUda,tx.TransmitterFrequency);

% Tilt antenna to direct radiation in XY-plane (i.e. geographic azimuth)
yagiAnt.Tilt = 90;
yagiAnt.TiltAxis = "y";

f = figure;

% Show directivity pattern
patternAzimuth(yagiAnt,tx.TransmitterFrequency)



%Close the previous figure
if (isvalid(f)) close(f);
end

% Update transmitter antenna
tx.Antenna = yagiAnt;

% Point main beam toward Boston, MA by assigning azimuth angle between
% transmitter location and Boston receiver location 
tx.AntennaAngle = angle(tx, rxs(1));

% Update visualizations, using "rain" propagation model 
coverage(tx,"fog","SignalStrengths",rxSensitivity)
link(rxs,tx,"fog","SuccessColor",sc)


% Define signal strengths from sensitivity to -60 dB
sigStrengths = rxSensitivity:5:-60;

% Update coverage map
coverage(tx,"rain","SignalStrengths",sigStrengths)
