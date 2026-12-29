CREATE TABLE dim_cause (
    cause_key INT IDENTITY(1,1) PRIMARY KEY,
    cause_name NVARCHAR(50) NOT NULL UNIQUE,
    cause_category NVARCHAR(30) NOT NULL
);
INSERT INTO dim_cause (cause_name, cause_category) VALUES
('Over Speeding','Driver Behaviour'),('Driving on Wrong Side','Driver Behaviour'),
('Jumping Red Light','Driver Behaviour'),('Use of Mobile Phone','Driver Behaviour'),
('Drunken Driving','Driver Behaviour'),('Vehicle Defects','Vehicle'),
('Road Conditions','Road / Infrastructure'),('Weather Conditions','Environment'),
('Pedestrian Error','Pedestrian / Other'),('Overtaking','Driver Behaviour'),
('Other Causes','Pedestrian / Other');

CREATE TABLE dim_vehicle (
    vehicle_key INT IDENTITY(1,1) PRIMARY KEY,
    vehicle_type NVARCHAR(30) NOT NULL UNIQUE,
    vehicle_group NVARCHAR(30) NOT NULL,
    is_vulnerable BIT NOT NULL
);
INSERT INTO dim_vehicle (vehicle_type, vehicle_group, is_vulnerable) VALUES
('Two Wheelers','Two-Wheeler',1),('Cars & Taxis','Light Motor',0),
('Trucks & Lorries','Heavy',0),('Buses','Public Transport',0),
('Auto Rickshaws','Public Transport',0),('Tractors','Heavy',0),
('Cycles','Non-Motorised',1),('Pedestrians','Non-Motorised',1),('Others','Other',0);

CREATE TABLE dim_time_slot (
    time_slot_key INT IDENTITY(1,1) PRIMARY KEY,
    time_slot NVARCHAR(15) NOT NULL UNIQUE,
    slot_order INT NOT NULL,
    is_night BIT NOT NULL
);
INSERT INTO dim_time_slot (time_slot, slot_order, is_night) VALUES
('00:00-03:00',1,1),('03:00-06:00',2,1),('06:00-09:00',3,0),('09:00-12:00',4,0),
('12:00-15:00',5,0),('15:00-18:00',6,0),('18:00-21:00',7,0),('21:00-24:00',8,1);

CREATE TABLE dim_road_type (
    road_type_key INT IDENTITY(1,1) PRIMARY KEY,
    road_type NVARCHAR(30) NOT NULL UNIQUE,
    road_group NVARCHAR(15) NOT NULL
);
INSERT INTO dim_road_type (road_type, road_group) VALUES
('National Highways','Highway'),('State Highways','Highway'),
('Other Roads','Non-Highway'),('City Roads','Non-Highway');

CREATE TABLE dim_state (
    state_key INT IDENTITY(1,1) PRIMARY KEY,
    state_name NVARCHAR(40) NOT NULL UNIQUE,
    region NVARCHAR(15) NOT NULL
);
INSERT INTO dim_state (state_name, region) VALUES
('Uttar Pradesh','Central'),('Tamil Nadu','South'),('Maharashtra','West'),
('Madhya Pradesh','Central'),('Karnataka','South'),('Rajasthan','North'),
('Andhra Pradesh','South'),('Gujarat','West'),('Telangana','South'),
('West Bengal','East'),('Kerala','South'),('Bihar','East'),('Odisha','East'),
('Haryana','North'),('Punjab','North'),('Chhattisgarh','Central'),('Assam','North-East'),
('Jharkhand','East'),('Uttarakhand','North'),('Delhi','North'),
('Himachal Pradesh','North'),('Jammu & Kashmir','North'),('Goa','West'),
('Tripura','North-East'),('Meghalaya','North-East');


select * from dim_state