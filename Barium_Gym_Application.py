import mysql.connector

class BariumGymQueries(object):
    
    def __init__(self, cursor, connection = None):
        self.cursor = cursor
        self.connection = connection
    
    def _commit(self):
        if self.connection is not None:
            self.connection.commit()

    # Resets the database
    def reset_database(self):
        cursor = self.cursor
        sql = "CALL sp_ResetDatabase()"
        cursor.execute(sql)

        while cursor.nextset():
            pass

        self._commit()
        return 1
    
    # View queries for database entities
    
    def get_all_members(self):
        sql = """
            SELECT Members.firstName, Members.lastName FROM Members
            ORDER BY Members.lastName;
        """
        
        self.cursor.execute(sql)
        
        return self.cursor.fetchall()
    
    def get_all_memberships(self):
        sql = """
            SELECT Memberships.planID, DATE_FORMAT(Memberships.startDate, '%m-%d-%y'), DATE_FORMAT(Memberships.expirationDate, '%m-%d-%y'), Memberships.status,
            Members.firstName, Members.lastName FROM Memberships
            INNER JOIN Members ON Members.memberID = Memberships.memberID
            ORDER BY Memberships.planID;
        """
        
        self.cursor.execute(sql)
        
        return self.cursor.fetchall()
    
    def get_all_membership_plans(self):
        sql = """
            SELECT MembershipPlans.planName, MembershipPlans.monthlyPrice FROM MembershipPlans
            ORDER BY MembershipPlans.monthlyPrice
        """
        
        self.cursor.execute(sql)
        
        return self.cursor.fetchall()
    
    def get_all_gym_locations(self):
        sql = """
            SELECT GymLocations.locationName, GymLocations.address FROM GymLocations
        """
        
        self.cursor.execute(sql)
        
        return self.cursor.fetchall()
    
    def get_all_check_ins(self):
        sql = """
            SELECT CheckIns.checkInID, Members.firstName, Members.lastName, GymLocations.locationName, DATE_FORMAT(CheckIns.checkInTime, '%m-%d-%y') as checkInDate, DATE_FORMAT(CheckIns.checkInTime, '%r') as checkInTime FROM CheckIns
            JOIN Members ON Members.memberID = CheckIns.memberID
            JOIN GymLocations ON GymLocations.locationID = CheckIns.locationID
            ORDER BY CheckIns.checkInTime;
        """
        
        self.cursor.execute(sql)
        
        return self.cursor.fetchall()
    
    # insert query for CheckIns intersect table
    
    def add_check_in(self, memberID, locationID):
        sql = """
            CALL sp_AddCheckIn(%s, %s, @new_id)
        """
        
        self.cursor.execute(sql, (memberID, locationID))
        while self.cursor.nextset():
            pass
        self.cursor.execute("SELECT @new_id")
        new_id = self.cursor.fetchone()[0]

        self._commit()
        return new_id
    
    # update query for CheckIns intersect table

    def update_check_in(self, checkInID, memberID=None, locationID=None, datetime=None):
        sql = "CALL sp_UpdateCheckIn(%s, %s, %s, %s, @rowsAffected)"

        params = (checkInID, memberID, locationID, datetime)

        self.cursor.execute(sql, params)

        # Consume any results before executing another statement
        while self.cursor.nextset():
            pass

        self.cursor.execute("SELECT @rowsAffected")
        rows_affected = self.cursor.fetchone()[0]

        self._commit()

        return rows_affected

    # delete query for intersect table
    
    def delete_check_in(self, checkInID):
        sql = """
            CALL sp_DeleteCheckIn(%s, @rowsAffected);
        """

        self.cursor.execute(sql, (checkInID,))

        # Consume any results before executing another statement
        while self.cursor.nextset():
            pass

        self.cursor.execute("SELECT @rowsAffected")
        rows_affected = self.cursor.fetchone()[0]

        self._commit()

        return rows_affected