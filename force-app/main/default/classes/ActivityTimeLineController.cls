public with sharing class ActivityTimeLineController {

    public static String returnSObjectType(Id recId) {
        return ((ID)recId).getSObjectType().getDescribe().getName();
    }

    @AuraEnabled
    public static ActivityWrapper getActivities(String recordId, Integer upcomingLimit, String fieldSet, String order, Boolean isUpcoming, Integer offsetVal, Boolean isMobile, Boolean calledFromViewAll, Boolean filterVal, String filterString) {
        ActivityWrapper rec ;
        FilterJson filterJsonRec  = new FilterJson();
        if(String.isNotBlank(filterString)) {
            filterJsonRec = (FilterJson)System.JSON.deserialize(filterString,FilterJson.class);
        }
        system.debug('$$$ '+filterJsonRec);
        rec = getAllActivities(recordId, upcomingLimit, fieldSet, order, isUpcoming, offsetVal, isMobile, calledFromViewAll, filterVal, filterJsonRec);
        return rec;
    }


    @AuraEnabled
    public static ActivityWrapper getAllActivities(String recordId, Integer recLimit, String configRecordPageName, String order, Boolean isUpcoming, Integer offsetVal, Boolean isMobile, Boolean calledFromViewAll, Boolean filterVal, FilterJson filterJsonRec) {
        system.debug('recordId: ' + recordId);
        List<CT_PE__Activity__c> lstOfUpcomingOrPastActivitiesToBeReturned = new List<CT_PE__Activity__c>();
        List<CT_PE__Activity_Link__c> lstOfActivityLink = new List<CT_PE__Activity_Link__c>();
        List<Id> lstOfActIds = new List<Id>();
        String query='';
        String queryUpcomingOrPast='';
        String objectName = returnSObjectType(recordId);
        system.debug('objectName: ' + objectName);
        String urlVeiwAll;
        String activityLinkQuery;
        String individualEmailResultsQuery;
        String recordQuery = 'SELECT Id, Name FROM '+objectName+' WHERE Id=:recordId';
        if(objectName!=NULL) {
            urlVeiwAll = ActivityEntityLinksEditor.getViewAllUrlLink(objectName, recordId);
            objectName = ActivityEntityLinksEditor.getLookUpFieldAPIName(objectName, recordId);
        }
        Date currentTime = System.today();
        Date startDateActivity;
        Date endDateActivity;
        boolean queryFormed = false;
        String fieldToBeChecked = System.Label.ATLsearchFieldLbl;
        boolean donotQueryActLink = false;

        if( filterVal && filterJsonRec.startDate != null && filterJsonRec.startDate != 'All Time' && filterJsonRec.startDate !='') {
            startDateActivity = Date.valueOf(filterJsonRec.startDate);
        }

        if( filterVal && filterJsonRec.endDate != null && filterJsonRec.endDate != 'All Time' && filterJsonRec.endDate !='' ) {
            endDateActivity = Date.valueOf(filterJsonRec.endDate);
        }

        system.debug('### startDateActivity '+startDateActivity);
        system.debug('### endDateActivity '+endDateActivity);

        activityLinkQuery = 'SELECT Id, CT_PE__Activity__c FROM CT_PE__Activity_Link__c where '+objectName+'=:recordId and '+fieldToBeChecked;
        individualEmailResultsQuery = 'SELECT Id, Name, et4ae5__DateSent__c, et4ae5__DateOpened__c, Last_Clicked__c FROM et4ae5__IndividualEmailResult__c WHERE et4ae5__Contact__c=:recordId AND ';
        String firstLoadRecordCountValue = System.Label.FirstLoadRecordCount;
        if(!String.isBlank(firstLoadRecordCountValue)) {
            if(calledFromViewAll) {
                recLimit += 50;
            } else {
                recLimit += Integer.valueOf(firstLoadRecordCountValue);
            }

        }

        if(isUpcoming && startDateActivity!= null && endDateActivity != null &&  startDateActivity >=currentTime && endDateActivity >= currentTime) {
            activityLinkQuery += ' >= :startDateActivity and '+fieldToBeChecked+' <= :endDateActivity ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c >= :startDateActivity and et4ae5__DateSent__c <= :endDateActivity ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';
            queryFormed = true;
        } else if (isUpcoming && startDateActivity!= null && startDateActivity >= currentTime) {
            activityLinkQuery += ' >= :startDateActivity ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c >= :startDateActivity ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';
            queryFormed = true;
        } else if (isUpcoming && startDateActivity!= null && endDateActivity != null &&  startDateActivity <=currentTime && endDateActivity <= currentTime) {
            donotQueryActLink = true;
        } else if (isUpcoming && endDateActivity!= null && endDateActivity >= currentTime) {
            activityLinkQuery += ' >= :currentTime and '+fieldToBeChecked+' <= :endDateActivity ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c >= :currentTime and et4ae5__DateSent__c <= :endDateActivity ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';
            queryFormed = true;
        }

        if(!isUpcoming && startDateActivity!= null && endDateActivity != null &&  startDateActivity <=currentTime && endDateActivity <= currentTime) {
            activityLinkQuery += ' >= :startDateActivity and '+fieldToBeChecked+' <= :endDateActivity ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c >= :startDateActivity and et4ae5__DateSent__c <= :endDateActivity ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';
            queryFormed = true;
        } else if (!isUpcoming && startDateActivity!= null && startDateActivity <= currentTime) {
            activityLinkQuery += ' <= :currentTime and '+fieldToBeChecked+' >= :startDateActivity ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c <= :currentTime and et4ae5__DateSent__c >= :startDateActivity ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';// LIMIT '+recLimit;
            queryFormed = true;
            System.debug('Here 6');
        }  else if(!isUpcoming && startDateActivity!= null && endDateActivity != null &&  startDateActivity >=currentTime && endDateActivity >= currentTime) {
            donotQueryActLink = true;
            System.debug('Here 8');
        } else if (!isUpcoming && endDateActivity!= null && endDateActivity >= currentTime) {
            activityLinkQuery += ' <= :endDateActivity ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c <= :endDateActivity ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';// LIMIT '+recLimit;
            queryFormed = true;
        }

        if(isUpcoming && !queryFormed) {
            activityLinkQuery += ' >= :currentTime ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery += ' et4ae5__DateSent__c >= :currentTime ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';// LIMIT '+recLimit;

        } else if(!isUpcoming && !queryFormed) {
            activityLinkQuery = 'SELECT Id, CT_PE__Activity__c FROM CT_PE__Activity_Link__c where '+objectName+'=:recordId and ('+fieldToBeChecked+' < :currentTime) ORDER BY '+fieldToBeChecked+' '+order+' NULLS LAST';// LIMIT '+recLimit;
            individualEmailResultsQuery = 'SELECT Id, Name, et4ae5__DateSent__c, et4ae5__DateOpened__c, Last_Clicked__c FROM et4ae5__IndividualEmailResult__c WHERE et4ae5__Contact__c=:recordId and et4ae5__DateSent__c < :currentTime ORDER BY et4ae5__DateSent__c '+order+' NULLS LAST';

        }

        if(offsetVal>=0) {
            if(!filterVal) {
                activityLinkQuery += ' LIMIT '+recLimit+' offset '+offsetVal ;
            } else {
                activityLinkQuery += ' LIMIT 20000';
            }
        }

        system.debug('activityLinkQuery: ' + activityLinkQuery);
        lstOfActivityLink = Database.query(activityLinkQuery);

        for(CT_PE__Activity_Link__c rec : lstOfActivityLink) {
            lstOfActIds.add(rec.CT_PE__Activity__c);
        }

        if(donotQueryActLink) {
            lstOfActIds = new List<Id>();
        }

        Set<String> setOfFieldsToBeQueried = new Set<String>{'Id','name','Interaction_Type_CPG__c','CT_PE__Date__c', 'CT_PE__Related_Employee_List__c', 'CT_PE__Description__c', 'CT_PE__Email_Body__c', 'Interaction_Sub_Type__c'};
        List<String> lstOfFieldsToBeQueried = new List<String>(setOfFieldsToBeQueried);

        query='SELECT '+String.join(lstOfFieldsToBeQueried, ',');
        query = query.removeEnd(',');
        queryUpcomingOrPast = query + ' FROM CT_PE__Activity__c where ID IN :lstOfActIds and CT_PE__Date__c';
        if(isUpcoming) {
            queryUpcomingOrPast = query + ' FROM CT_PE__Activity__c where ID IN :lstOfActIds and CT_PE__Date__c';
            queryUpcomingOrPast += ' >= :currentTime ';//order by Activity_Start_Date_Time__c '+order+' LIMIT '+recLimit;
        } else {
            queryUpcomingOrPast = query + ' FROM CT_PE__Activity__c where ID IN :lstOfActIds and (CT_PE__Date__c';
            queryUpcomingOrPast += ' < :currentTime) ';//order by Activity_Start_Date_Time__c '+order+' NULLS LAST LIMIT '+recLimit;
        }

        if(filterVal && filterJsonRec!= NULL) {
            if(filterJsonRec.activityType!='') {
                List<String> lstOfActivityTypes = (filterJsonRec.activityType).split(',');
                queryUpcomingOrPast += ' and Interaction_Type_CPG__c IN: lstOfActivityTypes';
            }

        }

        queryUpcomingOrPast += ' order by CT_PE__Date__c '+order+' NULLS LAST LIMIT '+recLimit;
        System.debug('%%% queryUpcomingOrPast '+queryUpcomingOrPast);
        if(offsetVal > 0) {
            if(filterVal && filterJsonRec!= NULL) {
                queryUpcomingOrPast += ' offset '+offsetVal ;
            }
        }


        System.debug('### queryUpcomingOrPast '+queryUpcomingOrPast);
        system.debug('individualEmailResultsQuery: ' + individualEmailResultsQuery);
        lstOfUpcomingOrPastActivitiesToBeReturned = Database.query(queryUpcomingOrPast);
        List<et4ae5__IndividualEmailResult__c> lstOfUpcomingOrPastIndividualEmailResultsToBeReturned = Database.query(individualEmailResultsQuery);

        ActivityWrapper act = new ActivityWrapper();
        act.activitiesNumber = lstOfUpcomingOrPastActivitiesToBeReturned.size() + lstOfUpcomingOrPastIndividualEmailResultsToBeReturned.size();
        act.viewAllUrl = urlVeiwAll;
        List<sObject> lstOfRec = Database.query(recordQuery);
        act.recordName = (lstOfRec.isEmpty()?'':String.valueOf(lstOfRec[0].get('name')));

        for(CT_PE__Activity__c rec : lstOfUpcomingOrPastActivitiesToBeReturned) {
            ActivitiesWrapper actWrapper = new ActivitiesWrapper();
            actWrapper.redirectId = rec.id;
            actWrapper.notes = rec.CT_PE__Email_Body__c;
            actWrapper.hideEdit = isMobile;
            actWrapper.name = rec.name;
            actWrapper.type = rec.Interaction_Type_CPG__c;
            actWrapper.kkrAttendees = rec.CT_PE__Related_Employee_List__c;
            if (String.isNotBlank(rec.CT_PE__Description__c) && rec.CT_PE__Description__c.length() > 50) {
                actWrapper.description = rec.CT_PE__Description__c.substring(0, 50) + '...';
            } else {
                actWrapper.description = rec.CT_PE__Description__c;
            }
            actWrapper.actId = rec.id;

            actWrapper.subtype = rec.Interaction_Sub_Type__c;

            actWrapper.isIER = false;
            String baseClass = 'slds-timeline__item_expandable slds-media ';
            if(rec.Interaction_Type_CPG__c == 'Email' || rec.Interaction_Type_CPG__c == 'Client Email') {
                actWrapper.iconType = 'standard:email' ;
                actWrapper.className = baseClass + 'slds-timeline__item_email';
            } else if(rec.Interaction_Type_CPG__c == 'Conference Call' || rec.Interaction_Type_CPG__c == 'Client Call') {
                actWrapper.iconType = 'standard:voice_call';
                actWrapper.className = baseClass + 'slds-timeline__item_task';
            } else if(rec.Interaction_Type_CPG__c == 'Task') {
                actWrapper.iconType = 'standard:task' ;
                actWrapper.className = baseClass + 'slds-timeline__item_task';
            } else {
                actWrapper.iconType = 'standard:event';
                actWrapper.className = baseClass + 'slds-timeline__item_event';
            }
            actWrapper.dateValue = String.valueOf(Date.valueOf( rec.CT_PE__Date__c));
            actWrapper.showInformation = false;
            Map<Integer, FieldValuesWrapper> mapOfSortOrderAndFieldWrap = new Map<Integer, FieldValuesWrapper>();
            Integer fieldCount=0;
            for(Integer i=1; i<=fieldCount;i++) {
                actWrapper.lstOfFieldValues.add(mapOfSortOrderAndFieldWrap.get(i));
            }
            act.lstOfActivitiesWrapper.add(actWrapper);
        }

        for(et4ae5__IndividualEmailResult__c rec : lstOfUpcomingOrPastIndividualEmailResultsToBeReturned) {
            ActivitiesWrapper actWrapper = new ActivitiesWrapper();
            actWrapper.redirectId = rec.id;
            actWrapper.hideEdit = true;
            actWrapper.name = rec.name;
            actWrapper.type = 'Broad Engagement';//rec.Interaction_Type_CPG__c;
            actWrapper.actId = rec.id;
            String baseClass = 'slds-timeline__item_expandable slds-media ';
            actWrapper.iconType = 'standard:list_email';
            actWrapper.dateOpened = String.valueOf(Date.valueOf(rec.et4ae5__DateOpened__c));
            actWrapper.dateClicked = String.valueOf(Date.valueOf(rec.Last_Clicked__c));

            actWrapper.className = baseClass + 'slds-timeline__item_event';
            actWrapper.dateValue = String.valueOf(Date.valueOf( rec.et4ae5__DateSent__c));
            actWrapper.showInformation = false;

            actWrapper.isIER = true;
            Map<Integer, FieldValuesWrapper> mapOfSortOrderAndFieldWrap = new Map<Integer, FieldValuesWrapper>();
            Integer fieldCount=0;
            for(Integer i=1; i<=fieldCount;i++) {
                actWrapper.lstOfFieldValues.add(mapOfSortOrderAndFieldWrap.get(i));
            }
            act.lstOfActivitiesWrapper.add(actWrapper);
        }

        act.lstOfActivitiesWrapper.sort();

        return act;
    }

    @AuraEnabled
    public static picklistWrapperParent getPicklistValues(List<string> fldNames) {
        List <String> allOpts = new list < String > ();
        picklistWrapperParent retVal = new picklistWrapperParent();
        List <picklistWrapper> lstOfPickListWrapper = new list <picklistWrapper>();
        CT_PE__Application_Settings__c myCS1 = CT_PE__Application_Settings__c.getValues('ATL PWS Profiles');
        List<String> lstOfPrfNames = new List<String>();
        if(myCS1!= NULL) {
            lstOfPrfNames = (myCS1.CT_PE__Setting_Value__c).split(',');
        }
        retVal.isPwsProfile = false;
        String prfName = [select id, name from profile where id=:UserInfo.getProfileId()][0].name;
        if( !lstOfPrfNames.isEmpty() && lstOfPrfNames.contains(prfName)){
            retVal.isPwsProfile = true;
        }
        String[] types = new String[]{'CT_PE__Activity__c'};
        Schema.DescribeSobjectResult[] results = Schema.describeSObjects(types);
        Schema.DescribeSObjectResult objDescribe = results[0];
        map < String, Schema.SObjectField > fieldMap = objDescribe.fields.getMap();
        for(string fld : fldNames){
            allOpts = new list < String > ();
            list < Schema.PicklistEntry > values = fieldMap.get(fld).getDescribe().getPickListValues();
            for (Schema.PicklistEntry a: values) {
                allOpts.add(a.getValue());
            }
            allOpts.sort();
            picklistWrapper wrpRec = new picklistWrapper();
            wrpRec.picklistName = fld;
            wrpRec.picklistValues = allOpts;
            lstOfPickListWrapper.add(wrpRec);
        }
        retVal.picklistVar = lstOfPickListWrapper;
        return retVal;
    }

    public class picklistWrapperParent {
        @AuraEnabled
        public List<picklistWrapper> picklistVar;
        @AuraEnabled
        public Boolean isPwsProfile;

    }

    public class picklistWrapper {
        @AuraEnabled
        public String picklistName;
        @AuraEnabled
        public List<String> picklistValues;

    }

    public class ActivityWrapper {
        @AuraEnabled
        public Integer activitiesNumber;
        @AuraEnabled
        public String viewAllUrl;
        @AuraEnabled
        public List<ActivitiesWrapper> lstOfActivitiesWrapper = new List<ActivitiesWrapper>();
        @AuraEnabled
        public String recordName;
    }

    public class ActivitiesWrapper implements Comparable{
        @AuraEnabled
        public String redirectId;
        @AuraEnabled
        public String actId;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public String type;
        @AuraEnabled
        public String dateOpened;
        @AuraEnabled
        public String dateClicked;
        @AuraEnabled
        public String kkrAttendees;
        @AuraEnabled
        public String description;
        @AuraEnabled
        public String notes;
        @AuraEnabled
        public String subtype;
        @AuraEnabled
        public String iconType;
        @AuraEnabled
        public String className;
        @AuraEnabled
        public String dateValue;
        @AuraEnabled
        public Boolean showInformation;
        @AuraEnabled
        public Boolean hideEdit;
        @AuraEnabled
        public Boolean isIER;
        @AuraEnabled
        public Boolean showDetails;
        @AuraEnabled
        public List<FieldValuesWrapper> lstOfFieldValues = new List<FieldValuesWrapper>();

        public Integer compareTo(Object compareTo) {
            // Cast argument to ActivitiesWrapper
            ActivitiesWrapper compareToAct = (ActivitiesWrapper)compareTo;

            // The return value of 0 indicates that both elements are equal.
            Integer returnValue = 0;
            if (this.dateValue > compareToAct.dateValue) {
                // Set return value to a positive value.
                returnValue = 1;
            } else if (this.dateValue < compareToAct.dateValue) {
                // Set return value to a negative value.
                returnValue = -1;
            }

            // We want DESC
            returnValue = returnValue * -1;

            return returnValue;
        }

    }

    public class FieldValuesWrapper {
        @AuraEnabled
        public String fieldLabel;
        @AuraEnabled
        public String fieldValue;
        @AuraEnabled
        public Boolean isLink;
        @AuraEnabled
        public Integer sortOrder;
        @AuraEnabled
        public String numberOfLinesStyle;
        @AuraEnabled
        public String mobileFieldLabel;

    }

    public class FilterJson {
        public String startDate;
        public String endDate;
        public String groups;
        public String activityType;
        public String pwsSubType;
        public String followUpNotes;
    }
}