-- Create the database if it does not exist
-- CREATE DATABASE "data4Project";




CREATE TABLE IF NOT EXISTS UserDim (
    user_sk serial primary key,
    user_id integer,
    street varchar(255),
    number integer,
    zipcode integer,
    city varchar(255),
    country_code varchar(4),
    start_date date,
    end_date date
);


CREATE TABLE IF NOT EXISTS LockDim (
    lock_id serial primary key,
    station_id integer,
    station_nr integer,
    street varchar(255),
    number integer,
    zip_code integer,
    district varchar(255),
    gps_coord varchar(255)
);


CREATE TABLE IF NOT EXISTS VehicleDim(
    vehicle_id serial primary key,
    type varchar(255)
);


CREATE TABLE IF NOT EXISTS WeatherDim(
    weather_id serial primary key,
    weather_type varchar(255)
);



CREATE TABLE IF NOT EXISTS DateDim(
    date_sk serial primary key,
    date date,
    year varchar(4),
    quarter varchar(2),
    month_nr integer,
    month_name varchar(16),
    day_nr integer,
    day_name varchar(16),
    is_weekday boolean
);


CREATE TABLE IF NOT EXISTS RidesFact (
    ride_id serial primary key,
    user_sk integer references UserDim(user_sk),
    start_lock_id integer references LockDim(lock_id),
    end_lock_id integer references LockDim(lock_id),
    date_sk integer references DateDim(date_sk),
    weather_id integer references WeatherDim(weather_id),
    vehicle_id integer references VehicleDim(vehicle_id),
    ride_distance numeric(4, 2),
    ride_duration interval

);

