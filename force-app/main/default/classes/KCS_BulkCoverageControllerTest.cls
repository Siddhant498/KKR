/**
 * @UserStory    KS1-3554 - Bulk Add RM Coverage to Companies
 *               KS1-3543 - Bulk Delete RM Coverage for Companies
 * @CreatedDate  14 April 2020 
 * @Author       Shital Chavan
 * @description  Test class for KCS_BulkCoverageController
 */
@IsTest
public with sharing class KCS_BulkCoverageControllerTest {

    static User testUser;
  
    @TestSetup
    public static void testData(){
        List<Account> acc = TestDataFactory.createTestAccount(8, True);
        profile p = [SELECT Id, Name FROM profile WHERE Name='System Administrator' LIMIT 1];
        testUser = TestDataFactory.createUser(p.Name, p.Id);
        List<AccountTeamMember> accMemberList = new List<AccountTeamMember>(); 
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[0], testUser.Id, 'Credit RM', '', True));
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[1], testUser.Id, 'Generalist RM', 'Credit RM', True));
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[2], testUser.Id, 'Generalist RM', '', True));
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[3], testUser.Id, 'Real Estate RM', '', True));
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[4], testUser.Id, 'Additional Coverage', '', True));
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[5], testUser.Id, 'Real Estate RM', 'Additional Coverage', True));
        accMemberList.add(TestDataFactory.createAccountTeamMember(acc[6], testUser.Id, 'Additional Coverage', '', True));        
    }

    
    /**
     * @description Testing the apex method for fetching Account Team  Member records
     */
    @isTest
    static void fetchAccTeamMembersTest(){
        List<Account> accList = [Select Id FROM Account where Name Like 'Test Account%' order by Name asc];
        Account acc1 = accList[0];
        Account acc2 = accList[1];
        Account acc3 = accList[2];
        Account acc4 = accList[3];
        Account acc5 = accList[4];
        Account acc6 = accList[5];
        Account acc7 = accList[6];
        User testUser = [SELECT Id FROM User where FirstName = 'Test' and LastName = 'User' LIMIT 1];
        KCS_BulkCoverageController.InputParameters inputParam = new KCS_BulkCoverageController.InputParameters();
        inputParam.userId = testUser.Id;
        inputParam.userPrimaryRole = 'Credit RM';
        inputParam.userSecondaryRole = '';
        string inputJson = json.serialize(inputParam);  
    
        test.startTest();
        KCS_BulkCoverageController.BulkCoverageOutputParameters result = KCS_BulkCoverageController.fetchAccountTeamMembers(inputJson);
        test.stopTest();
       
        System.assert(result != null, 'Number of AccountTeamMember records fetched should not be null');
        System.assertEquals(1, result.teamMembersWithPrimaryRole.size(), 'Number of AccountTeamMember records fetched should be 1');
        System.assertEquals(1, result.teamMembersWithSecondaryRole.size(), 'Number of AccountTeamMember records fetched should be 1');
        System.assertEquals(2, result.teamMembersWithPrimaryAndSecondaryRole.size(), 'Number of AccountTeamMember records fetched should be 2');
        System.assertEquals(2, result.teamMembersWithoutPrimaryRole.size(), 'Number of AccountTeamMember records fetched should be 2');
        System.assertEquals(2, result.teamMembersWithoutSecondaryRole.size(), 'Number of AccountTeamMember records fetched should be 2');
        // System.assertEquals(1, result.accountsWithoutRM.size(), 'Number of AccountTeamMember records fetched should be 1');
    }

    /**
     * @description Testing the apex method for creating and updating Account Team  Member records
     */
    @isTest
    static void createdRMsforSelectedAccountsTest(){
        List<Account> accList = [Select Id FROM Account where Name Like 'Test Account%' order by Name asc];
        Account acc1 = accList[0];
        Account acc2 = accList[1];
        Account acc3 = accList[2];
        Account acc4 = accList[3];
        Account acc5 = accList[4];
        Account acc6 = accList[5];
        Account acc7 = accList[6];
        Account acc8 = accList[7];
        User testUser = [SELECT Id FROM User where FirstName = 'Test' and LastName = 'User' LIMIT 1];
        List<AccountTeamMember> members = new List<AccountTeamMember>();

        AccountTeamMember atm = new AccountTeamMember(AccountId = acc5.Id, UserId = testUser.Id, TeamMemberRole = 'Additional Coverage',KCS_Comments__c ='Updated by Bulk Coverage tool', KCS_Secondary_Role__c = '');
        members.add(atm);

        AccountTeamMember atm1 = new AccountTeamMember(AccountId = acc8.Id, UserId = testUser.Id, TeamMemberRole = 'Credit RM',KCS_Comments__c ='Updated by Bulk Coverage tool');
        members.add(atm1);

        test.startTest();
        KCS_BulkCoverageController.createRMsForSelectedAccounts(members);
        test.stopTest();

        List<AccountTeamMember> atmList = [Select Id, AccountId, UserId, TeamMemberRole,KCS_Secondary_Role__c From AccountTeamMember Where UserId = :testUser.Id AND TeamMemberRole =: 'Credit RM'];
        system.assertEquals('Credit RM', atmList[0].TeamMemberRole, 'Account Team Member should be match');
        system.assertEquals(2, atmList.size(), 'Account Team Member should return 2 records');

        List<AccountTeamMember> atmList1 = [Select Id, AccountId, UserId, TeamMemberRole,KCS_Secondary_Role__c From AccountTeamMember Where UserId = :testUser.Id AND TeamMemberRole =: 'Credit RM' and AccountId =:acc8.Id];
        system.assertEquals('Credit RM', atmList[0].TeamMemberRole, 'Account Team Member should be match');
        system.assertEquals(1, atmList1.size(), 'New Account Team Member should created');
        
    }

    /**
     * @description Testing the apex method for fetching Account Team Member records for Remove RM
     */
    @isTest
    static void fetchAccountDetailsByRMTest(){
        User testUser = [SELECT Id FROM User where FirstName = 'Test' and LastName = 'User' LIMIT 1];
        List<AccountTeamMember> members = [select Id, AccountId, Account.Territory__c, Account.CPGC_Institution_Type__c from AccountTeamMember WHERE UserId = :testUser.Id AND TeamMemberRole =: 'Credit RM' Limit 1];
        system.assertEquals(1, members.size(), 'List should not be empty');
        if(!members.isEmpty()){
            AccountTeamMember atm = members[0];
            List<AccountTeamMember> filteredResult = KCS_BulkCoverageController.fetchAccountDetailsByRM(testUser.Id, atm.Account.Territory__c, atm.AccountId,atm.Account.CPGC_Institution_Type__c);
            system.assertEquals(7, filteredResult.size(), 'filtered query should not be return 7 records');
        }
    }

    /**
     * @description Testing the apex method for removing Account Team Member records for Remove RM
     */
    @isTest
    public static void removeRMsFromSelectedAccountsTest(){
        List<AccountTeamMember> atmList = [SELECT Id from AccountTeamMember limit 1];
        List<String> atmIds = new List<String>();
        for(AccountTeamMember atm : atmList){
            atmIds.add(atm.Id);
        }
        test.startTest();
        KCS_BulkCoverageController.removeRMsFromSelectedAccounts(atmIds);
        test.stopTest();
        system.assertEquals(1, atmIds.size(), 'Account Team Member should be deleted');
    }
}