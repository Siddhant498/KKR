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
private class TEST_GICS_ViewModel {
    @IsTest
    static void testBehavior() {
        GICS_ViewModel.XN_Settings newGICS_ViewModel = new GICS_ViewModel.XN_Settings(1,false,false);
        GICS_ViewModel.XN_FilterOptionGroup newXN_FilterOptionGroup = new GICS_ViewModel.XN_FilterOptionGroup('TEST', 'Account');
        GICS_ViewModel.XN_OptionGroup newXN_OptionGroup = new GICS_ViewModel.XN_OptionGroup('TEST', 'TEST', 'TEST', 'TEST');
        GICS_ViewModel.XN_Option newXN_Option = new GICS_ViewModel.XN_Option('TEST', 'TEST', 'TEST', 'TEST','TEST', 'TEST', 1);
        GICS_ViewModel.XN_FilterOption newXN_FilterOption = new GICS_ViewModel.XN_FilterOption('TEST', 'TEST', 'TEST');
        GICS_ViewModel.XN_QuickLinks newXN_QuickLinks = new GICS_ViewModel.XN_QuickLinks();
        GICS_ViewModel.XN_QuickLink newXN_QuickLink = new GICS_ViewModel.XN_QuickLink('TEST','TEST','TEST');
        GICS_ViewModel.XN_Request theRequest = new GICS_ViewModel.XN_Request();
        theRequest.selectedOptions = new List<String>();
        theRequest.exactMatches = false;
        theRequest.selectedFilters = new List<String>();
        theRequest.resultsLimit = 1;
        theRequest.resultsOffset = 1;
        GICS_ViewModel.XN_Results theResult = new GICS_ViewModel.XN_Results();
        theResult.ResultTabs = new List<GICS_ViewModel.XN_ResultTab>();
        theResult.TotalTimeInSeconds = 1.0;
        theResult.SearchTimeInSeconds = 1.0;
        theResult.AccessCheckTimeInSeconds = 1.0;
        theResult.ViewModelsBuildTimeInSeconds = 1.0;

        GICS_ViewModel.XN_ResultTab theResultTab = new GICS_ViewModel.XN_ResultTab();
        theResultTab.Name = 'TEST';
        theResultTab.SObjectType = 'TEST';
        theResultTab.TabIcon = 'TEST';
        theResultTab.CardIcon = 'TEST';
        theResultTab.TotalResults = 11;
        theResultTab.Results = new List<GICS_ViewModel.XN_Result>();

        GICS_ViewModel.XN_Detail theDetail = new GICS_ViewModel.XN_Detail();
        theDetail.Id = 'TEST';
        theDetail.Value = 'TEST';

        GICS_ViewModel.XN_Result xnResult = new GICS_ViewModel.XN_Result();
        xnResult.ResultId = 'TEST';
        xnResult.UserCanViewRecord = false;
        xnResult.Score = 1.0;
        xnResult.CoreRecordScore = 1.0;
        xnResult.ChildRecordsScore = 1.0;
        xnResult.Title = new GICS_ViewModel.XN_Detail();
        xnResult.Headers = new List<GICS_ViewModel.XN_Detail>();
        xnResult.Details = new List<GICS_ViewModel.XN_ResultDetail>();
        xnResult.RelevantDetails = new List<GICS_ViewModel.XN_RelevantDetail>();
        xnResult.RelevantSObjects = new List<GICS_ViewModel.XN_RelevantSObjects>();
        xnResult.Badges = new List<GICS_ViewModel.XN_Badge>();

        GICS_ViewModel.XN_RelevantDetail relResult = new GICS_ViewModel.XN_RelevantDetail();
        relResult.DetailName = 'TEST';
        relResult.Details = new List<String>();

        GICS_ViewModel.XN_RelevantSObjects relObjects = new GICS_ViewModel.XN_RelevantSObjects();
        relObjects.DisplayName = 'TEST';
        relObjects.SObjectType = 'TEST';
        relObjects.SObjects = new List<GICS_ViewModel.XN_RelevantSObject>();

        GICS_ViewModel.XN_Badge theBadge = new GICS_ViewModel.XN_Badge();
        theBadge.DisplayName = 'TEST';
        theBadge.BadgeColor = 'TEST';
        theBadge.TextColor = 'TEST';





//        public XN_QuickLink(String name, String displayName, String url) {
//        public XN_FilterOption(String id, String name, String sObjectType) {
        //public XN_Option(String id, String name, String groupId, String label, String code, String parentCode, Integer level) {

        GICS_OptionController.DefaultXN_OptionsProvider newClass = new GICS_OptionController.DefaultXN_OptionsProvider();
        List<GICS_ViewModel.XN_FilterOptionGroup> thisReturnValuye = newClass.getXNFilters();
    }
}