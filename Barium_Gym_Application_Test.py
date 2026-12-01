"""Step 4 driver: tests each method without modifying existing sample rows."""
import os
from datetime import datetime, timedelta
import mysql.connector
from Barium_Gym_Application import BariumGymQueries


def main():
    conn = mysql.connector.connect(
        host=os.getenv('DB_HOST', 'localhost'),
        user=os.environ['DB_USER'],
        password=os.getenv('DB_PASSWORD', ''),
        database=os.environ['DB_NAME'],
    )
    cursor = conn.cursor()
    q = BariumGymQueries(cursor, conn)
    temporary_id = None
    try:
        print('All Members:', q.get_all_members())
        print('All Memberships:', q.get_all_memberships())
        print('All MembershipPlans:', q.get_all_membership_plans())
        print('All Gym Locations:', q.get_all_gym_locations())
        print('All CheckIns:', q.get_all_check_ins())

        # Choose member/location IDs that exist in the final imported sample data.
        member_id, location_id = 1, 1
        temporary_id = q.add_check_in(member_id, location_id)
        if temporary_id is None:
            raise RuntimeError('INSERT did not return a new checkInID')
        print('New checkInID:', temporary_id)
        print('CheckIns after INSERT:', q.get_all_check_ins())

        # Test all three single-field variations, plus a combined update.
        print('Update memberID:', q.update_check_in(temporary_id, memberID=2))
        print('Update locationID:', q.update_check_in(temporary_id, locationID=2))
        print('Update datetime:', q.update_check_in(temporary_id, datetime=datetime.now()+ timedelta(minutes=1)))
        print('Update all fields:', q.update_check_in(temporary_id, memberID=1, locationID=3, datetime=datetime.now() + timedelta(minutes=2)))
        print('Update with no changes:', q.update_check_in(temporary_id))
        print('CheckIns after UPDATE:', q.get_all_check_ins())

        print('Deleted CheckIns:', q.delete_check_in(temporary_id))
        temporary_id = None
        print('CheckIns after DELETE:', q.get_all_check_ins())

        print('RESET result:', q.reset_database())
        print('CheckIns after RESET:', q.get_all_check_ins())

    finally:
        if temporary_id is not None:
            q.delete_check_in(temporary_id)
        cursor.close()
        conn.close()


if __name__ == '__main__':
    main()
