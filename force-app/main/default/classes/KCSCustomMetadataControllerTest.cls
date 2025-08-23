@IsTest
public class KCSCustomMetadataControllerTest {
    @testSetup
    public static void preparedata(){
        User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User';
        newUser.Username = 'testuse00r@kkr.com.invalid';
        newUser.Email = 'testuser@kkr.com.invalid';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.ProfileId = [SELECT Id FROM Profile WHERE Name = 'KCS-Product Strategy' LIMIT 1].Id;
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.LanguageLocaleKey = 'en_US';
        newUser.LocaleSidKey = 'en_US';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        Insert newUser;
        
        PermissionSet permissionSet = [SELECT Id FROM PermissionSet WHERE Name = 'KCS_Product_Strategy' LIMIT 1];
        
        PermissionSetAssignment psa = new PermissionSetAssignment(
            AssigneeId = newUser.id,
            PermissionSetId = permissionSet.Id
        );
		insert psa;
        
    }
     @isTest
    static void testGetDashboradLink() {
        User usr = [Select id from User Where Alias = 'tuser' limit 1];
        List<KCS_Custom_Links__mdt> mdtList1 = new List<KCS_Custom_Links__mdt>();
        List<KCS_Custom_Links__mdt> mdtList2 = new List<KCS_Custom_Links__mdt>();
        system.RunAs(usr){
            mdtList1 = KCSCustomMetadataController.getHomePageDashboard();
            mdtList2 = KCSCustomMetadataController.getTableauDashboard();
        }
        Assert.isTrue(mdtList1.size() > 0, 'Link Not available');
        Assert.isTrue(mdtList2.size() > 0, 'Link Not available');
        
    }

}