/**
 * @description       : 
 * @author            : william.hawkins@cloudtheoryinc.com
 * @group             : 
 * @last modified on  : 2020-11-25
 * @last modified by  : william.hawkins@cloudtheoryinc.com
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   2020-11-25   william.hawkins@cloudtheoryinc.com   Initial Version
**/
public class GICS_OptionController {

    private static XN_OptionsProvider getOptionsProvider() {
        XN_OptionsProvider optionsProvider = (XN_OptionsProvider) new DefaultXN_OptionsProvider();
        return optionsProvider;
    }
    @AuraEnabled
    public static String getGICSDisplayLabel(String GICSID){


        CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE ID =: GICSID LIMIT 1];


        return thisOption.CT_PE__Display_Label__c;
    }

    @AuraEnabled
    public static List<GICS_ViewModel.XN_OptionGroup> getSelectOptionsTrees() {
        XN_OptionsProvider optionsProvider = getOptionsProvider();
        return optionsProvider.getXN_OptionsTrees();
    }

    public interface XN_OptionsProvider {

        List<GICS_ViewModel.XN_Option> getXN_Options();

        List<GICS_ViewModel.XN_OptionGroup> getXN_OptionsTrees();

        List<GICS_ViewModel.XN_FilterOptionGroup> getXNFilters();
    }



    public class DefaultXN_OptionsProvider implements XN_OptionsProvider {

        public List<GICS_ViewModel.XN_Option> getXN_Options() {

            return getFilteredOptions();
        }

        public List<GICS_ViewModel.XN_OptionGroup> getXN_OptionsTrees() {

            List<GICS_ViewModel.XN_Option> options = getXN_Options();
            List<GICS_ViewModel.XN_OptionGroup> ret = buildGroupedTrees(options);

            return ret;
        }

        private List<GICS_ViewModel.XN_OptionGroup> buildGroupedTrees(List<GICS_ViewModel.XN_Option> options) {

            Map<String, List<GICS_ViewModel.XN_Option>> groupedOptions = new Map<String, List<GICS_ViewModel.XN_Option>>();
            for (GICS_ViewModel.XN_Option opt : options) {
                if (groupedOptions.containsKey(opt.GroupId)) {
                    List<GICS_ViewModel.XN_Option> val = groupedOptions.get(opt.GroupId);
                    val.add(opt);
                    groupedOptions.put(opt.GroupId, val);
                } else {
                    groupedOptions.put(opt.GroupId, new List<GICS_ViewModel.XN_Option> { opt });
                }
            }
            List<GICS_ViewModel.XN_OptionGroup> ret = new List<GICS_ViewModel.XN_OptionGroup>();

            List<String> groupIds = new List<String>(groupedOptions.keySet());
            groupIds.sort();

            for(String groupId : groupIds){
                //fixme Should Option Group name be populated here? Testing
                String optionIconClass = '';
                String optionFontColor = '';

                if(groupedOptions.get(groupId) != null && !groupedOptions.get(groupId).isEmpty()){
                    optionIconClass = groupedOptions.get(groupId)[0].optionGroup.IconClass;
                    optionFontColor = groupedOptions.get(groupId)[0].optionGroup.FontColor;
                }
                GICS_ViewModel.XN_OptionGroup groupInfo = new GICS_ViewModel.XN_OptionGroup(groupId, groupId, optionFontColor,optionIconClass);
                List<GICS_ViewModel.XN_Option> optionValues = groupedOptions.get(groupId);
                groupInfo.addOptions(optionValues);
                ret.add(groupInfo);
            }
            return ret;
        }
//        private List<CT_PE__XN_Option__c>  returnSortedList (List<CT_PE__XN_Option__c> thisOptionsList) {
//            List<CT_PE__XN_Option__c> sortOrderList = new List<CT_PE__XN_Option__c>();
//            List<CT_PE__XN_Option__c> sorted = new List<CT_PE__XN_Option__c>();
//            for (CT_PE__XN_Option__c thisOption : thisOptionsList) {
//                if (thisOption.Name.equalsIgnoreCase('Energy')) {
//                    sortOrderList.add(thisOption);
//                    Integer index =thisOptionsList.indexOf(thisOption);
//                    thisOptionsList.remove(index);
//                }
//            }
//            sorted.addall(sortOrderList);
//            for (CT_PE__XN_Option__c thisOption : thisOptionsList) {
//                if (!thisOption.Name.equalsIgnoreCase('Energy')) {
//                    sorted.add(thisOption);
//                }
//            }
//            return sorted;
//
//        }
        private List<GICS_ViewModel.XN_Option> getFilteredOptions() {

            List<GICS_ViewModel.XN_Option> ret = new List<GICS_ViewModel.XN_Option>();

            Map<String, GICS_ViewModel.XN_OptionGroup> groupsById = new Map<String, GICS_ViewModel.XN_OptionGroup>();

            CT_UI.Common_QueryBuilder builder = new CT_UI.Common_QueryBuilder('CT_PE__XN_Option__c');
            builder.addQueryFields(new List<String>{'Name', 'CT_PE__Display_Label__c', 'CT_PE__Hierarchy_Level__c', 'CT_PE__Type__c', 'CT_PE__Parent__c', 'CT_PE__Icon_Class__c', 'CT_PE__Font_Color__c'});
            builder.addOrderField('CT_PE__Hierarchy_Level__c');
            builder.addOrderField('CT_PE__Parent__c');
            builder.addOrderField('CT_PE__Display_Label__c');
            String queryString = builder.toString();
            System.debug(queryString);
            List<CT_PE__XN_Option__c> options = Database.query(builder.toString());
            // List<CT_PE__XN_Option__c> options = returnSortedList(optionsReturn);
            Map<String, GICS_ViewModel.XN_Option> hashToOption = new Map<String, GICS_ViewModel.XN_Option>();
            Map<Id, String> optionIdToHash = new Map<Id, String>();
            Map<Id,List<GICS_ViewModel.XN_Option>> parentIdToChildOptions = new Map<Id,List<GICS_ViewModel.XN_Option>>();

            for(CT_PE__XN_Option__c option : options){
                System.debug(option.Name);
                GICS_ViewModel.XN_Option newOption = new GICS_ViewModel.XN_Option(option.Id, option.Name, option.CT_PE__Type__c, option.CT_PE__Display_Label__c, option.Id, option.CT_PE__Parent__c,  option.CT_PE__Hierarchy_Level__c.intValue());
                GICS_ViewModel.XN_OptionGroup groupInfo = new GICS_ViewModel.XN_OptionGroup(option.CT_PE__Type__c, option.CT_PE__Type__c, option.CT_PE__Font_Color__c,option.CT_PE__Icon_Class__c);
                newOption.setOptionGroup(groupInfo);

                hashToOption.put(String.valueOf(System.hashCode(option)), newOption);
                optionIdToHash.put(option.Id, String.valueOf(System.hashCode(option)));
//If we have a parent, add the child to the list of children
                if(!String.isEmpty(option.CT_PE__Parent__c)){
                    List<GICS_ViewModel.XN_Option> childOptions = parentIdToChildOptions.get(option.CT_PE__Parent__c);
                    if(childOptions != null){
                        childOptions.add(newOption);
                    }else{
                        childOptions = new List<GICS_ViewModel.XN_Option>();
                        childOptions.add(newOption);
                        parentIdToChildOptions.put(option.CT_PE__Parent__c,childOptions);
                    }
                }

            }
            for(CT_PE__XN_Option__c option : options){
                if(String.isEmpty(option.CT_PE__Parent__c)){
                    continue;
                }
                GICS_ViewModel.XN_Option newOption = new GICS_ViewModel.XN_Option(option.Id, option.Name, option.CT_PE__Type__c, option.CT_PE__Display_Label__c, option.Id, option.CT_PE__Parent__c,  option.CT_PE__Hierarchy_Level__c.intValue());

                GICS_ViewModel.XN_OptionGroup groupInfo = new GICS_ViewModel.XN_OptionGroup(option.CT_PE__Type__c, option.CT_PE__Type__c, option.CT_PE__Font_Color__c, option.CT_PE__Icon_Class__c);
                newOption.setOptionGroup(groupInfo);

                GICS_ViewModel.XN_Option newOptionParent = hashToOption.get(optionIdToHash.get(option.CT_PE__Parent__c));
                newOptionParent.HasChildren = true;
                newOptionParent.Children = parentIdtoChildOptions.get(option.CT_PE__Parent__c);
            }
            ret.addAll(hashToOption.values());

            return ret;
        }

        public List<GICS_ViewModel.XN_FilterOptionGroup> getXNFilters() {

            List<GICS_ViewModel.XN_FilterOption> filterOptions = new List<GICS_ViewModel.XN_FilterOption>();

            List<CT_PE__XN_Result_Filter__mdt> filters = [
                    SELECT Id, CT_PE__Display_Name__c, CT_PE__Matching_SObject__c
                    FROM CT_PE__XN_Result_Filter__mdt
                    order by CT_PE__Display_Name__c];

            for (CT_PE__XN_Result_Filter__mdt filter : filters) {
                GICS_ViewModel.XN_FilterOption filterOption = new GICS_ViewModel.XN_FilterOption(filter.Id, filter.CT_PE__Display_Name__c, filter.CT_PE__Matching_SObject__c.toUpperCase());
                filterOptions.add(filterOption);
            }

            return groupFilterOptions(filterOptions);
        }

        private List<GICS_ViewModel.XN_FilterOptionGroup> groupFilterOptions(List<GICS_ViewModel.XN_FilterOption> filterOptions) {

            List<GICS_ViewModel.XN_FilterOptionGroup> ret = new List<GICS_ViewModel.XN_FilterOptionGroup>();

            List<CT_PE__XN_Result_Type__mdt> resultTypes = [
                    SELECT Id, CT_PE__Name__c, CT_PE__SObject_Type__c, CT_PE__Filters_Group_Label__c
                    FROM CT_PE__XN_Result_Type__mdt];
            Map<String, List<GICS_ViewModel.XN_FilterOption>> groupedFilters = new Map<String, List<GICS_ViewModel.XN_FilterOption>>();

            for (GICS_ViewModel.XN_FilterOption filter : filterOptions) {
                if (groupedFilters.containsKey(filter.SObjectType)) {
                    List<GICS_ViewModel.XN_FilterOption> filters = groupedFilters.get(filter.SObjectType);
                    filters.add(filter);
                    groupedFilters.put(filter.SObjectType, filters);
                } else {
                    groupedFilters.put(filter.SObjectType, new List<GICS_ViewModel.XN_FilterOption> { filter });
                }
            }

            for (CT_PE__XN_Result_Type__mdt resultType : resultTypes) {
                if (groupedFilters.containsKey(resultType.CT_PE__SObject_Type__c.toUpperCase())) {
                    GICS_ViewModel.XN_FilterOptionGroup fg = new GICS_ViewModel.XN_FilterOptionGroup(resultType.CT_PE__Filters_Group_Label__c, resultType.CT_PE__SObject_Type__c);
                    fg.addFilters(groupedFilters.get(resultType.CT_PE__SObject_Type__c.toUpperCase()));
                    ret.add(fg);
                }
            }

            return ret;
        }
    }


 

}