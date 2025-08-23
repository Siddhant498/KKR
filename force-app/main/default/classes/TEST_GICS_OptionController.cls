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
private class TEST_GICS_OptionController {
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
        GICS_OptionController.getGICSDisplayLabel(theOption.ID);
    }
    @istest
    public Static void TEST_GICSMethods() {
        CT_PE__XN_Option__c theOption = new CT_PE__XN_Option__c(
                Name = 'Advertising',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '50201010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '50201010',
                CT_PE__Type__c = 'Industry');
        insert theOption;
        List<GICS_ViewModel.XN_OptionGroup> thisOptionsGroupList = GICS_OptionController.getSelectOptionsTrees();
        GICS_OptionController.DefaultXN_OptionsProvider newClass = new GICS_OptionController.DefaultXN_OptionsProvider();
        List<GICS_ViewModel.XN_FilterOptionGroup> thisReturnValuye = newClass.getXNFilters();
    }
    @istest
    public Static void TEST_GICSMethodsParent() {
        CT_PE__XN_Option__c theOption = new CT_PE__XN_Option__c(
                Name = 'AdvertisingP',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '502010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '501010',
                CT_PE__Type__c = 'Industry');
        insert theOption;
        CT_PE__XN_Option__c theOption2 = new CT_PE__XN_Option__c(
                CT_PE__Parent__c = theOption.ID,
                Name = 'Advertising',
                CurrencyIsoCode = 'USD',
                CT_PE__Display_Label__c = 'Communication Services > Media & Entertainment > Media > Advertising',
                CT_PE__External_Id__c = '50201010',
                CT_PE__Hierarchy_Level__c = 4.0,
                CT_PE__Loading_Id__c = '50201010',
                CT_PE__Type__c = 'Industry');
        insert theOption2;
        List<GICS_ViewModel.XN_OptionGroup> thisOptionsGroupList = GICS_OptionController.getSelectOptionsTrees();
        GICS_OptionController.DefaultXN_OptionsProvider newClass = new GICS_OptionController.DefaultXN_OptionsProvider();
        List<GICS_ViewModel.XN_FilterOptionGroup> thisReturnValuye = newClass.getXNFilters();
    }
}