DROP PROCEDURE IF EXISTS sp_AddCheckIn;
DROP PROCEDURE IF EXISTS sp_UpdateCheckIn;
DROP PROCEDURE IF EXISTS sp_DeleteCheckIn;
DROP PROCEDURE IF EXISTS sp_ResetDatabase;

DELIMITER //
CREATE PROCEDURE sp_ResetDatabase()
BEGIN
        SET FOREIGN_KEY_CHECKS = 0;
        DROP TABLE IF EXISTS CheckIns;
    DROP TABLE IF EXISTS Memberships;
    DROP TABLE IF EXISTS MembershipPlans;
    DROP TABLE IF EXISTS GymLocations;
    DROP TABLE IF EXISTS Members;

    CREATE TABLE Members (
    	memberID int NOT NULL AUTO_INCREMENT,
        firstName varchar(50) NOT NULL,
        lastName varchar(50) NOT NULL,
        email varchar(255) UNIQUE NOT NULL,
        phoneNumber varchar(20),
        PRIMARY KEY (memberID)
    );

    CREATE TABLE MembershipPlans(
    	planID varchar(50),
        planName varChar(50) UNIQUE NOT NULL,
        monthlyPrice decimal(6,2) NOT NULL,
        PRIMARY KEY(planID)
    );

    CREATE TABLE Memberships (
    	membershipID int NOT NULL AUTO_INCREMENT,
        memberID int NOT NULL,
        planID varchar(50) NOT NULL,
        startDate date NOT NULL,
        expirationDate date,
        status varchar(20) NOT NULL,
        PRIMARY KEY (membershipID),
    	FOREIGN KEY (memberID) REFERENCES members(memberID) ON DELETE CASCADE,
        FOREIGN KEY (planID) REFERENCES membershipPlans(planID) ON DELETE CASCADE
    );

    CREATE TABLE GymLocations(
    	locationID int NOT NULL AUTO_INCREMENT,
        locationName varchar(100) UNIQUE NOT NULL,
        address varchar(255) UNIQUE NOT NULL,
        PRIMARY KEY (locationID)
    );

    CREATE TABLE CheckIns(
    	checkInID int NOT NULL AUTO_INCREMENT,
        memberID int NOT NULL,
        locationID int NOT NULL,
        checkInTime datetime NOT NULL,
        PRIMARY KEY (checkInID),
        FOREIGN KEY (memberID) REFERENCES members(memberID) ON DELETE CASCADE,
        FOREIGN KEY (locationID) REFERENCES gymLocations(locationID) ON DELETE CASCADE
    );

    INSERT INTO Members (firstName, lastName, email, phoneNumber) 
    VALUES
    ('Tim', 'Sorisa', 'tsorisa@mail.com', '555-555-5555'),
    ('Matt', 'Lim', 'mlim@mail.com', '555-555-5554'),
    ('Micheal', 'Curry', 'mcurry@mail.com', '555-555-5553'),
    ('Dwayne', 'Johnson', 'dJohnson@mail.com', null);

    INSERT INTO MembershipPlans (planID, planName, monthlyPrice)
    VALUES
    ('basic', 'Basic Monthly Plan', 19.99),
    ('pro', 'Pro Monthly Plan', 29.99),
    ('ultimate','Ultimate monthly Plan', 39.99);

    INSERT INTO Memberships(memberID, planID, startDate, expirationDate, status)
    VALUES
    ((SELECT memberID FROM members WHERE firstName ='Tim' and lastName = 'Sorisa'), 'basic', '2026-10-23', null, 'ACTIVE'),
    ((SELECT memberID FROM members WHERE firstName ='Matt' and lastName = 'Lim'), 'pro', '2026-09-23', null, 'ACTIVE'),
    ((SELECT memberID FROM members WHERE firstName ='Micheal' and lastName = 'Curry'), 'ultimate', '2026-08-23', '2026-10-30', 'EXPIRED'),
    ((SELECT memberID FROM members WHERE firstName ='Dwayne' and lastName = 'Johnson'), 'ultimate', '2026-08-23', '2026-12-08', 'CANCELLED');

    INSERT INTO GymLocations(locationName, address)
    VALUES
    ('Barium Gym - Chino','12345 Somewhere St, Chino, CA 91000'),
    ('Barium Gym - Corvallis', '54321 Somewhereelse Rd, Corvallis, OR 19000'),
    ('Barium Gym - New York', '67890 Anotherplace Rd, New York City, NY 28000');

    INSERT INTO CheckIns(memberID, locationID, checkInTime)
    VALUES
    ((SELECT memberID FROM members WHERE firstName = 'Tim' and lastName = 'Sorisa'), (SELECT locationID FROM gymLocations WHERE locationName = 'Barium Gym - Chino'),  '2026-10-21 14:32:00'),
    ((SELECT memberID FROM members WHERE firstName = 'Matt' and lastName = 'Lim'), (SELECT locationID FROM gymLocations WHERE locationName = 'Barium Gym - Corvallis'),  '2026-10-14 12:04:00'),
    ((SELECT memberID FROM members WHERE firstName = 'Micheal' and lastName = 'Curry'), (SELECT locationID FROM gymLocations WHERE locationName = 'Barium Gym - New York'),  '2026-10-20 18:45:00'),
    ((SELECT memberID FROM members WHERE firstName = 'Tim' and lastName = 'Sorisa'), (SELECT locationID FROM gymLocations WHERE locationName = 'Barium Gym - Corvallis'),  '2026-10-22 14:30:00'),
    ((SELECT memberID FROM members WHERE firstName = 'Tim' and lastName = 'Sorisa'), (SELECT locationID FROM gymLocations WHERE locationName = 'Barium Gym - New York'),  '2026-10-23 14:15:00');
    
    SET FOREIGN_KEY_CHECKS = 1;
END //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE sp_AddCheckIn(
    IN p_memberID INT,
    IN p_locationID INT,
    OUT p_id INT
)
BEGIN
    INSERT INTO CheckIns (memberID, locationID, checkInTime)
    VALUES (p_memberID, p_locationID, NOW());

    SELECT LAST_INSERT_ID() INTO p_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_UpdateCheckIn(
    IN p_checkInID INT,
    IN p_memberID INT,
    IN p_locationID INT,
    IN p_checkInTime DATETIME,
    OUT p_rowsAffected INT
)
BEGIN
    SET p_rowsAffected = 0;

    IF p_memberID IS NOT NULL
       OR p_locationID IS NOT NULL
       OR p_checkInTime IS NOT NULL THEN

        UPDATE CheckIns
        SET memberID = CASE
                WHEN p_memberID IS NOT NULL THEN p_memberID
                ELSE memberID
            END,
            locationID = CASE
                WHEN p_locationID IS NOT NULL THEN p_locationID
                ELSE locationID
            END,
            checkInTime = CASE
                WHEN p_checkInTime IS NOT NULL THEN p_checkInTime
                ELSE checkInTime
            END
        WHERE checkInID = p_checkInID;
        SET p_rowsAffected = ROW_COUNT();
    END IF;
END //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE sp_DeleteCheckIn(
    IN p_checkInID INT,
    OUT p_rowsAffected INT
)
BEGIN
    DELETE FROM CheckIns
    WHERE checkInID = p_checkInID;
    SET p_rowsAffected = ROW_COUNT();
END //
DELIMITER ;
