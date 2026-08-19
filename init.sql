CREATE DATABASE taradb;

USE taradb;

CREATE TABLE `metadata` (
  `Sample` VARCHAR(1024),
  `Depth` VARCHAR(1024),
  `Lat` DOUBLE,
  `Long` DOUBLE,
  `SSD` BIGINT,
  `Temp` DOUBLE,
  `Salinity` DOUBLE,
  `Chl_a` DOUBLE,
  `O2` DOUBLE,
  `NO3` DOUBLE,
  `NO2` DOUBLE,
  `NH4` DOUBLE,
  `Fe` DOUBLE,
  `Phos` DOUBLE,
  `Si` DOUBLE,
  `Month` BIGINT,
  `biome` VARCHAR(1024),
  `T_woa` DOUBLE,
  `ampl_woa` DOUBLE,
  `sd_T_woa` DOUBLE
);
