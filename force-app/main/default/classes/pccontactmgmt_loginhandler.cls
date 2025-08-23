global class pccontactmgmt_loginhandler implements Auth.RegistrationHandler {

    global boolean canCreateUser(Auth.UserData data) {
        // User creation is not allowed
        return false;
    }

    global User createUser(Id portalId, Auth.UserData data) {
        // Query for an existing User record with the same email
        List<User> existingUsers = [
            SELECT Id, IsActive, Email
            FROM User
            WHERE Email = :data.email
            LIMIT 1
        ];

        if (!existingUsers.isEmpty()) {
            User existingUser = existingUsers[0];

            // Check if the user is active
            if (existingUser.IsActive) {
                return existingUser;
            } else {
                throw new System.DmlException('User with the provided email exists but is inactive.');
            }
        }

        // If user creation is not allowed, throw an exception
        if (!canCreateUser(data)) {
            throw new System.DmlException('No matching active user found, and user creation is not allowed for this site.');
        }

        // This section would handle creating a new user if allowed in the future
        return null;
    }

    global void updateUser(Id userId, Id portalId, Auth.UserData data) {
        // Do nothing since user updates are not allowed
    }
}