@isTest
private class TEST_RIO_PermissionActionsBatchApex {
	
    @isTest static void testBatchApex() {
        RIO_Permission_Action__c action = new RIO_Permission_Action__c();
        action.Name = 'Test';
        action.Status__c = 'Submitted';
        action.Type__c = 'Permission';
        action.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        insert action;
        
        Contact con  = new Contact();
        con.lastName = 'test';
        insert con;
        
        RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
        actionItem.RIO_Permission_Action__c = action.Id;
        actionItem.Completed__c = false;
        actionItem.Type__c = 'Delete';
        actionItem.Source_Field__c = 'CT_PE__Contact__c';
        actionItem.Source_Value__c = con.Id;
        insert actionItem;
        
        CT_PE__Permission__c perm = new CT_PE__Permission__c();
        perm.CT_PE__Status__c = 'Active';
        insert perm;
        
        Test.startTest();
        	Database.executeBatch(new RIO_PermissionActionsBatchApex());
        Test.stopTest();
    }
}