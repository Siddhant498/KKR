@isTest(SeeAllData=false)
public with sharing class TEST_LPAC_AutomatedPerm {   

    private static string getContactRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'External Contact' LIMIT 1].Id;        
    }      
    
    private static Contact CreateContact()
    {
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '9794323';
        cpgContact.Employee_Id__c = '9794323';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='First 9794323';
        cpgContact.LastName='Last 9794323';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = 'portalUserTest';
        cpgContact.Email =  '9794323.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = '9794323.apex.test@test.com';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        
        cpgContact.RecordTypeId = getContactRecordTypeID();
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany('9794323').Id;
        INSERT cpgContact;
        return cpgContact;
    }
    private static Contact CreateContact1()
    {
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '1123232';
        cpgContact.Employee_Id__c = '1123232';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='First 1123232';
        cpgContact.LastName='Last 1123232';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = '1123232portalUserTest';
        cpgContact.Email =  '1123232.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = '1123232.apex.test@test.com';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        
        cpgContact.RecordTypeId = getContactRecordTypeID();
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany('1123232').Id;
        INSERT cpgContact;
        return cpgContact;
    }
    private static Contact CreateContact2()
    {
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '4888993';
        cpgContact.Employee_Id__c = '4888993';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='First 4888993';
        cpgContact.LastName='Last 4888993';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = '4888993portalUserTest';
        cpgContact.Email =  '4888993.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = '4888993.apex.test@test.com';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        
        cpgContact.RecordTypeId = getContactRecordTypeID();
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany('4888993').Id;
        INSERT cpgContact;
        return cpgContact;
    }
    private static Contact CreateContact3()
    {
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '9994783';
        cpgContact.Employee_Id__c = '9994783';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='First 9994783';
        cpgContact.LastName='Last 9994783';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = '9994783';
        cpgContact.Email =  '9994783.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = '9994783.apex.test@test.com';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        
        cpgContact.RecordTypeId = getContactRecordTypeID();
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany('9994783').Id;
        INSERT cpgContact;
        return cpgContact;
    }
    private static Contact CreateContact4()
    {
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '46352123';
        cpgContact.Employee_Id__c = '46352123';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='First 46352123';
        cpgContact.LastName='Last 46352123';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = '46352123';
        cpgContact.Email =  '46352123.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = '46352123.apex.test@test.com';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        
        cpgContact.RecordTypeId = getContactRecordTypeID();
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany('46352123').Id;
        INSERT cpgContact;
        return cpgContact;
    }
    private static Contact CreateContact5()
    {
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '5555555';
        cpgContact.Employee_Id__c = '5555555';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='First 5555555';
        cpgContact.LastName='Last 5555555';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = '5555555';
        cpgContact.Email =  '5555555.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = '5555555.apex.test@test.com';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        
        cpgContact.RecordTypeId = getContactRecordTypeID();
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany('5555555').Id;
        INSERT cpgContact;
        return cpgContact;
    }
    private static Account setupCompany(string ckaId)
    {
        Account cpgCompany = new Account();
        cpgCompany.CKA_ID__c = ckaId;
        cpgCompany.Company_Id__c = ckaId;
        cpgCompany.Name = ckaId;
        cpgCompany.RecordTypeId = getCKARecordTypeID();
        insert cpgCompany;
        return cpgCompany;
    }
    
    private static CT_PE__Fund__c CreateProduct(string prodId)
    {
        CT_PE__Fund__c prod = new CT_PE__Fund__c();
        prod.Name = 'Test Product '+prodId;
        prod.Is_Active__c = true;
        prod.Appian_ID__c = prodId;
        prod.Asset_Sub_Class__c = 'Infra';
        prod.CT_PE__Class__c = 'Real Assets';
        prod.CT_PE__Type__c = 'Flagship';
        
        INSERT prod;
        return prod;
    }
    
    
    private static string getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
    }
    
    private static LPAC_Membership__c CreateLPACMemb(Id contactId, Id productId)
    {
        LPAC_Membership__c newLPAC = new LPAC_Membership__c();        
        newLPAC.Contact__c = contactId;
		newLPAC.Role__c = 'Member';        
        newLPAC.Fund_Product__c = productId;
        insert newLPAC;
        return newLPAC;
    }
    
    private static LPAC_Membership__c UpdateLPACMemb(LPAC_Membership__c lpac,Id contactId)
    {
        lpac.Contact__c = contactId;  
        UPDATE lpac;
        return lpac;
    }
    
    private static CT_PE__Fund_Vehicle__c CreateFund()
    {
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c();
        newFund.Appian_ID__c = '2137934';
        newFund.PCMS_ID__c = '1231235';
        newFund.Name = 'Test Fund 123';
        newFund.CT_PE__Short_Name__c = 'Short Name';
        newFund.Vehicle_Type__c = 'Main Vehicle';
        newFund.AKA_Name_s__c = 'Aka name';
        newFund.CPG_ID__c = '1237342';
        newFund.Commitment_Currency__c = 'USD';
        newFund.Is_Active__c = true;
        INSERT newFund;
        return newFund;
    }
    private static CT_PE__Fund_Vehicle__c CreateFund1()
    {
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c();
        newFund.Appian_ID__c = '888391';
        newFund.PCMS_ID__c = '888391';
        newFund.Name = 'Test Fund 888391';
        newFund.CT_PE__Short_Name__c = 'Short Name';
        newFund.Vehicle_Type__c = 'Main Vehicle';
        newFund.AKA_Name_s__c = 'Aka name';
        newFund.CPG_ID__c = '888391';
        newFund.Commitment_Currency__c = 'USD';
        newFund.Is_Active__c = true;
        INSERT newFund;
        return newFund;
    }
    private static CT_PE__Account_Vehicle__c CreateInvestor()
    {
        CT_PE__Account_Vehicle__c newInvestor = new CT_PE__Account_Vehicle__c();
        newInvestor.Discretionary_Type__c = 'KKR';
        newInvestor.Entity_Id__c = '543534';
        newInvestor.Legal_Name__c = 'New Investor 123';
        newInvestor.KKR_Entity__c = true;
        newInvestor.Investor_Type__c = 'LP';
        newInvestor.Accredited_Investor__c = true;
        newInvestor.Discretionary_Investor__c = true;
        newInvestor.Officers__c = true;
        newInvestor.Qualified_Purchaser__c = true;
        newInvestor.Name = 'New Investor 123';
        newInvestor.Is_Active__c = true;
        newInvestor.IRIS_ID__c = '5489432';
        newInvestor.CT_PE__Account__c = setupCompany('1327982').Id;
        
        INSERT newInvestor;
        return newInvestor;            
    }
     private static CT_PE__Account_Vehicle__c CreateInvestor1()
    {
        CT_PE__Account_Vehicle__c newInvestor = new CT_PE__Account_Vehicle__c();
        newInvestor.Discretionary_Type__c = 'KKR';
        newInvestor.Entity_Id__c = '888391';
        newInvestor.Legal_Name__c = 'New Investor 888391';
        newInvestor.KKR_Entity__c = true;
        newInvestor.Investor_Type__c = 'LP';
        newInvestor.Accredited_Investor__c = true;
        newInvestor.Discretionary_Investor__c = true;
        newInvestor.Officers__c = true;
        newInvestor.Qualified_Purchaser__c = true;
        newInvestor.Name = 'New Investor 888391';
        newInvestor.Is_Active__c = true;
        newInvestor.IRIS_ID__c = '888391';
        newInvestor.CT_PE__Account__c = setupCompany('888391').Id;
        
        INSERT newInvestor;
        return newInvestor;            
    }
    
    private static CT_PE__Finaccount__c CreateInv()
    {
        CT_PE__Account_Vehicle__c newInvestor = CreateInvestor();
        CT_PE__Fund_Vehicle__c newFund = CreateFund();
        
        CT_PE__Finaccount__c newInv = new CT_PE__Finaccount__c();
        newInv.CT_PE__Account_Vehicle__c = newInvestor.Id;
        newInv.CT_PE__Fund_Vehicle__c = newFund.Id;
        newInv.CT_PE__Account__c = newInvestor.CT_PE__Account__c;
        
        INSERT newInv;
        return newInv;
    }
    
    private static CT_PE__Finaccount__c CreateInv1()
    {
        CT_PE__Account_Vehicle__c newInvestor = CreateInvestor1();
        CT_PE__Fund_Vehicle__c newFund = CreateFund1();
        
        CT_PE__Finaccount__c newInv = new CT_PE__Finaccount__c();
        newInv.CT_PE__Account_Vehicle__c = newInvestor.Id;
        newInv.CT_PE__Fund_Vehicle__c = newFund.Id;
        newInv.CT_PE__Account__c = newInvestor.CT_PE__Account__c;
        
        INSERT newInv;
        return newInv;
    }
    
    private static LPAC_Investment__c CreateLPACInv(Id lpacId, Id invId)
    {
        LPAC_Investment__c newInv = new LPAC_Investment__c();
        newInv.LPAC_Membership__c = lpacId;
        newInv.Investment__c = invId;
        
        INSERT newInv;
        return newInv;        
    }
    private static LPAC_Investment__c UpdateLPACInv(LPAC_Investment__c lpacInv, Id invId)
    {
        lpacInv.Investment__c = invId;
        
        update lpacInv;
        return lpacInv;        
    }
    private static Interested_Parties__c CreateAltIntParty(Id lpacId, Id contactId)
    {
        Interested_Parties__c newIntParty = new Interested_Parties__c();
        newIntParty.LPAC_Membership__c = lpacId;
        newIntParty.Contact__c = contactId;
        
        INSERT newIntParty;
        return newIntParty;        
    }    
    private static Interested_Parties__c UpdateAltIntParty(Interested_Parties__c intParty, Id contactId)
    {
        intParty.Contact__c = contactId;        
        UPDATE intParty;
        return intParty;        
    }
    private static CT_PE__Permission_Type__c CreateLPACPermType()
    {
        CT_PE__Permission_Type__c newPermType = new CT_PE__Permission_Type__c();
        newPermType.Name = 'LPAC';
        newPermType.Migration_Id__c = '20051';
        
        INSERT newPermType;
        return newPermType;
    }
       
    public static testMethod void test_LPAC_Insert(){      
        Test.startTest();
        LPAC_Automated_Perm_Handler handler = new LPAC_Automated_Perm_Handler();
        CT_PE__Permission_Type__c permType = CreateLPACPermType();
        Contact newContact = CreateContact();
        List<Id> contactIds = new List<Id>();
        
        contactIds.Add(newContact.Id);
        CT_PE__Fund__c newProd = CreateProduct('3127943');
        LPAC_Membership__c newLPAC = CreateLPACMemb(newContact.Id,newProd.Id);    
        CT_PE__Finaccount__c newInv = CreateInv();
        LPAC_Investment__C newLPACInv = CreateLPACInv(newLPAC.Id, newInv.Id);
        
        
        List<Id> foo3 = handler.getLPACContacts(newLPAC.Id);
        system.assertEquals(foo3,contactIds);
        
        CT_PE__Permission__c generatedPerm = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newContact.Id];
        CT_PE__Finaccount__c foundInv = [SELECT ID,
                                         CT_PE__Fund_Vehicle__c,
                                         CT_PE__Account_Vehicle__c
                                         FROM CT_PE__Finaccount__c WHERE ID =: newInv.Id];
        
        System.assertEquals(generatedPerm.CT_PE_Fund_Vehicle__c,foundInv.CT_PE__Fund_Vehicle__c);
        System.assertEquals(generatedPerm.CT_PE__Account_Vehicle__c,foundInv.CT_PE__Account_Vehicle__c);
        System.assertEquals(generatedPerm.CT_PE__Permission_Type__c,permType.Id);
        System.assertEquals(generatedPerm.CT_PE__Contact__c,newContact.Id);
        
        Contact newIntPartyContact = CreateContact1();
        Interested_Parties__c newIntParty = CreateAltIntParty(newLPAC.Id,newIntPartyContact.Id);
        
        CT_PE__Permission__c intPartyPerm = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newIntPartyContact.Id];
        
        System.assertEquals(intPartyPerm.CT_PE__Permission_Type__c,permType.Id);
        System.assertEquals(intPartyPerm.CT_PE__Contact__c,newIntPartyContact.Id);
        
        
        // Update LPAC
        Contact newLPACMembCont = CreateContact2();
        newLPAC.Contact__c = newLPACMembCont.Id;     
        UPDATE newLPAC;
            
        CT_PE__Permission__c updatedLPAC = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newLPACMembCont.Id];
        
        System.assertEquals(updatedLPAC.CT_PE__Permission_Type__c,permType.Id);  
        System.assertEquals(updatedLPAC.CT_PE__Contact__c,newLPACMembCont.Id);    
        
        Contact newAltParty = CreateContact3();
        newIntParty.Contact__c = newAltParty.Id;
        UPDATE newIntParty;
        
        CT_PE__Permission__c updatedAltParty = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newAltParty.Id];
        
        System.assertEquals(updatedAltParty.CT_PE__Permission_Type__c,permType.Id);
        System.assertEquals(updatedAltParty.CT_PE__Contact__c,newAltParty.Id);    
        
        
        Contact secondLPACContact = CreateContact4();
        CT_PE__Fund__c secProd = CreateProduct('6777844');
        LPAC_Membership__c secLPAC = CreateLPACMemb(secondLPACContact.Id,secProd.Id);    
        CT_PE__Finaccount__c secInv = CreateInv1();
        LPAC_Investment__C secLPACInv = CreateLPACInv(secLPAC.Id, secInv.Id);
        
        DELETE newIntParty;
        
        List<CT_PE__Permission__c> deletedAltParty = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newAltParty.Id];
        system.assertEquals(deletedAltParty.size(),0);
        
       
            
        
        Test.stopTest();        
    }
    public static testMethod void test_LPACInv_Delete(){      
        Test.startTest();
        LPAC_Automated_Perm_Handler handler = new LPAC_Automated_Perm_Handler();
        CT_PE__Permission_Type__c permType = CreateLPACPermType();
        Contact newContact = CreateContact();
        List<Id> contactIds = new List<Id>();
        
        contactIds.Add(newContact.Id);
        CT_PE__Fund__c newProd = CreateProduct('3127943');
        LPAC_Membership__c newLPAC = CreateLPACMemb(newContact.Id,newProd.Id);    
        CT_PE__Finaccount__c newInv = CreateInv();
        LPAC_Investment__C newLPACInv = CreateLPACInv(newLPAC.Id, newInv.Id);
        
        Id fundId = newInv.CT_PE__Fund_Vehicle__c;
        Id investorId = newInv.CT_PE__Account_Vehicle__c;
        DELETE newLPACInv;
        
        List<CT_PE__Permission__c> deletedPerms = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE_Fund_Vehicle__c =: fundId
                                                     AND CT_PE__Account_Vehicle__c =: investorId
                                                     AND CT_PE__Permission_Type__r.Migration_Id__c = '20051'];
        
        system.assertEquals(deletedPerms.size(),0);
        
       
    }
    
    public static testMethod void test_LPAC_Delete(){      
        Test.startTest();
        LPAC_Automated_Perm_Handler handler = new LPAC_Automated_Perm_Handler();
        CT_PE__Permission_Type__c permType = CreateLPACPermType();
        Contact newContact = CreateContact();
        List<Id> contactIds = new List<Id>();
        
        contactIds.Add(newContact.Id);
        CT_PE__Fund__c newProd = CreateProduct('3127943');
        LPAC_Membership__c newLPAC = CreateLPACMemb(newContact.Id,newProd.Id);    
        CT_PE__Finaccount__c newInv = CreateInv();
        LPAC_Investment__C newLPACInv = CreateLPACInv(newLPAC.Id, newInv.Id);
        
        Id fundId = newInv.CT_PE__Fund_Vehicle__c;
        Id investorId = newInv.CT_PE__Account_Vehicle__c;
        system.Debug('Delete NEW LPAC');
        DELETE newLPAC;
        
        List<CT_PE__Permission__c> deletedPerms = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE_Fund_Vehicle__c =: fundId
                                             AND CT_PE__Account_Vehicle__c =: investorId
                                             AND CT_PE__Permission_Type__r.Migration_Id__c = '20051'];
        system.assertEquals(deletedPerms.size(),0);
        
       
    }
        
    /*public static testMethod void test_LPACInvUpdate(){      
        Test.startTest();
        LPAC_Automated_Perm_Handler handler = new LPAC_Automated_Perm_Handler();
        CT_PE__Permission_Type__c permType = CreateLPACPermType();
        Contact newContact = CreateContact();
        Contact newContact1 = CreateContact1();
        List<Id> contactIds = new List<Id>();
        
        contactIds.Add(newContact.Id);
        CT_PE__Fund__c newProd = CreateProduct('3127943');
        CT_PE__Fund__c newProd1 = CreateProduct('4325433');
        LPAC_Membership__c newLPAC = CreateLPACMemb(newContact.Id,newProd.Id);    
        LPAC_Membership__c newLPAC1 = CreateLPACMemb(newContact1.Id,newProd1.Id);    
        CT_PE__Finaccount__c newInv = CreateInv();
        LPAC_Investment__C newLPACInv = CreateLPACInv(newLPAC.Id, newInv.Id);
        
        newLPACInv.LPAC_Membership__c = newLPAC1.Id;
        UPDATE newLPACInv;
        
        Id fundId = newInv.CT_PE__Fund_Vehicle__c;
        Id investorId = newInv.CT_PE__Account_Vehicle__c;
        
        
        List<CT_PE__Permission__c> deletedPerms = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newContact.Id];
        system.assertEquals(deletedPerms.size(),0);
        
        CT_PE__Permission__c newPerms = [SELECT Id,
                                             CT_PE_Fund_Vehicle__c,
                                             CT_PE__Account_Vehicle__c,
                                             CT_PE__Contact__c,
                                             CT_PE__Permission_Type__c,
                                             CT_PE__Investment__c,
                                             CT_PE__Account__c,
                                             CT_PE__Status__c,
                                             CT_PE__Alert_Status__c
                                             FROM CT_PE__Permission__c WHERE CT_PE__Contact__c =: newContact1.Id];
        
        System.assertEquals(newPerms.CT_PE_Fund_Vehicle__c,fundId);
        System.assertEquals(newPerms.CT_PE__Account_Vehicle__c,investorId);
        System.assertEquals(newPerms.CT_PE__Permission_Type__c,permType.Id);
        System.assertEquals(newPerms.CT_PE__Contact__c,newContact1.Id);
       
    }*/
}