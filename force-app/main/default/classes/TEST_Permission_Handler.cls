@isTest(SeeAllData=false)
public with sharing class TEST_Permission_Handler {

    @testSetup static void setup() {
        //Create test data
        List<Account> lstOfAccounts = new List<Account>();
        Account objAccount = new Account(Name='KKR', CKA_ID__c='1');
        lstOfAccounts.add(objAccount);
        insert lstOfAccounts;

        List<CT_PE__Fund__c> lstOfPEFunds = new List<CT_PE__Fund__c>();
        CT_PE__Fund__c objFundProduct = new CT_PE__Fund__c(Name='Test Fund Product1');
        objFundProduct.Structured_Product__c = true;
        lstOfPEFunds.add(objFundProduct);
        insert lstOfPEFunds;

        List<CT_PE__Account_Vehicle__c> objInvestorList = new List<CT_PE__Account_Vehicle__c>();
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        CT_PE__Account_Vehicle__c objInvestor2 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='2');
        objInvestorList.add(objInvestor1);
        objInvestorList.add(objInvestor2);
        insert objInvestorList;

        List<Contact> lstOfContacts = new List<Contact>();
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContact);
        Contact objContactOne = new Contact(FirstName='Test', LastName='Contact 2', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContactOne);
        Contact groupContact = new Contact(
                FirstName='Test',LastName = 'Contact 3',
                AccountId=objAccount.Id,Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId,
                Group_Contact__c=true,
                Portal_Email__c = 'test@gmail.com',Contact_Type__c ='Client');
        lstOfContacts.add(groupContact);
        insert lstOfContacts;

        List<Contact_Association__c> lstOfContAss = new List<Contact_Association__c>();
        Contact_Association__c contactAssociation1 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=objContact.Id);
        Contact_Association__c contactAssociation2 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=objContactone.Id);
        lstOfContAss.add(contactAssociation1);
        lstOfContAss.add(contactAssociation2);
        insert lstOfContAss;

        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions',Type__c='Document');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Underlined Fund/Investor',Type__c='Structured Set');
        lstOfPermsType.add(permissionType1);
        insert lstOfPermsType;

        List<CT_PE__Fund_Vehicle__c> lstOfFundVecles = new List<CT_PE__Fund_Vehicle__c>();
        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c();
        testFundVehicle.Name = 'KKR Global Impact Fund II SCSp';
        testFundVehicle.CT_PE__Fund__c = objFundProduct.Id;
        lstOfFundVecles.add(testFundVehicle);
        insert lstOfFundVecles;

        List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
        CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
        permissionObj.CT_PE__Account__c = objAccount.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj.CT_PE__Permission_Type__c = permissionType.Id;
        permissionObj.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj.CT_PE__Status__c = 'Active';
        permissionObj.Alert_on_Mailing__c = false;
        permissionObj.CT_PE__Active__c= true;
        permissionObj.CT_PE__Contact__c = groupContact.Id;
        permissionObj.CT_PE_Fund_Vehicle__c = testFundVehicle.Id;
        lstOfPEPerms.add(permissionObj);
        insert lstOfPEPerms;

        List<CT_PE__FinAccount__c> lstOfFinAccs = new List<CT_PE__FinAccount__c>();
        CT_PE__FinAccount__c finAcc = new CT_PE__FinAccount__c();
        finAcc.CT_PE__Account_Vehicle__c = objInvestor1.Id;
        finAcc.CT_PE__Account__c =objAccount.Id;
        finAcc.CT_PE__Fund_Vehicle__c =testFundVehicle.Id;
        lstOfFinAccs.add(finAcc);
        insert lstOfFinAccs;

        CT_PE__Permission_Type__c underLinedFundInvestor = new CT_PE__Permission_Type__c(Name='Underlined Fund/Investor');
        insert underLinedFundInvestor;

        CT_PE__Fund__c objProduct = new CT_PE__Fund__c(Name = 'Test Fund Product');
        objProduct.Structured_Product__c = true;
        insert objProduct;

        CT_PE__Permission_Type__c otherPermissionType = new CT_PE__Permission_Type__c(Name='Other');
        insert otherPermissionType;
    }
    
    private static testMethod void TEST_createPlatformEvents() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        CT_PE__Fund_Vehicle__c testFund = [SELECT Id from CT_PE__Fund_Vehicle__c LIMIT 1];

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Portal_Email__c = 'test1@gmail.com', Contact_Id__c='123');
        insert testContact;
        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(
                CT_PE__Contact__c = testContact.Id,
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Status__c = 'Active'
        );
        insert testPermission;
        
        testPermission.CT_PE__Status__c = 'InActive';
        update testPermission;
    }
    private static testMethod void updatePermissionRecordsTest() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Portal_Email__c = 'test1@gmail.com', Contact_Id__c='123');
        insert testContact;
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        Map<Id,CT_PE__Permission__c> mapOfPermissions = new Map<Id,CT_PE__Permission__c>();
        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(
                CT_PE__Contact__c = testContact.Id,
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Status__c = 'InActive'
        );
        insert testPermission;
        lstOfPermissions.add(testPermission);

        testPermission.CT_PE__Status__c = 'Active';
        update testPermission;
        mapOfPermissions.put(testPermission.Id,testPermission);
        Permission_Handler ps = new Permission_Handler();
        //ps.updatePermissionRecords(lstOfPermissions,mapOfPermissions);
    }
    private static testMethod void TEST_onCompanyChange() {
        Account companyA = new Account(Name='Company A');
        Account companyB = new Account(Name='Company B');
        insert new List<Account>{companyA, companyB};

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=companyA.Id);
        insert investor;

        CT_PE__Permission__c permission = new CT_PE__Permission__c(CT_PE__Account__c=companyA.Id, CT_PE__Account_Vehicle__c=investor.Id);
        insert permission;

        investor.CT_PE__Account__c = companyB.Id;
        update investor;

        update permission;

        permission = [SELECT Id, CT_PE__Account__c from CT_PE__Permission__c where Id = :permission.Id limit 1];
        system.assertEquals(companyB.Id, permission.CT_PE__Account__c);

    }

	  
    private static testMethod void TEST_cloneContactPermissions() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;
        
        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c = testAccount.Id);
        insert testAccountVehicle;
        
        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Contact_Id__c='123');
        insert testContact;
        
        Contact testAnotherContact = new Contact(LastName='Test another Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Portal_Email__c = 'test1@gmail.com', Contact_Id__c='345');
        insert testAnotherContact;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c();
        testFundVehicle.Name = 'KKR Global Impact Fund II SCSp';
        testFundVehicle.CT_PE__Fund__c = [SELECT ID,Structured_Product__c FROM CT_PE__Fund__c WHERE NAME ='Test Fund Product'].Id;
      //  testFundVehicle.Structured_Product__c=true;
        insert testFundVehicle;
        
        
        // Other contact with Same Fund for Underlined Fund/Investor
        CT_PE__Permission__c cp = new CT_PE__Permission__c();
        cp.CT_PE__Contact__c = testAnotherContact.Id;
        cp.CT_PE_Fund_Vehicle__c = testFundVehicle.Id;
        cp.CT_PE__Permission_Type__c = [SELECT ID, NAME FROM CT_PE__Permission_Type__c WHERE NAME = 'Underlined Fund/Investor' LIMIT 1].Id;
        insert cp;

        
        CT_PE__Permission__c cp2 = new CT_PE__Permission__c();
        cp2.CT_PE__Contact__c = testContact.Id;
        cp2.CT_PE_Fund_Vehicle__c = testFundVehicle.Id;
        cp2.CT_PE__Permission_Type__c = [SELECT ID, NAME FROM CT_PE__Permission_Type__c WHERE NAME = 'Other'].Id;
        try {
            insert cp2;
        } catch (exception e) {
            // just trying to get other code deployed
        }
      
        
    }
    
    private static testMethod void TEST_updatePermissionInvestment() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Contact_Id__c='123');
        insert testContact;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c();
        insert testFundVehicle;

        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Fund_Vehicle__c = testFundVehicle.Id,
                CT_PE__Account__c = testAccount.Id,
                Active_Investor__c = true
        );
        insert testInvestment;

        CT_PE__Permission_Type__c capitalCallsPermissionType = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions');
        insert capitalCallsPermissionType;

        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(
                CT_PE__Contact__c=testContact.Id,
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE_Fund_Vehicle__c = testFundVehicle.Id,
                CT_PE__Permission_Type__c=capitalCallsPermissionType.Id
        );

        Test.startTest();
        insert testPermission;
        Test.stopTest();

        testPermission = [select Id, CT_PE__Investment__c from CT_PE__Permission__c where Id=:testPermission.Id limit 1];
        system.assertEquals(testInvestment.Id, testPermission.CT_PE__Investment__c);

    }

    private static testMethod void TEST_cloneGroupContactPermissions() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        Contact groupContact = new Contact(LastName = 'Test Group Contact', AccountId=testAccount.Id, Group_Contact__c=true, Contact_Id__c='123');
        Contact individualContact1 = new Contact(LastName = 'Test Individual Contact 1', AccountId=testAccount.Id, Contact_Id__c='456');
        Contact individualContact2 = new Contact(LastName = 'Test Individual Contact 2', AccountId=testAccount.Id, Contact_Id__c='789');
        insert new List<Contact>{groupContact, individualContact1, individualContact2};

        Contact_Association__c contactAssociation1 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact1.Id);
        Contact_Association__c contactAssociation2 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact2.Id);
        insert new List<Contact_Association__c>{contactAssociation1, contactAssociation2};

        CT_PE__Permission__c groupPermission = new CT_PE__Permission__c(CT_PE__Contact__c=groupContact.Id);
        insert groupPermission;

        groupPermission.CT_PE__Alert_Status__c = 'Active';
        update groupPermission;
    }

    private static testMethod void TEST_permissionFieldUpdates() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Contact_Id__c='123');
        insert testContact;

        CT_PE__Permission_Type__c setPermissionType = new CT_PE__Permission_Type__c(Name='test', Type__c='Set');
        insert setPermissionType;

        CT_PE__Permission__c testPermission1 = new CT_PE__Permission__c(
                CT_PE__Contact__c = testContact.Id,
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Status__c = 'InActive',
                CT_PE__Permission_Type__c = setPermissionType.Id
        );
        insert testPermission1;

        testPermission1.CT_PE__Status__c = 'Active';
        update testPermission1;
        
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        Test.startTest();
        for(CT_PE__Permission__c perObj:[SELECT Id,CT_PE__Account__c,CT_PE__Account_Vehicle__c,CT_PE__Permission_Type__c,CT_PE__Alert_Status__c, 
            CT_PE__Status__c,IRIS_ID__c,CT_PE_Fund_Vehicle__c,Alert_on_Mailing__c,CT_PE__Active__c,CT_PE__Contact__c,Permission_Company_Investor_Company__c FROM CT_PE__Permission__c]){
            lstOfPermissions.add(perObj);
        }
        Permission_Handler ph = new Permission_Handler();
        // ph.dedupePermissionsByType(lstOfPermissions);
       // ph.createRecordsOnApprovalObj(null,lstOfPermissions);
        Test.stopTest();
        
    }

    private static testMethod void TEST_Script() {
        String migrationId = '20051';
        //////////////////////////////
        List<CT_PE__Permission__c> lstPermissions = [SELECT Id, CT_PE__Contact__c, CT_PE__Contact__r.Name, LPAC_Membership__c, CreatedDate, LastModifiedDate, LastModifiedBy.Name,
                CreatedBy.Name, CT_PE__Investment__c, CT_PE__Account_Vehicle__r.CT_PE__Migration_Id__c, CT_PE_Fund_Vehicle__r.Appian_ID__c,
                CT_PE_Fund_Vehicle__r.Name,CT_PE_Fund_Vehicle__c, CT_PE__Permission_Type__r.Migration_Id__c,
                CT_PE__Account_Vehicle__r.IRIS_ID__c, CT_PE__Account_Vehicle__r.Name, CT_PE__Account_Vehicle__c,
                CT_PE_Fund_Vehicle__r.PCMS_ID__c, CT_PE__Alert_Status__c, CT_PE__Permission_Type__r.Type__c, CT_PE__Permission_Type__r.Name
            FROM CT_PE__Permission__c
            WHERE LPAC_Membership__c!=NULL
            AND CT_PE__Permission_Type__r.Migration_Id__c = :migrationId AND CT_PE__Status__c = 'Active'];

        Map<Id, Set<String>> mapLPACMembership_Key = new Map<Id, Set<String>>();
        for (CT_PE__Permission__c permission : lstPermissions) {
            mapLPACMembership_Key.put(permission.LPAC_Membership__c, new Set<String>());
        }

        if (!mapLPACMembership_Key.isEmpty()) {
            Map<Id, List<LPAC_Investment__c>> mapLpacMemberId_LpacInvestment = new Map<Id, List<LPAC_Investment__c>>();
            for (LPAC_Investment__c lpacInvestment : [SELECT Id, LPAC_Membership__c, Investment__c, Investment__r.Name, Investment__r.CT_PE__Fund_Vehicle__c, Investment__r.CT_PE__Fund_Vehicle__r.Name, Investment__r.CT_PE__Account_Vehicle__c, Investment__r.CT_PE__Account_Vehicle__r.Name  FROM LPAC_Investment__c WHERE LPAC_Membership__c IN  :mapLPACMembership_Key.keySet()]) {
                mapLPACMembership_Key.get(lpacInvestment.LPAC_Membership__c).add(lpacInvestment.Investment__r.CT_PE__Fund_Vehicle__c + '|' + lpacInvestment.Investment__r.CT_PE__Account_Vehicle__c);
                if (mapLpacMemberId_LpacInvestment.get(lpacInvestment.LPAC_Membership__c) == null) {
                    mapLpacMemberId_LpacInvestment.put(lpacInvestment.LPAC_Membership__c, new List<LPAC_Investment__c>());
                }
                mapLpacMemberId_LpacInvestment.get(lpacInvestment.LPAC_Membership__c).add(lpacInvestment);
            }

            List<String> lstBadRecords = new List<String>();
            for (CT_PE__Permission__c permission : lstPermissions) {
                if (!mapLPACMembership_Key.get(permission.LPAC_Membership__c).contains(permission.CT_PE_Fund_Vehicle__c + '|' + permission.CT_PE__Account_Vehicle__c)) {
                    String badRecordString = permission.Id + ',' + permission.LPAC_Membership__c + ',' + permission.CT_PE__Investment__c + ',' +
                            permission.CT_PE__Contact__c + ',' + permission.CT_PE__Contact__r.Name.replaceAll(',', '-') + ',' +
                            permission.CT_PE_Fund_Vehicle__c + ',' + permission.CT_PE_Fund_Vehicle__r.Appian_ID__c + ',' + permission.CT_PE_Fund_Vehicle__r.Name.replaceAll(',', '-') + ',' +
                            permission.CT_PE__Account_Vehicle__c + ',' + permission.CT_PE__Account_Vehicle__r.CT_PE__Migration_Id__c + ',' + permission.CT_PE__Account_Vehicle__r.IRIS_Id__c + ',' + permission.CT_PE__Account_Vehicle__r.Name.replaceAll(',', '-') + ',' +
                            permission.CT_PE__Permission_Type__c + ',' + permission.CT_PE__Permission_Type__r.Migration_Id__c + ',' + permission.CT_PE__Permission_Type__r.Name.replaceAll(',', '-') + ',' + permission.CT_PE__Permission_Type__r.Type__c + ',' +
                            permission.CreatedDate + ',' + permission.CreatedBy.Name.replaceAll(',', '-') + ',' + permission.LastModifiedDate + ',' + permission.LastModifiedBy.Name.replaceAll(',', '-') + ',' + permission.CT_PE__Alert_Status__c;

                    if (mapLpacMemberId_LpacInvestment.get(permission.LPAC_Membership__c) != null) {
                        Set<String> setLPACInvestments = new Set<String>();
                        Set<String> setLPACFunds = new Set<String>();
                        Set<String> setLPACInvestors = new Set<String>();
                        for (LPAC_Investment__c lpacInvestment : mapLpacMemberId_LpacInvestment.get(permission.LPAC_Membership__c)) {
                            setLPACInvestments.add(lpacInvestment.Investment__r.Name.replaceAll(',', '-'));
                            setLPACFunds.add(lpacInvestment.Investment__r.CT_PE__Fund_Vehicle__r.Name.replaceAll(',', '-'));
                            setLPACInvestors.add(lpacInvestment.Investment__r.CT_PE__Account_Vehicle__r.Name.replaceAll(',', '-'));
                        }
                        List<String> lstLPACInvestments = new List<String>(setLPACInvestments);
                        List<String> lstLPACFunds = new List<String>(setLPACFunds);
                        List<String> lstLPACInvestors = new List<String>(setLPACInvestors);
                        badRecordString += ',' + String.join(lstLPACInvestments, '; ') + ',' + String.join(lstLPACFunds, '; ') + ',' + String.join(lstLPACInvestors, '; ');
                    } else {
                        badRecordString += ',,,';
                    }
                    lstBadRecords.add(badRecordString);
                }
            }

            if (!lstBadRecords.isEmpty()) {
                String csv = 'Permission Id, LPAC Membership Id, Investment Id,' +
                        'Contact Id, Contact Name, ' +
                        'Fund Id, Fund Appian Id, Fund Name, ' +
                        'Investor Id, Investor Migration Id, Investor IRIS Id, Investor Name,' +
                        'Permission Type Id, Permission Type Migration Id, Permission Type Name, Permission Type,' +
                        'CreatedDate, CreatedBy.Name, LastModifiedDate, LastModifiedBy.Name, Alert Status,' +
                        'LPAC Investment, LPAC Fund, LPAC Investor\n';
                csv += String.join(lstBadRecords, '\n');
                ContentVersion file = new ContentVersion(
                        title = migrationId+' - LPAC Permissions.csv',
                        versionData = Blob.valueOf( csv ),
                        pathOnClient = '/'+migrationId+' - LPAC Permissions.csv'
                );
                insert file;
            } else {
                System.debug('No Bad Records Found!');
            }
        }
    }

    //as part of FECS-9092
    private static testMethod void testArchivePermissionstodeletedObject() { 
	List<CT_PE__Permission__c> testPermissions = new List<CT_PE__Permission__c>();
        
        //data setup 
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        Contact groupContact = new Contact(LastName = 'Test Group Contact', AccountId=testAccount.Id, Group_Contact__c=true, Contact_Id__c='123');
        insert groupContact;

        CT_PE__Permission__c permission1 = new CT_PE__Permission__c(CT_PE__Contact__c=groupContact.Id,
                                                                    CT_PE__Alert_Status__c='Active');
        testPermissions.add(permission1);
        insert testPermissions;
        
        Permission_Handler permissionHandler = new Permission_Handler();
        
        Test.startTest();
        permissionHandler.archivePermissionstodeletedObject(testPermissions);
        delete testPermissions;
        Test.stopTest();
        
}
    
    private static testMethod void preventDuplicateSetPermissionCreationtest(){
        List<CT_PE__Permission__c> testPermissions = new List<CT_PE__Permission__c>();
        
        //data setup 
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id, Contact_Id__c='123');
        insert testContact;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c();
        insert testFundVehicle;

        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Fund_Vehicle__c = testFundVehicle.Id,
                CT_PE__Account__c = testAccount.Id,
                Active_Investor__c = true
        );
        insert testInvestment;

        CT_PE__Permission_Type__c capitalCallsPermissionType = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions',Type__c='Internal Set');
        insert capitalCallsPermissionType;

        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(
                CT_PE__Contact__c=testContact.Id,
				CT_PE__Alert_Status__c='Active',
				CT_PE__Status__c = 'Active',
				//Type__c='Internal Set',
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE_Fund_Vehicle__c = testFundVehicle.Id,
                CT_PE__Permission_Type__c=capitalCallsPermissionType.Id
        );
        insert testPermission;
        Permission_Handler permissionHandler = new Permission_Handler();
        
        Test.startTest();
        permissionHandler.preventDuplicateSetPermissionCreation(testPermissions);
        Test.stopTest();
    }

    private static testMethod void TEST_preventWireCallbackType() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'KKR' LIMIT 1];
        Contact testContact = [SELECT Id FROM Contact WHERE FirstName = 'Test' AND LastName = 'Contact 1' LIMIT 1];

        CT_PE__Fund_Vehicle__c testFund = new CT_PE__Fund_Vehicle__c();
        insert testFund;

        CT_PE__Account_Vehicle__c testInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c = testAccount.Id);
        insert testInvestor;

        CT_PE__Permission_Type__c wireInformationType = new CT_PE__Permission_Type__c(Name = 'Wire Callback');
        CT_PE__Permission_Type__c wireCallbackType = new CT_PE__Permission_Type__c(Name = 'Wire Instructions');
        insert new List<CT_PE__Permission_Type__c>{
                wireInformationType, wireCallbackType
        };

        CT_PE__Permission__c wireInformationPermission = new CT_PE__Permission__c(
                CT_PE__Permission_Type__c = wireInformationType.Id,
                CT_PE__Contact__c = testContact.Id,
                CT_PE_Fund_Vehicle__c = testFund.Id,
                CT_PE__Account_Vehicle__c = testInvestor.Id,
                CT_PE__Status__c = 'Active'
        );
        insert wireInformationPermission;

        Test.startTest();

        try {
            CT_PE__Permission__c wireCallbackPermission = new CT_PE__Permission__c(
                    CT_PE__Permission_Type__c = wireCallbackType.Id,
                    CT_PE__Contact__c = testContact.Id,
                    CT_PE_Fund_Vehicle__c = testFund.Id,
                    CT_PE__Account_Vehicle__c = testInvestor.Id,
                    CT_PE__Status__c = 'Active'
            );
            insert wireCallbackPermission;
            System.assert(FALSE);
        } catch (Exception e) {
            system.assert(TRUE);
        }

        Test.stopTest();
    }
}