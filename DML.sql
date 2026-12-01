-- Group 55 / Team Barium -- Database Manipulation Language
-- Authors: Matthew Lim and Timothy Sorisa
-- Placeholders in the INSERT/UPDATE/DELETE examples below are symbolic
-- application inputs, NOT SQL statements to execute verbatim in MySQL.
-- The Python application uses mysql.connector parameter markers (%s).

-- Read Members
SELECT Members.firstName, Members.lastName FROM Members ORDER BY Members.lastName;

-- Read Memberships, joined with member names
SELECT Memberships.planID,
       DATE_FORMAT(Memberships.startDate, '%m-%d-%y') AS startDate,
       DATE_FORMAT(Memberships.expirationDate, '%m-%d-%y') AS expirationDate,
       Memberships.status, Members.firstName, Members.lastName
FROM Memberships INNER JOIN Members ON Members.memberID = Memberships.memberID
ORDER BY Memberships.planID;

-- Read MembershipPlans
SELECT MembershipPlans.planName, MembershipPlans.monthlyPrice
FROM MembershipPlans ORDER BY MembershipPlans.monthlyPrice;

-- Read GymLocations
SELECT GymLocations.locationName, GymLocations.address FROM GymLocations;

-- Read CheckIns with associated member and location
SELECT Members.firstName, Members.lastName, GymLocations.locationName,
       DATE_FORMAT(CheckIns.checkInTime, '%m-%d-%y') AS checkInDate,
       DATE_FORMAT(CheckIns.checkInTime, '%r') AS checkInTime
FROM CheckIns
JOIN Members ON Members.memberID = CheckIns.memberID
JOIN GymLocations ON GymLocations.locationID = CheckIns.locationID
ORDER BY CheckIns.checkInTime;

-- INSERT CheckIns. %s placeholders: existing memberID, existing locationID.
-- NOW() supplies the current database timestamp.
INSERT INTO CheckIns (memberID, locationID, checkInTime)
VALUES (%s, %s, NOW());

-- UPDATE CheckIns. The application dynamically includes only the supplied
-- SET clauses. Examples of supported variations follow; all values are bound.
-- Update memberID: %s = existing memberID, %s = existing checkInID.
UPDATE CheckIns SET memberID = %s WHERE checkInID = %s;
-- Update locationID: %s = existing locationID, %s = existing checkInID.
UPDATE CheckIns SET locationID = %s WHERE checkInID = %s;
-- Update checkInTime: %s = new datetime, %s = existing checkInID.
UPDATE CheckIns SET checkInTime = %s WHERE checkInID = %s;
-- Update all fields: %s = memberID, locationID, datetime, checkInID.
UPDATE CheckIns SET memberID = %s, locationID = %s, checkInTime = %s
WHERE checkInID = %s;

-- DELETE CheckIns. %s = existing checkInID.
DELETE FROM CheckIns WHERE checkInID = %s;
