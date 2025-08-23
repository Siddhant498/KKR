/**
 * @description       : 
 * @author            : william.hawkins@cloudtheoryinc.com
 * @group             : 
 * @last modified on  : 1/11/21
 * @last modified by  : william.hawkins@cloudtheoryinc.com
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   1/11/21   william.hawkins@cloudtheoryinc.com    Initial Version
**/
@IsTest
private class TEST_GICS_ModalController {
    @IsTest
    static void testBehavior() {
        CT_PE__XN_Option__c theOption = new CT_PE__XN_Option__c(
                Name = 'Advertising',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '50201010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '50201010',
                CT_PE__Type__c = 'Industry');
        insert theOption;
        CT_PE__Project__c theProject = new CT_PE__Project__c(
                Name = '100 York',
                CT_PE__Status__c = 'Eliminated',
                Re__c = 'United States',
                BU__c = 'Real Estate Credit',
                Portfolio_Add_On__c = false,
                Industry_Team__c = 'Real Estate',
                Deal_Id__c = '22016',
                Description_Short__c = 'Opportunity to refinance a newly renovated 588-unit MF rental property located 20 minutes from downtown Philadelphia. The scope of the renovation included a complete renovation of 534 units and the conversion of former retail space into an additional 54 multifamily units for a total cost of $40 million.',
                Project_Name__c = 'Project 100 York',
                Regenerate_Entitlements__c = false,
                Deal_Team_Short__c = 'Joel Traut',
                Is_Public__c = 'No',
                HQ_Country__c = 'United States',
                ESG_Angle__c = false);
        insert theProject;
        GICS_ModalController.GICSSave(theOption.ID, theProject.ID);
        GICS_ModalController.initializeGICS(theProject.ID);
        Account theAccount = new Account(
                Name = 'RamiTest',
                CurrencyIsoCode = 'EUR',
                CT_PE__Data_Governance_Status__c = 'New',
                Industry_Team__c = 'Consumer',
                HQ_Country__c = 'Afghanistan');
        insert theAccount;
        GICS_ModalController.GICSSave(theOption.ID, theAccount.ID);
        GICS_ModalController.initializeGICS(theAccount.ID);

    }
    @IsTest
    static void testBehavior2() {
        CT_PE__XN_Option__c theOption = new CT_PE__XN_Option__c(
                Name = 'Advertising',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '50201010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '50201010',
                CT_PE__Type__c = 'Industry');
        insert theOption;
        Account theAccount = new Account(
                Name = 'RamiTest',
                CurrencyIsoCode = 'EUR',
                CT_PE__Data_Governance_Status__c = 'New',
                Industry_Team__c = 'Consumer',
                HQ_Country__c = 'Afghanistan');
        insert theAccount;
        CT_PE__Project__c theProject = new CT_PE__Project__c(
                Name = '100 York',
                CurrencyIsoCode = 'USD',
                CT_PE__Status__c = 'Eliminated',
                Re__c = 'United States',
                BU__c = 'Real Estate Credit',
                ESG_Angle__c = false);
        insert theProject;
        GICS_ModalController.GICSSave(theOption.ID, theProject.ID);
        GICS_ModalController.initializeGICS(theProject.ID);

    }
    @IsTest
    static void testBehavior3() {
        CT_PE__XN_Option__c theOption = new CT_PE__XN_Option__c(
                Name = 'Advertising',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '50201010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '50201010',
                CT_PE__Type__c = 'Industry');
        insert theOption;
        CT_PE__Project__c theProject = new CT_PE__Project__c(
                Name = '100 York',
                CurrencyIsoCode = 'USD',
                CT_PE__Status__c = 'Eliminated',
                Re__c = 'United States',
                BU__c = 'Real Estate Credit',
                Portfolio_Add_On__c = false,
                Industry_Team__c = 'Real Estate',
                Deal_Id__c = '22016',
                Description_Short__c = 'Opportunity to refinance a newly renovated 588-unit MF rental property located 20 minutes from downtown Philadelphia. The scope of the renovation included a complete renovation of 534 units and the conversion of former retail space into an additional 54 multifamily units for a total cost of $40 million.',
                Project_Name__c = 'Project 100 York',
                ESG_Angle__c = false);
        insert theProject;
        GICS_ModalController.GICSSave(theOption.ID, theProject.ID);
        GICS_ModalController.initializeGICS(theProject.ID);
        Account theAccount = new Account(
                Name = 'RamiTest',
                CurrencyIsoCode = 'EUR',
                CT_PE__Data_Governance_Status__c = 'New',
                Industry_Team__c = 'Consumer',
                HQ_Country__c = 'Afghanistan',
                Company_StatusEU__c = 'Tracked',
                Deal_Count__c = 13.0,
                EBITDA_Size__c = '50-100',
                Most_Recent_Deal_Update_Date_Europe__c = Date.newInstance(2021,01,11),
                GICS_Name__c = 'Utilities > Utilities > Multi-Utilities > Multi-Utilities');
        insert theAccount;
        GICS_ModalController.GICSSave(theOption.ID, theAccount.ID);
        GICS_ModalController.initializeGICS(theAccount.ID);

    }
    @IsTest
    static void testBehavior4() {
        //
        CT_PE__XN_Option__c theOption = new CT_PE__XN_Option__c(
                Name = 'Advertising',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '50201010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '50201010',
                CT_PE__Type__c = 'Industry');
        insert theOption;
        Account theAccount = new Account(
                Name = 'RamiTest',
                CurrencyIsoCode = 'EUR',
                CT_PE__Data_Governance_Status__c = 'New',
                Industry_Team__c = 'Consumer',
                HQ_Country__c = 'Afghanistan',
                Company_StatusEU__c = 'Tracked');
        insert theAccount;
        CT_PE__Project__c theProject = new CT_PE__Project__c(
                Name = '100 York',
                CurrencyIsoCode = 'USD',
                CT_PE__Status__c = 'Eliminated',
                Re__c = 'United States',
                BU__c = 'Real Estate Credit',
                Portfolio_Add_On__c = false,
                Industry_Team__c = 'Real Estate',
                Deal_Id__c = '22016',
                Description_Short__c = 'Opportunity to refinance a newly renovated 588-unit MF rental property located 20 minutes from downtown Philadelphia. The scope of the renovation included a complete renovation of 534 units and the conversion of former retail space into an additional 54 multifamily units for a total cost of $40 million.',
                Project_Name__c = 'Project 100 York',
                ESG_Angle__c = false);
        insert theProject;
        System.debug([SELECT ID, GICS_Id__c, GICS_Name__c, CT_PE__Account__r.GICS_Id__c, CT_PE__Account__r.GICS_Name__c, Industry_Team__c FROM CT_PE__Project__c]);
        //GICS_ModalController.GICSSave(theOption.ID, theProject.ID);
        GICS_ModalController.initializeGICS(theProject.ID);

    }
}