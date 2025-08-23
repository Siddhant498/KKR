@isTest
private class Test_pccontactmgmt_loginhandler {

    @isTest
    static void testCanCreateUser() {
        // Arrange
        pccontactmgmt_loginhandler handler = new pccontactmgmt_loginhandler();
        Auth.UserData mockData = createMockUserData();

        // Act
        Boolean canCreate = handler.canCreateUser(mockData);

        // Assert
        System.assertEquals(false, canCreate, 'Expected canCreateUser to return false');
    }

    @isTest
    static void testCreateUser_ExistingActiveUser() {
        // Arrange
        pccontactmgmt_loginhandler handler = new pccontactmgmt_loginhandler();
        Auth.UserData mockData = createMockUserData();

        User existingUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = mockData.email,
            Username = 'testuser@kkr.com.invalid',
            Alias = 'tuser',
            IsActive = true,
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert existingUser;

        // Act
        User returnedUser = handler.createUser(null, mockData);

        // Assert
        System.assertEquals(existingUser.Id, returnedUser.Id, 'Expected to return the existing active user.');
    }

    @isTest
    static void testCreateUser_ExistingInactiveUser() {
        // Arrange
        pccontactmgmt_loginhandler handler = new pccontactmgmt_loginhandler();
        Auth.UserData mockData = createMockUserData();

        User existingUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = mockData.email,
            Username = 'testuser@kkr.com.invalid',
            Alias = 'tuser',
            IsActive = false,
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert existingUser;

        // Act & Assert
        try {
            handler.createUser(null, mockData);
            System.assert(false, 'Expected an exception for inactive user.');
        } catch (System.DmlException e) {
            System.assertEquals('User with the provided email exists but is inactive.', e.getMessage(), 'Unexpected exception message.');
        }
    }

    @isTest
    static void testCreateUser_NoMatchingUser() {
        // Arrange
        pccontactmgmt_loginhandler handler = new pccontactmgmt_loginhandler();
        Auth.UserData mockData = createMockUserData();

        // Act & Assert
        try {
            handler.createUser(null, mockData);
            System.assert(false, 'Expected an exception for no matching user.');
        } catch (System.DmlException e) {
            System.assertEquals('No matching active user found, and user creation is not allowed for this site.', e.getMessage(), 'Unexpected exception message.');
        }
    }

    @isTest
    static void testUpdateUser() {
        // Arrange
        pccontactmgmt_loginhandler handler = new pccontactmgmt_loginhandler();
        Auth.UserData mockData = createMockUserData();

        User testUser = new User(
            FirstName = 'Existing',
            LastName = 'User',
            Email = 'testuser@kkr.com.invalid',
            Username = 'existinguser@kkr.com.invalid',
            Alias = 'exuser',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Act
        handler.updateUser(testUser.Id, null, mockData);

        // Assert
        User updatedUser = [SELECT FirstName, LastName, Email FROM User WHERE Id = :testUser.Id];
        System.assertEquals('Existing', updatedUser.FirstName, 'FirstName should not have been updated');
        System.assertEquals('User', updatedUser.LastName, 'LastName should not have been updated');
        System.assertEquals('testuser@kkr.com.invalid', updatedUser.Email, 'Email should not have been updated');
    }

    private static Auth.UserData createMockUserData() {
        // Helper method to create a mock Auth.UserData object
        return (Auth.UserData) JSON.deserialize(
            '{ "identifier": "testUserId", "username": "testUsername", "firstName": "testFirstName", "lastName": "testLastName", "email": "testuser@kkr.com.invalid", "attributeMap": {} }',
            Auth.UserData.class
        );
    }
}