@IsTest
public class KcsApprovalProcessControllerTest {
    @IsTest
    public static void testApprovalProccess() {
        String reason = 'Please Approve';
        String recordtypeIdCKA =Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account acc = new Account();
        acc.Name = 'Testing';
        acc.CPGC_Institution_Type__c = '104027';
        acc.HQ_Country__c = 'United States';
        acc.RecordTypeId = recordtypeIdCKA;
        Insert acc;
        
        String recordtypeIdIntCon =Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact con = New Contact();
        con.LastName = 'Testing LastName';
        con.FirstName = 'Testing FirstName';
        con.Email = 'abc@gmail.com';
        con.Portal_Email__c = 'abc@gmail.com';
        con.AccountId = acc.Id;
        con.KCS_Contact_Country__c = 'United States';
        con.Contact_Id__c = '987';
        con.RecordTypeId = recordtypeIdIntCon;
        Insert con;
        
        Attribute_Group__c attGrp = new Attribute_Group__c();
        attGrp.Name = 'Meeting';
        Insert attGrp;
        List<Id> listContactAttrGroup = new List<Id>();
        String recordtypeIdConAttrType =Schema.SObjectType.Contact_Attribute_Type__c.getRecordTypeInfosByName().get('CPG Plus').getRecordTypeId();
        Contact_Attribute_Type__c conAttrType = new Contact_Attribute_Type__c();
        conAttrType.RecordTypeId = recordtypeIdConAttrType;
        conAttrType.Name = 'TetsingContactAttrType';
        conAttrType.Source__c = 'CPG';
        conAttrType.Active__c = true;
        conAttrType.Attribute_Id__c = 12345;
        conAttrType.Attribute_Group__c = attGrp.Id;
        Insert conAttrType;
        listContactAttrGroup.add(conAttrType.id);
        
       	String ContactId = con.Id;
        
        Boolean result = KcsApprovalProcessController.approvalProc(ContactId,reason,listContactAttrGroup);
        Boolean expectedValue =  false;
        System.assertEquals(expectedValue, result, 'Proccess not Executed Successfully While calling Approval Proccess some error we got and flag is set to true ');
        
        
        
        
        
    }
}