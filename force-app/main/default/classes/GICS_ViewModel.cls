public class GICS_ViewModel {
    public class XN_Settings {

        @AuraEnabled
        public Integer PaginationLimit { get; set; }

        @AuraEnabled
        public Boolean DisplayDebugInfo { get; set; }

        @AuraEnabled
        public Boolean DisplayScore { get; set; }


        public XN_Settings(Integer paginationLimit, Boolean displayDebugInfo, Boolean displayScore) {
            this.PaginationLimit = paginationLimit;
            this.DisplayDebugInfo = displayDebugInfo;
            this.DisplayScore = displayScore;
        }
    }

    public class XN_OptionGroup {

        @AuraEnabled
        public String Id { get; set; }

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public String FontColor { get; set; }

        @AuraEnabled
        public String IconClass { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_Option> Options { get; set; }


        public XN_OptionGroup(String id, String name, String fontColor, String iconClass) {
            this.Id = id;
            this.Name = name;
            this.FontColor = fontColor;
            this.IconClass = iconClass;

            this.Options = new List<GICS_ViewModel.XN_Option>();
        }

        public void addOptions(List<GICS_ViewModel.XN_Option> options) {
            this.Options.addAll(options);
        }
    }

    public class XN_Option{

        @AuraEnabled
        public String Id { get; set; }

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public String GroupId { get; set; }

        @AuraEnabled
        public XN_OptionGroup OptionGroup { get; set; }

        @AuraEnabled
        public String Label { get; set; }

        @AuraEnabled
        public String Code { get; set; }

        @AuraEnabled
        public String ParentCode { get; set; }

        @AuraEnabled
        public Integer Level { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_Option> Children { get; set; }

        @AuraEnabled
        public Boolean HasChildren { get; set; }


        public XN_Option(String id, String name, String groupId, String label, String code, String parentCode, Integer level) {
            this.Id = id;
            this.Name = name;
            this.GroupId = groupId;
            this.Label = label;
            this.Code = code;
            this.ParentCode = parentCode;
            this.Level = level;
            this.Children = new List<GICS_ViewModel.XN_Option>();
            this.HasChildren = false;
        }

        public void setOptionGroup(GICS_ViewModel.XN_OptionGroup optionGroup) {
            this.OptionGroup = optionGroup;
        }

        public void addChildren(List<GICS_ViewModel.XN_Option> children) {
            if (!children.isEmpty()) {
                this.Children.addAll(children);
                this.HasChildren = true;
            }
        }
    }

    public class XN_FilterOptionGroup {

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public String SObjectType { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_FilterOption> FilterOptions { get; set; }


        public XN_FilterOptionGroup(String name, String sObjectType) {
            this.Name = name;
            this.SObjectType = sObjectType;
            this.FilterOptions = new List<GICS_ViewModel.XN_FilterOption>();
        }

        public void addFilters(List<GICS_ViewModel.XN_FilterOption> filterOptions) {
            this.FilterOptions.addAll(filterOptions);
        }
    }

    public class XN_FilterOption {

        @AuraEnabled
        public String Id { get; set; }

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public String SObjectType { get; set; }


        public XN_FilterOption(String id, String name, String sObjectType) {
            this.Id = id;
            this.Name = name;
            this.SObjectType = sObjectType;
        }
    }

    public class XN_QuickLinks {

        @AuraEnabled
        public List<GICS_ViewModel.XN_QuickLink> InternalLinks { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_QuickLink> ExternalLinks { get; set; }


        public XN_QuickLinks() {
            this.InternalLinks = new List<GICS_ViewModel.XN_QuickLink>();
            this.ExternalLinks = new List<GICS_ViewModel.XN_QuickLink>();
        }

        public void addLink(GICS_ViewModel.XN_QuickLink quickLink, Boolean isInternal) {
            if (isInternal) {
                this.InternalLinks.add(quickLink);
            } else {
                this.ExternalLinks.add(quickLink);
            }
        }
    }

    public class XN_QuickLink {

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public String DisplayName { get; set; }

        @AuraEnabled
        public String URL { get; set; }

//        fixme
//        @AuraEnabled
//        public String IconClass { get; set; }


        public XN_QuickLink(String name, String displayName, String url) {
            this.Name = name;
            this.DisplayName = displayName;
            this.URL = url;
//            fixme
//            this.IconClass = iconClass;
        }
    }

    public class XN_Request {

        @AuraEnabled
        public List<String> selectedOptions { get; set; }

        @AuraEnabled
        public Boolean exactMatches { get; set; }

        @AuraEnabled
        public List<String> selectedFilters { get; set; }

        @AuraEnabled
        public Integer resultsLimit { get; set; }

        @AuraEnabled
        public Integer resultsOffset { get; set; }
    }

    public class XN_Results {

        @AuraEnabled
        public List<GICS_ViewModel.XN_ResultTab> ResultTabs { get; set; }

        @AuraEnabled
        public Double TotalTimeInSeconds { get; set; }

        @AuraEnabled
        public Double SearchTimeInSeconds { get; set; }

        @AuraEnabled
        public Double AccessCheckTimeInSeconds { get; set; }

        @AuraEnabled
        public Double ViewModelsBuildTimeInSeconds { get; set; }
    }

    public class XN_ResultTab {

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public String SObjectType { get; set; }

        @AuraEnabled
        public String TabIcon { get; set; }

        @AuraEnabled
        public String CardIcon { get; set; }

        @AuraEnabled
        public Integer TotalResults { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_Result> Results { get; set; }
    }

    public class XN_Result {

        @AuraEnabled
        public String ResultId { get; set; }

        @AuraEnabled
        public Boolean UserCanViewRecord { get; set; }

        @AuraEnabled
        public Double Score { get; set; }

        @AuraEnabled
        public Double CoreRecordScore { get; set; }

        @AuraEnabled
        public Double ChildRecordsScore { get; set; }

        @AuraEnabled
        public GICS_ViewModel.XN_Detail Title { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_Detail> Headers { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_ResultDetail> Details { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_RelevantDetail> RelevantDetails { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_RelevantSObjects> RelevantSObjects { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_Badge> Badges { get; set; }
    }

    public class XN_RelevantDetail {

        @AuraEnabled
        public String DetailName { get; set; }

        @AuraEnabled
        public List<String> Details { get; set; }
    }

    public class XN_RelevantSObjects {

        @AuraEnabled
        public String DisplayName { get; set; }

        @AuraEnabled
        public String SObjectType { get; set; }

        @AuraEnabled
        public List<GICS_ViewModel.XN_RelevantSObject> SObjects { get; set; }
    }

    public class XN_RelevantSObject {

        @AuraEnabled
        public String Id { get; set; }

        @AuraEnabled
        public String Name { get; set; }

        @AuraEnabled
        public Boolean UserCanAccessSObject { get; set; }
    }

    public class XN_Badge {

        @AuraEnabled
        public String DisplayName { get; set; }

        @AuraEnabled
        public String BadgeColor { get; set; }

        @AuraEnabled
        public String TextColor { get; set; }
    }

    public class XN_ResultDetail {

        @AuraEnabled
        public String DisplayName { get; set; }

        @AuraEnabled
        public Boolean AlwaysDisplay { get; set; }

        @AuraEnabled
        public List<XN_Detail> Values { get; set; }
    }

    public class XN_Detail {

        @AuraEnabled
        public String Id { get; set; }

        @AuraEnabled
        public String Value { get; set; }
    }
}