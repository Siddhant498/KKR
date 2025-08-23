public with sharing class U_Timesheet_Controller {

    @AuraEnabled
    public static Map<String, String> initialize() {
        List<Contact> internalContacts = [select Id, Name from Contact where CT_PE__Employee_User__c = :UserInfo.getUserId() limit 1];
        if (internalContacts.size() == 0)throw new AuraHandledException('Current user does not have an Internal Contact.');

        return initializeWithContact(internalContacts.get(0).Id);
    }
    @AuraEnabled
    public static Map<String, String> initializeWithContact(String contactId) {
        Map<String, String> response = new Map<String, String>();

        Date startDate = System.today().toStartOfWeek();
        system.debug('contactId: ' + contactId);
        Boolean isAdmin = FeatureManagement.checkPermission('CT_PE__Timesheet_Admin');
        system.debug('isAdmin: ' + isAdmin);

        CT_PE__Timesheet_User_Setting__c timesheetUserSetting = CT_PE__Timesheet_User_Setting__c.getInstance();
        List<CT_PE__Timesheet_Type__c> timesheetTypes;

        if (String.isNotBlank(timesheetUserSetting.CT_PE__Timesheet_Type__c)) {
            timesheetTypes = [
                    SELECT Id, CT_PE__Instructions__c, CT_PE__Confirmation_Text__c,
                            CT_PE__Period_Selector_Future_Periods_Shown__c, CT_PE__Period_Selector_Past_Periods_Shown__c,
                            CT_PE__Submit_Days_From_End__c, CT_PE__Columns__c, CT_PE__Unit_Picklist_Values__c,
                            CT_PE__Required_Fields__c, CT_PE__Require_Complete_Draft__c, CT_PE__Time_Allocation_Unit__c,
                            CT_PE__Show_Availability__c, CT_PE__Show_Confirmation__c, CT_PE__Show_Save_Draft__c, CT_PE__Show_Categories__c,
                            CT_PE__Show_Submit__c, CT_PE__Show_Unit_Picklist__c, CT_PE__Show_MDs__c, CT_PE__Show_Total__c,
                            CT_PE__Internal_Contact_Filter__c, CT_PE__MD_Filter__c, CT_PE__Start_of_Week__c, CT_PE__Timesheet_Label__c, CT_PE__Unit_Label__c,
                            Timesheet_Period_Offset__c, Copy_From_Location__c
                    FROM CT_PE__Timesheet_Type__c
                    WHERE Name=:timesheetUserSetting.CT_PE__Timesheet_Type__c
                    LIMIT 1
            ];
            if (timesheetTypes.size() == 0)throw new AuraHandledException('No Timesheet Type with the name \'' + timesheetUserSetting.CT_PE__Timesheet_Type__c + '\' found.');
        } else {
            timesheetTypes = [
                    SELECT Id, CT_PE__Instructions__c, CT_PE__Confirmation_Text__c,
                            CT_PE__Period_Selector_Future_Periods_Shown__c, CT_PE__Period_Selector_Past_Periods_Shown__c,
                            CT_PE__Submit_Days_From_End__c, CT_PE__Columns__c, CT_PE__Unit_Picklist_Values__c,
                            CT_PE__Required_Fields__c, CT_PE__Require_Complete_Draft__c, CT_PE__Time_Allocation_Unit__c,
                            CT_PE__Show_Availability__c, CT_PE__Show_Confirmation__c, CT_PE__Show_Save_Draft__c, CT_PE__Show_Categories__c,
                            CT_PE__Show_Submit__c, CT_PE__Show_Unit_Picklist__c, CT_PE__Show_MDs__c, CT_PE__Show_Total__c,
                            CT_PE__Internal_Contact_Filter__c, CT_PE__MD_Filter__c, CT_PE__Start_of_Week__c, CT_PE__Timesheet_Label__c, CT_PE__Unit_Label__c,
                            Timesheet_Period_Offset__c
                    FROM CT_PE__Timesheet_Type__c
                    LIMIT 1
            ];
            if (timesheetTypes.size() == 0)throw new AuraHandledException('No Timesheet Type found.');
        }
        CT_PE__Timesheet_Type__c timesheetType = timesheetTypes[0];

        String timesheetLabel = 'timesheet';
        if (String.isNotBlank(timesheetType.CT_PE__Timesheet_Label__c))
            timesheetLabel = timesheetType.CT_PE__Timesheet_Label__c;

        String unitLabel = 'Hours';
        if (timesheetType.CT_PE__Time_Allocation_Unit__c=='Percent')
            unitLabel = '% of Week';
        if (String.isNotBlank(timesheetType.CT_PE__Unit_Label__c))
            unitLabel = timesheetType.CT_PE__Unit_Label__c;
        unitLabel = unitLabel.toUpperCase();

        List<Contact> lstContacts = new List<Contact>();
        String internalContactQuery = 'Select Id, Name, CT_PE__Employee_User__c from Contact';
        if (String.isNotBlank(timesheetType.CT_PE__Internal_Contact_Filter__c)) {
            internalContactQuery += ' where (' + timesheetType.CT_PE__Internal_Contact_Filter__c + ') or Id=:contactId';
        } else {
            internalContactQuery += ' where Id=:contactId';
        }
        internalContactQuery += ' order by Name';
        Contact internalContact;
        for (Contact c : Database.query(internalContactQuery)) {
            if (c.Id == contactId) {
                internalContact = c;
            }
            lstContacts.add(c);
        }

        Map<String, CT_PE__Timesheet_Related_To__c> mapRelatedTo = CT_PE__Timesheet_Related_To__c.getall();
        List<Integer> lstOrder = new List<Integer>();
        List<String> relatedToName = new List<String>();
        List<RelatedListWrapper> lstRelatedList = new List<RelatedListWrapper>();
        for (CT_PE__Timesheet_Related_To__c relatedTo : mapRelatedTo.values()) {
            lstOrder.add(Integer.valueOf(relatedTo.CT_PE__Order__c));
        }
        lstOrder.sort();

        for (Integer sOrder : lstOrder) {
            for (CT_PE__Timesheet_Related_To__c relatedTo : mapRelatedTo.values()) {
                if (Integer.valueOf(relatedTo.CT_PE__Order__c) == sOrder) {
                    relatedToName.add(relatedTo.Name);
                    break;
                }
            }
        }

        try {
            for (String settingName : relatedToName) {
                CT_PE__Timesheet_Related_To__c customSetting = mapRelatedTo.get(settingName);

                // List created from child records if child query filter is used
                List<Id> lstAllowedIds = new List<Id>();
                if (String.isNotBlank(customSetting.CT_PE__Child_Object__c)) {
                    String childQuery = 'select Id, ' + customSetting.CT_PE__Child_Parent_Field__c + ' from ' + customSetting.CT_PE__Child_Object__c;
                    if (String.isNotBlank(customSetting.CT_PE__Child_Filter__c)) {
                        childQuery += ' where ' + replaceQueryString(customSetting.CT_PE__Child_Filter__c, internalContact.CT_PE__Employee_User__c);
                    }

                    system.debug('Related Child Query: ' + childQuery);
                    for (SObject childObject : Database.query(childQuery)) {
                        if (childObject.get(customSetting.CT_PE__Child_Parent_Field__c) != null) {
                            lstAllowedIds.add(Id.valueOf(String.valueOf(childObject.get(customSetting.CT_PE__Child_Parent_Field__c))));
                        }
                    }
                }

                String sQuery = 'select Id, Name from ' + customSetting.CT_PE__Object__c;
                if (String.isNotBlank(customSetting.CT_PE__Filter__c))
                    sQuery += ' where ' + customSetting.CT_PE__Filter__c;
                if (String.isNotBlank(customSetting.Filter_2__c))
                    sQuery += ' ' + customSetting.Filter_2__c;
                if (String.isNotBlank(customSetting.CT_PE__Child_Filter__c)) {
                    sQuery += ' and Id in :lstAllowedIds';
                }
                sQuery += ' order by Name';
                system.debug('sQuery: ' + sQuery);
                lstRelatedList.add(new RelatedListWrapper(customSetting.Name, Database.query(sQuery)));
            }
        } catch (exception e) {
            throw new AuraHandledException(e.getLineNumber() + ': ' + e.getMessage());
        }

        List<String> columnLabels = new List<String>();
        List<String> columnNames = new List<String>();
        if (String.isNotBlank(timesheetType.CT_PE__Columns__c)) {
            columnNames = timesheetType.CT_PE__Columns__c.split(';');
            Map<String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get('CT_PE__Timesheet_Line_Item__c').getDescribe().fields.getMap();
            for (String s : columnNames) {
                if (fieldMap.get(s) == null) {
                    throw new AuraHandledException('Field \'' + s + '\' does not exist on Timesheet Line Item.');
                }
                columnLabels.add(fieldMap.get(s).getDescribe().getLabel());
            }
        }

        if(timesheetType.Timesheet_Period_Offset__c != null) {
            startDate = startDate.addDays(7 * Integer.valueOf(timesheetType.Timesheet_Period_Offset__c));
        }

        if (String.isNotBlank(timesheetType.CT_PE__Start_of_Week__c) && timesheetType.CT_PE__Start_of_Week__c == 'Monday') {
            startDate = convertToDayOfWeek(startDate, 'Mon');
        } else {
            startDate = convertToDayOfWeek(startDate, 'Sun');
        }

        Integer periodsBack = timesheetType.CT_PE__Period_Selector_Past_Periods_Shown__c != null ? Integer.valueOf(timesheetType.CT_PE__Period_Selector_Past_Periods_Shown__c) : 0;
        Integer periodsForward = timesheetType.CT_PE__Period_Selector_Future_Periods_Shown__c != null ? Integer.valueOf(timesheetType.CT_PE__Period_Selector_Future_Periods_Shown__c) : 0;
        Date firstDate = startDate.addDays(-7 * periodsBack);
        Date lastDate = startDate.addDays(7 * periodsForward);
        system.debug('firstDate1: ' + firstDate);


        //
        system.debug('firstDate2: ' + firstDate);
        system.debug('lastDate: ' + lastDate);

        List<CT_PE__Timesheet_Period__c> timesheetPeriods = [select Id, CT_PE__Start__c, CT_PE__End__c, CT_PE__Timesheet_Type__c, (select Id, CT_PE__Submitted__c from CT_PE__Timesheets__r where CT_PE__Contact__c =: internalContact.Id) from CT_PE__Timesheet_Period__c where CT_PE__Start__c >= :firstDate and CT_PE__Start__c <= :lastDate and CT_PE__Timesheet_Type__c = :timesheetType.Id order by CT_PE__Start__c];
        if (timesheetPeriods.size() == 0)throw new AuraHandledException('No ' + timesheetLabel + ' periods found between ' + firstDate + ' and ' + lastDate + '.');

        CT_PE__Timesheet_Period__c timesheetPeriod;

        // Get the first timesheet period after the last submitted period
        for (CT_PE__Timesheet_Period__c p : timesheetPeriods) {
            Boolean submitted = false;
            if (p.CT_PE__Timesheets__r != null) {
                for (CT_PE__Timesheet__c t : p.CT_PE__Timesheets__r) {
                    if (t.CT_PE__Submitted__c)
                        submitted = true;
                }
            }

            if (submitted)
                timesheetPeriod = null;
            else if (timesheetPeriod == null) {
                timesheetPeriod = p;
            }
        }
        // If the last record was also submitted, grab the first unsubmitted one
        if (timesheetPeriod == null) {
            for (CT_PE__Timesheet_Period__c p : timesheetPeriods) {
                Boolean submitted = false;
                if (p.CT_PE__Timesheets__r != null) {
                    for (CT_PE__Timesheet__c t : p.CT_PE__Timesheets__r) {
                        if (t.CT_PE__Submitted__c)
                            submitted = true;
                    }
                }

                if (!submitted) {
                    timesheetPeriod = p;
                }
            }
        }
        // If every record was submitted, grab the current date one
        if (timesheetPeriod == null) {
            for (CT_PE__Timesheet_Period__c p : timesheetPeriods) {
                if (p.CT_PE__Start__c == startDate) {
                    timesheetPeriod = p;
                }
            }
        }

        if (timesheetPeriod == null)throw new AuraHandledException('No ' + timesheetLabel + ' period found for current week.');

        CT_PE__Timesheet__c timesheet = getTimesheetFromPeriod(timesheetPeriod.Id, internalContact.Id);
        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = new List<TimesheetLineItemHelper>();
        if (timesheet.Id != null) {
            lstTimesheetLineItemHelpers = getLineItemsFromTimesheet(timesheet.Id, columnNames, false);
        }
        if (!timesheet.CT_PE__Submitted__c)
            lstTimesheetLineItemHelpers.add(new TimesheetLineItemHelper(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheet.Id), columnNames));


        Set<Id> setAddedContacts = new Set<Id>();
        Set<Id> setToAddContacts = new Set<Id>();
        String strMdQuery = 'select Id, Name from Contact where CT_PE__Employee_User__c != null';
        if (String.isNotBlank(timesheetType.CT_PE__MD_Filter__c)) {
            strMdQuery += ' and ' + timesheetType.CT_PE__MD_Filter__c;
        }
        List<Contact> lstMdContacts = new List<Contact>();
        if (timesheetType.CT_PE__Show_MDs__c) {
            for (Contact c : Database.query(strMdQuery)) {
                lstMdContacts.add(c);
                setAddedContacts.add(c.Id);
            }
        }

        for (TimesheetLineItemHelper tliHelper : lstTimesheetLineItemHelpers) {
            if (tliHelper.timesheetLineItem.CT_PE__MD_1__c != null && !setAddedContacts.contains(tliHelper.timesheetLineItem.CT_PE__MD_1__c)) {
                setToAddContacts.add(tliHelper.timesheetLineItem.CT_PE__MD_1__c);
            }
            if (tliHelper.timesheetLineItem.CT_PE__MD_2__c != null && !setAddedContacts.contains(tliHelper.timesheetLineItem.CT_PE__MD_2__c)) {
                setToAddContacts.add(tliHelper.timesheetLineItem.CT_PE__MD_2__c);
            }
        }

        if (setToAddContacts.size() > 0) {
            for (Contact c : [select Id, Name from Contact where Id in :setToAddContacts order by Name]) {
                lstMdContacts.add(c);
            }
        }



        List<Schema.PicklistEntry> staffingPicklistValues = CT_UI.Common_Schema.getDescribeField('CT_PE__Timesheet__c', 'CT_PE__Take_New_Staffing__c').getPickListValues();
        List<String> staffingPicklist = new List<String>();
        staffingPicklist.add('');
        for (Schema.PicklistEntry pv : staffingPicklistValues) {
            staffingPicklist.add(pv.getValue());
        }

        List<String> unitPicklist = new List<String>();
        unitPicklist.add('');
        if (String.isNotBlank(timesheetType.CT_PE__Unit_Picklist_Values__c)) {
            for (String s : timesheetType.CT_PE__Unit_Picklist_Values__c.split(',')) {
                unitPicklist.add(s.trim());
            }
        }

        List<Id> lstNullMds = new List<Id>();
        if (timesheetType.CT_PE__Show_MDs__c) {
            for (CT_PE__Timesheet_Internal_Project__c tip : [select Id from CT_PE__Timesheet_Internal_Project__c where CT_PE__Allow_Null_Md__c = true]) {
                lstNullMds.add(tip.Id);
            }
        }

        system.debug('timesheet: ' + timesheet);
        system.debug('final lstTimesheetLineItemHelpers: ' + lstTimesheetLineItemHelpers);
        response.put('contact', JSON.serialize(internalContact));
        response.put('lstContacts', JSON.serialize(lstContacts));
        response.put('lstMdContacts', JSON.serialize(lstMdContacts));
        response.put('timesheetType', JSON.serialize(timesheetType));
        response.put('timesheetPeriod', JSON.serialize(timesheetPeriod));
        response.put('timesheetPeriodId', JSON.serialize(timesheetPeriod.Id));
        response.put('timesheetPicklist', JSON.serialize(timesheetPeriods));
        response.put('timesheet', JSON.serialize(timesheet));
        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemHelpers));
        response.put('timesheetLabel', timesheetLabel);
        response.put('unitLabel', unitLabel);
        response.put('unitPicklist', JSON.serialize(unitPicklist));
        response.put('columnLabels', JSON.serialize(columnLabels));
        response.put('columnNames', JSON.serialize(columnNames));
        response.put('staffingPicklist', JSON.serialize(staffingPicklist));
        response.put('relatedNames', JSON.serialize(relatedToName));
        response.put('relatedList', JSON.serialize(lstRelatedList));
        response.put('isAdmin', String.valueOf(isAdmin));
        response.put('hasPreviousTimesheets', String.valueOf(hasPreviousTimesheets(timesheetPeriod)));
        response.put('nullMds', JSON.serialize(lstNullMds));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> changePeriod(String timesheetPeriodId, String internalContactId, List<String> columnNames) {
        Map<String,String> response = new Map<String,String>();

        CT_PE__Timesheet_Period__c timesheetPeriod = [select Id, CT_PE__Start__c, CT_PE__End__c, CT_PE__Timesheet_Type__c from CT_PE__Timesheet_Period__c where Id=:timesheetPeriodId];
        CT_PE__Timesheet__c timesheet = getTimesheetFromPeriod(timesheetPeriod.Id, internalContactId);
        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = new List<TimesheetLineItemHelper>();
        if (timesheet.Id != null) {
            lstTimesheetLineItemHelpers = getLineItemsFromTimesheet(timesheet.Id, columnNames, false);
        }
        if (!timesheet.CT_PE__Submitted__c)
            lstTimesheetLineItemHelpers.add(new TimesheetLineItemHelper(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheet.Id),columnNames));

        response.put('timesheetPeriod', JSON.serialize(timesheetPeriod));
        response.put('timesheet', JSON.serialize(timesheet));
        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemHelpers));
        response.put('hasPreviousTimesheets', String.valueOf(hasPreviousTimesheets(timesheetPeriod)));

        return response;
    }

    @AuraEnabled
    public static Map<String, String> saveAndQueryLineItems(String timesheetListItemJSON, String timesheetTypeJSON, Integer index, String timesheetId, List<String> columnNames) {
        Map<String,String> response = new Map<String,String>();
        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = (List<TimesheetLineItemHelper>) System.JSON.deserialize(timesheetListItemJSON, List<TimesheetLineItemHelper>.class);
        CT_PE__Timesheet_Type__c timesheetType = (CT_PE__Timesheet_Type__c) System.JSON.deserialize(timesheetTypeJSON, CT_PE__Timesheet_Type__c.class);

        TimesheetLineItemHelper tliHelper = lstTimesheetLineItemHelpers[index];
        if (String.isNotBlank(tliHelper.keyPair)) {
            CT_PE__Timesheet_Line_Item__c tli = tliHelper.convertToLineItem();

            // Prepop MD1/MD2
            if (timesheetType.CT_PE__Show_MDs__c) {
                CT_PE__Timesheet_Related_To__c relatedTo = tliHelper.relatedTo;
                tli.CT_PE__MD_1__c = null;
                tli.CT_PE__MD_2__c = null;
                if (String.isNotBlank(relatedTo.CT_PE__MD_Prepop_Type__c)) {
                    if (relatedTo.CT_PE__MD_Prepop_Type__c.equalsIgnoreCase('Related Field')) {
                        Set<String> setMds = new Set<String>{
                                relatedTo.CT_PE__MD_Prepop_Field_1__c, relatedTo.CT_PE__MD_Prepop_Field_2__c
                        };
                        List<String> lstMds = new List<String>();
                        lstMds.addAll(setMds);
                        String relatedToQuery = 'select Id, ' + String.join(lstMds, ', ') + ' from ' + relatedTo.CT_PE__Object__c + ' where Id = \'' + tli.get(relatedTo.CT_PE__Timesheet_Line_Item_Field__c) + '\' limit 1';
                        SObject relatedToRecord = Database.query(relatedToQuery);
                        tli.CT_PE__MD_1__c = String.valueOf(relatedToRecord.get(relatedTo.CT_PE__MD_Prepop_Field_1__c));
                        tli.CT_PE__MD_2__c = String.valueOf(relatedToRecord.get(relatedTo.CT_PE__MD_Prepop_Field_2__c));
                    } else if (relatedTo.CT_PE__MD_Prepop_Type__c.equalsIgnoreCase('Related Child Object')) {
                        String relatedToQuery = 'select Id, ' + relatedTo.CT_PE__MD_Prepop_Child_Field__c + ' from ' + relatedTo.CT_PE__MD_Prepop_Child_Object__c + ' where ' + relatedTo.CT_PE__MD_Prepop_Child_Parent_Field__c + ' = \'' + tli.get(relatedTo.CT_PE__Timesheet_Line_Item_Field__c) + '\'';
                        if (String.isNotBlank(relatedTo.CT_PE__MD_Prepop_Child_Filter__c)) {
                            relatedToQuery += ' and ' + relatedTo.CT_PE__MD_Prepop_Child_Filter__c;
                        }
                        relatedToQuery += ' order by ' + relatedTo.CT_PE__MD_Prepop_Child_Field__c.removeEnd('c') + 'r.Name';

                        List<SObject> lstRelatedToChildren = Database.query(relatedToQuery);

                        // Added in to check if real Ids
                        Set<Id> childIds = new Set<Id>();
                        Set<Id> realChildIds = new Set<Id>();
                        String objectType;
                        for (SObject sobj : lstRelatedToChildren) {
                            if (String.isBlank(objectType))
                                objectType = CT_UI.Common_Schema.getObjectNameFromId(String.valueOf(sobj.get(relatedTo.CT_PE__MD_Prepop_Child_Field__c)));

                            childIds.add(String.valueOf(sobj.get(relatedTo.CT_PE__MD_Prepop_Child_Field__c)));
                        }
                        if (String.isNotBlank(objectType)) {
                            for (SObject realRecord : Database.query('select Id from ' + objectType + ' where Id in :childIds')) {
                                realChildIds.add(realRecord.Id);
                            }

                            List<SObject> lstRealRelatedToChildren = new List<SObject>();
                            for (SObject sobj : lstRelatedToChildren) {
                                if (realChildIds.contains(String.valueOf(sobj.get(relatedTo.CT_PE__MD_Prepop_Child_Field__c)))) {
                                    lstRealRelatedToChildren.add(sobj);
                                }
                            }

                            if (lstRealRelatedToChildren.size() > 1) {
                                tli.CT_PE__MD_2__c = String.valueOf(lstRealRelatedToChildren.get(1).get(relatedTo.CT_PE__MD_Prepop_Child_Field__c));
                            }
                            if (lstRealRelatedToChildren.size() > 0) {
                                tli.CT_PE__MD_1__c = String.valueOf(lstRealRelatedToChildren.get(0).get(relatedTo.CT_PE__MD_Prepop_Child_Field__c));
                            }

                        }
                    }
                }
            }

            lstTimesheetLineItemHelpers[index] = new TimesheetLineItemHelper(tli, columnNames);
            if (lstTimesheetLineItemHelpers[index].categoryOptions.size() > 2) {
                lstTimesheetLineItemHelpers[index].timesheetLineItem.CT_PE__Category__c = null;
            }
        } else {
            lstTimesheetLineItemHelpers[index].projectId = null;
            lstTimesheetLineItemHelpers[index].relatedTo = null;
        }

        // Add a blank line item to the end
        system.debug('lstTimesheetLineItemHelpers: ' + lstTimesheetLineItemHelpers);
        if (lstTimesheetLineItemHelpers[lstTimesheetLineItemHelpers.size()-1].projectId != null) {
            lstTimesheetLineItemHelpers.add(new TimesheetLineItemHelper(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheetId), columnNames));
        }

        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemHelpers));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> deleteLineItem(String timesheetListItemJSON, Integer row) {
        Map<String,String> response = new Map<String,String>();
        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = (List<TimesheetLineItemHelper>) System.JSON.deserialize(timesheetListItemJSON, List<TimesheetLineItemHelper>.class);

        CT_PE__Timesheet_Line_Item__c tli = lstTimesheetLineItemHelpers.get(row).timesheetLineItem;
        lstTimesheetLineItemHelpers.remove(row);
        if (tli.Id != null) {
            delete tli;
        }

        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemHelpers));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> copyFromPreviousWeek(String timesheetPeriodId, String internalContactId, List<String> columnNames, String timesheetTypeId) {
        Map<String,String> response = new Map<String,String>();


        CT_PE__Timesheet_Period__c timesheetPeriod = [select Id, CT_PE__Start__c from CT_PE__Timesheet_Period__c where Id=:timesheetPeriodId];
        CT_PE__Timesheet__c timesheet = getTimesheetFromPeriod(timesheetPeriod.Id, internalContactId);

        Set<Id> setTimesheetPeriodIds = new Set<Id>();
        for (CT_PE__Timesheet__c t : [select Id, CT_PE__Timesheet_Period__c from CT_PE__Timesheet__c where Id in (select CT_PE__Timesheet__c from CT_PE__Timesheet_Line_Item__c where CT_PE__Timesheet__r.CT_PE__Contact__c = :internalContactId) and CT_PE__Timesheet_Period__r.CT_PE__Start__c < :timesheetPeriod.CT_PE__Start__c]) {
            setTimesheetPeriodIds.add(t.CT_PE__Timesheet_Period__c);
        }
        List<CT_PE__Timesheet_Period__c> lstPastPeriods = [select Id, CT_PE__Start__c from CT_PE__Timesheet_Period__c where Id in :setTimesheetPeriodIds order by CT_PE__Start__c desc limit 1];

        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = new List<TimesheetLineItemHelper>();
        if (lstPastPeriods.size() > 0) {
            CT_PE__Timesheet__c lastTimesheet = getTimesheetFromPeriod(lstPastPeriods[0].Id, internalContactId);
            if (lastTimesheet.Id != null) {
                lstTimesheetLineItemHelpers = getLineItemsFromTimesheet(lastTimesheet.Id, columnNames, true);
                for (TimesheetLineItemHelper tli : lstTimesheetLineItemHelpers) {
                    tli.timesheetLineItem.Id = null;
                    tli.timesheetLineItem.CT_PE__Timesheet__c = timesheet.Id;
                    //tli.timesheetLineItem.CT_PE__Units__c = null;
                }
            }
        }

        lstTimesheetLineItemHelpers.add(new TimesheetLineItemHelper(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheet.Id),columnNames));
        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemHelpers));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> save(String timesheetListItemJSON, String timesheetJSON, String timesheetTypeJSON, String contactId, List<String> nullMds, Boolean submit) {
        Map<String,String> response = new Map<String,String>();

        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = (List<TimesheetLineItemHelper>) System.JSON.deserialize(timesheetListItemJSON, List<TimesheetLineItemHelper>.class);
        CT_PE__Timesheet__c timesheet = (CT_PE__Timesheet__c) System.JSON.deserialize(timesheetJSON, CT_PE__Timesheet__c.class);
        CT_PE__Timesheet_Type__c timesheetType = (CT_PE__Timesheet_Type__c) System.JSON.deserialize(timesheetTypeJSON, CT_PE__Timesheet_Type__c.class);
        system.debug('timesheet: ' + timesheet);

        if (submit || timesheetType.CT_PE__Require_Complete_Draft__c) {
            String submitOrSave = 'save.';
            if (submit) submitOrSave = 'submit.';
            if (String.isNotBlank(timesheetType.CT_PE__Required_Fields__c)) {
                Set<String> setRequiredFields = new Set<String>();
                for (String s : timesheetType.CT_PE__Required_Fields__c.split(';')) {
                    setRequiredFields.add(s.toLowerCase().trim());
                }
                if (setRequiredFields.contains('availability') && String.isBlank(timesheet.CT_PE__Take_New_Staffing__c)) {
                    throw new AuraHandledException('Ability to take new staffings can not be blank to ' + submitOrSave);
                }
                system.debug('nullMds: ' + nullMds);
                set<String> setNullMds = new Set<String>();
                setNullMds.addAll(nullMds);
                for (TimesheetLineItemHelper tli : lstTimesheetLineItemHelpers) {
                    if (tli.isValidLineItem()) {
                        system.debug('tli: ' + tli);
                        if (setRequiredFields.contains('project') && (tli.getProjectField() == null || String.isBlank(tli.getProjectValue()))) {
                            throw new AuraHandledException('All line items must have a Deal to ' + submitOrSave);
                        }
                        if (setRequiredFields.contains('category') && String.isBlank(tli.timesheetLineItem.CT_PE__Category__c)) {
                            throw new AuraHandledException('All line items must have a Category to ' + submitOrSave);
                        }
                        if (setRequiredFields.contains('unit') && (tli.timesheetLineItem.CT_PE__Units__c == null || tli.timesheetLineItem.CT_PE__Units__c == 0)) {
                            throw new AuraHandledException('All line items must have time to ' + submitOrSave);
                        }
                        if (setRequiredFields.contains('md 1') && String.isBlank(tli.timesheetLineItem.CT_PE__MD_1__c) && !setNullMds.contains(tli.getProjectValue())) {
                            throw new AuraHandledException('All line items must have an MD 1 to ' + submitOrSave);
                        }
                        if (!timesheetType.CT_PE__Show_Unit_Picklist__c && tli.timesheetLineItem.CT_PE__Units__c != null) {
                            Double unitFloor = Math.floor(tli.timesheetLineItem.CT_PE__Units__c);
                            if (tli.timesheetLineItem.CT_PE__Units__c - unitFloor > 0) {
                                throw new AuraHandledException('% of Week can not contain a decimal');
                            }
                        }
                    }
                }
            }

            if (submit) timesheet.CT_PE__Submitted__c = true;
        }

        // Combine like line items (removed to try and prevent duplicates from appearing)
        /*List<CT_PE__Timesheet_Line_Item__c> timesheetLineItemsToDelete = new List<CT_PE__Timesheet_Line_Item__c>();
        Map<String, Double> mapDuplicateUnits = new Map<String, Double>();
        List<TimesheetLineItemHelper> lstUniqueLineItems = new List<TimesheetLineItemHelper>();
        for (TimesheetLineItemHelper tli : lstTimesheetLineItemHelpers) {
            if (tli.isValidLineItem()) {
                if (mapDuplicateUnits.get(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c) != null) {
                    Double units = mapDuplicateUnits.get(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c) + tli.timesheetLineItem.CT_PE__Units__c;
                    mapDuplicateUnits.put(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c, units);
                    if (tli.timesheetLineItem.Id != null) {
                        timesheetLineItemsToDelete.add(tli.timesheetLineItem);
                    }
                } else {
                    mapDuplicateUnits.put(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c, tli.timesheetLineItem.CT_PE__Units__c);
                }
            }
        }
        system.debug('mapDuplicateUnits: ' + mapDuplicateUnits);
        Set<String> setDuplicates = new Set<String>();
        for (TimesheetLineItemHelper tli : lstTimesheetLineItemHelpers) {
            if (!setDuplicates.contains(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c)) {
                setDuplicates.add(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c);
                tli.timesheetLineItem.CT_PE__Units__c = mapDuplicateUnits.get(tli.getProjectValue() + '_' + tli.timesheetLineItem.CT_PE__Category__c);
                lstUniqueLineItems.add(tli);
            }
        }*/


        List<CT_PE__Timesheet_Line_Item__c> timesheetLineItemsToUpsert = new List<CT_PE__Timesheet_Line_Item__c>();
        for (TimesheetLineItemHelper tliHelper : lstTimesheetLineItemHelpers) {
            if (tliHelper.isValidLineItem()) {
                timesheetLineItemsToUpsert.add(tliHelper.convertToLineItem());
            }
        }

        system.debug('timesheetLineItemsToUpsert: ' + timesheetLineItemsToUpsert);

        try {
            upsert timesheetLineItemsToUpsert;
            //delete timesheetLineItemsToDelete;
            upsert timesheet;
        } catch (exception e) {
            throw new AuraHandledException(e.getMessage());
        }

        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemHelpers));

        return response;
    }

    @AuraEnabled
    public static void unsubmit(String timesheetId) {
        update new CT_PE__Timesheet__c(Id=timesheetId, CT_PE__Submitted__c=false);
    }

    private static CT_PE__Timesheet__c getTimesheetFromPeriod(Id timesheetPeriodId, Id internalContactId) {
        List<CT_PE__Timesheet__c> lstTimesheets = [select Id, CT_PE__Take_New_Staffing__c, CT_PE__Confirmed__c, CT_PE__Submitted__c from CT_PE__Timesheet__c where CT_PE__Timesheet_Period__c = :timesheetPeriodId and CT_PE__Contact__c = :internalContactId];

        CT_PE__Timesheet__c timesheet;
        if (!lstTimesheets.isEmpty()) {
            timesheet = lstTimesheets.get(0);
        } else {
            Id timesheetOwnerId;
            List<Contact> lstInternalContacts = [select Id, CT_PE__Employee_User__c from Contact where Id =: internalContactId limit 1];
            if (lstInternalContacts.size() > 0) {
                timesheetOwnerId = lstInternalContacts.get(0).CT_PE__Employee_User__c;
            } else {
                timesheetOwnerId = UserInfo.getUserId();
            }
            timesheet = new CT_PE__Timesheet__c(CT_PE__Timesheet_Period__c = timesheetPeriodId, CT_PE__Contact__c = internalContactId, CT_PE__Confirmed__c = false, OwnerId=timesheetOwnerId);
            insert timesheet;
        }

        return timesheet;
    }

    private static List<TimesheetLineItemHelper> getLineItemsFromTimesheet(Id timesheetId, List<String> columnValues, Boolean clearId) {
        List<TimesheetLineItemHelper> lstTimesheetLineItemHelpers = new List<TimesheetLineItemHelper>();
        Set<String> setFields = new Set<String>{'Id','CT_PE__Category__c','CT_PE__Units__c', 'CT_PE__Timesheet__c', 'CT_PE__MD_1__c', 'CT_PE__MD_2__c'};
        if (CT_PE__Timesheet_Related_To__c.getall() == null || CT_PE__Timesheet_Related_To__c.getall().values().size() == 0) throw new AuraHandledException('At least one Related To Custom Setting record must exist.');
        for (CT_PE__Timesheet_Related_To__c relatedTo : CT_PE__Timesheet_Related_To__c.getall().values()) {
            if (String.isBlank(relatedTo.CT_PE__Timesheet_Line_Item_Field__c)) throw new AuraHandledException('All Related To Custom Settings must have a Line Item Field.');
            setFields.add(relatedTo.CT_PE__Timesheet_Line_Item_Field__c);
            setFields.add(relatedTo.CT_PE__Timesheet_Line_Item_Field__c.removeEnd('c') + 'r.Name');
        }
        setFields.addAll(columnValues);
        List<String> lstFields = new List<String>(setFields);
        String sQuery = 'select ' + String.join(lstFields, ',') + ' from CT_PE__Timesheet_Line_Item__c where CT_PE__Timesheet__c = :timesheetId order by CreatedDate';
        for (CT_PE__Timesheet_Line_Item__c tli : Database.query(sQuery)) {
            system.debug('tli: ' + tli);
            if (clearId) {
                lstTimesheetLineItemHelpers.add(new TimesheetLineItemHelper(tli.clone(false, true), columnValues));
            } else {
                lstTimesheetLineItemHelpers.add(new TimesheetLineItemHelper(tli, columnValues));
            }
        }

        system.debug('lstTimesheetLineItemHelpers: ' + lstTimesheetLineItemHelpers);
        return lstTimesheetLineItemHelpers;
    }

    private static Boolean hasPreviousTimesheets(CT_PE__Timesheet_Period__c timesheetPeriod) {
        Date weekStart = timesheetPeriod.CT_PE__Start__c;
        List<CT_PE__Timesheet_Period__c> timesheetPeriods = [select Id from CT_PE__Timesheet_Period__c where CT_PE__Start__c<:weekStart and CT_PE__Timesheet_Type__c = :timesheetPeriod.CT_PE__Timesheet_Type__c order by CT_PE__Start__c desc limit 1];
        if (timesheetPeriods.size() > 0)
            return true;
        else
                return false;
    }

    private static String replaceQueryString(String s) {
        return replaceQueryString(s, null);
    }

    private static String replaceQueryString(String s, Id contactId) {
        if (String.isNotBlank(s)) {
            if (contactId != null) {
                return s.replace('[userId]', contactId);
            } else {
                return s.replace('[userId]', UserInfo.getUserId());
            }
        } else {
            return '';
        }
    }

    private static Date convertToDayOfWeek(Date startDate, String day) {
        Date startOfWeek = startDate.toStartOfWeek();
        system.debug('day: ' + day + ', Start of Week: ' + ((DateTime)startOfWeek).formatGMT('E'));
        if (day == 'Sun' && ((DateTime)startOfWeek).formatGMT('E') == 'Mon') {
            return startOfWeek.addDays(-1);
        } else if (day == 'Mon' && ((DateTime)startOfWeek).formatGMT('E') == 'Sun') {
            return startOfWeek.addDays(1);
        } else {
            return startOfWeek;
        }
    }

    public class TimesheetLineItemHelper{
        @AuraEnabled public CT_PE__Timesheet_Line_Item__c timesheetLineItem {get; set;}
        @AuraEnabled public String projectId {get; set;}
        @AuraEnabled public String keyPair {get; set;}
        @AuraEnabled public List<String> categoryOptions {get;set;}
        @AuraEnabled public List<String> columnValues {get;set;}

        public CT_PE__Timesheet_Related_To__c relatedTo {get;set;}

        public TimesheetLineItemHelper(CT_PE__Timesheet_Line_Item__c tli){
            this.timesheetLineItem = tli;
            setupRelatedTo();
        }

        public TimesheetLineItemHelper(CT_PE__Timesheet_Line_Item__c tli, List<String> sColumns) {
            this.timesheetLineItem = tli;
            setupRelatedTo();
            columnValues = new List<String>();
            for (String s : sColumns) {
                columnValues.add(String.valueOf(timesheetLineItem.get(s.trim())));
            }
        }

        private void setupRelatedTo() {
            for (CT_PE__Timesheet_Related_To__c customSetting : CT_PE__Timesheet_Related_To__c.getall().values()) {
                if (timesheetLineItem.get(customSetting.CT_PE__Timesheet_Line_Item_Field__c) != null) {
                    this.projectId = (String)timesheetLineItem.get(customSetting.CT_PE__Timesheet_Line_Item_Field__c);
                    this.relatedTo = customSetting;
                    keyPair = relatedTo.Name + '-' + projectId;

                    if (String.isNotBlank(customSetting.CT_PE__Category_Values__c)) {
                        categoryOptions = new List<String>{''};
                        List<String> splitOptions = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(customSetting.CT_PE__Category_Values__c,';');
                        Set<String> setSplitOptions = new Set<String>(splitOptions);
                        if (splitOptions.size() == 1) {
                            timesheetLineItem.CT_PE__Category__c = splitOptions.get(0);
                        } else if (String.isNotBlank(timesheetLineItem.CT_PE__Category__c) && !setSplitOptions.contains(timesheetLineItem.CT_PE__Category__c)) {
                            timesheetLineItem.CT_PE__Category__c = null;
                        }
                        for (String option : splitOptions) {
                            categoryOptions.add(option.trim());
                        }
                    }
                }
            }
        }

        public String getProjectField() {
            if (relatedTo != null) {
                return relatedTo.CT_PE__Timesheet_Line_Item_Field__c;
            } else {
                return null;
            }
        }

        public String getProjectValue() {
            if (getProjectField() != null) {
                return String.valueOf(timesheetLineItem.get(getProjectField()));
            } else {
                return null;
            }
        }

        public Boolean isValidLineItem() {
            if (String.isNotBlank(timesheetLineItem.CT_PE__Category__c) ||
                    (timesheetLineItem.CT_PE__Units__c != null && timesheetLineItem.CT_PE__Units__c != 0) ||
                    String.isNotBlank(getProjectValue())) {
                return true;
            } else {
                return false;
            }
        }

        public CT_PE__Timesheet_Line_Item__c convertToLineItem() {
            system.debug('timesheetLineItem: ' + timesheetLineItem);
            CT_PE__Timesheet_Line_Item__c tli = timesheetLineItem;
            if (String.isNotBlank(keyPair)) {
                List<String> splitProject = keyPair.split('-');
                relatedTo = CT_PE__Timesheet_Related_To__c.getInstance(splitProject.get(0));
                tli.put(relatedTo.CT_PE__Timesheet_Line_Item_Field__c, splitProject.get(1));
            }

            for (CT_PE__Timesheet_Related_To__c customSetting : CT_PE__Timesheet_Related_To__c.getall().values()) {
                if (String.isBlank(keyPair) || customSetting.Id != relatedTo.Id) {
                    tli.put(customSetting.CT_PE__Timesheet_Line_Item_Field__c, null);
                }
            }
            return tli;
        }
    }

    public class RelatedListWrapper {
        @AuraEnabled public String sectionName {get;set;}
        @AuraEnabled public List<SObject> records {get;set;}

        public RelatedListWrapper(String s, List<SObject> r) {
            sectionName = s;
            records = r;
        }
    }
}