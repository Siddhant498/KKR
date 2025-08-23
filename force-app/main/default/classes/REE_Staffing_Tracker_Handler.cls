public with sharing class REE_Staffing_Tracker_Handler {

    @AuraEnabled
    public static Map<String, String> initialize() {
        Map<String, String> response = new Map<String, String>();

        REE_Staffing_Tracker_Settings__c customSetting = REE_Staffing_Tracker_Settings__c.getInstance();

        CT_PE__Timesheet_Period__c timesheetPeriod;
        List<CT_PE__Timesheet_Period__c> timesheetPeriods = [select Id, CT_PE__Start__c, CT_PE__End__c, CT_PE__Timesheet_Type__c, (select Id from CT_PE__Timesheets__r) from CT_PE__Timesheet_Period__c where REE_Staffing__c = TRUE AND CT_PE__Start__c = THIS_WEEK order by CT_PE__Start__c];
        if (timesheetPeriods.isEmpty()) {
            CT_PE__Timesheet_Type__c reeTimesheetType = [SELECT Id from CT_PE__Timesheet_Type__c where Name='REE Staffing Tracker' limit 1];
            List<CT_PE__Timesheet_Period__c> lstTimesheetPeriods = [SELECT Id, CT_PE__Start__c, CT_PE__End__c, CT_PE__Timesheet_Type__c, (select Id from CT_PE__Timesheets__r) from CT_PE__Timesheet_Period__c where CT_PE__Timesheet_Type__c = :reeTimesheetType.Id AND CT_PE__Start__c < THIS_WEEK ORDER BY CT_PE__Start__c limit 1];

            CT_PE__Timesheet_Period__c lastWeekPeriod;
            if (lstTimesheetPeriods.size() > 0) {
                lastWeekPeriod = lstTimesheetPeriods[0];
                timesheetPeriod = lastWeekPeriod.clone(false);
            } else {
                timesheetPeriod = new CT_PE__Timesheet_Period__c();
            }

            timesheetPeriod.CT_PE__Start__c=System.today().toStartOfWeek().addDays(1);
            timesheetPeriod.CT_PE__End__c=System.today().toStartOfWeek().addDays(7);
            timesheetPeriod.REE_Staffing__c = true;
            timesheetPeriod.CT_PE__Timesheet_Type__c=reeTimesheetType.Id;
            upsert timesheetPeriod;
        } else {
            timesheetPeriod = timesheetPeriods[0];
        }

        CT_PE__Timesheet__c timesheet = getTimesheetFromPeriod(timesheetPeriod.Id);
        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems = new List<CT_PE__Timesheet_Line_Item__c>();
        if (timesheet.Id != null) {
            lstTimesheetLineItems = getLineItemsFromTimesheet(timesheet.Id);
        }
        lstTimesheetLineItems.add(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheet.Id));

        Set<Id> setAlreadyAddedDeals = new Set<Id>();
        for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItems) {
            setAlreadyAddedDeals.add(tli.CT_PE__Related_Project__c);
        }

        String strContactQuery = 'SELECT Id, Name, CT_PE__Employee_User__c FROM Contact';
        if (String.isNotBlank(customSetting.Contact_Filter__c)) {
            strContactQuery += ' WHERE ' + customSetting.Contact_Filter__c + ' ORDER BY Name';
        } else {
            strContactQuery += ' ORDER BY Name LIMIT 10';
        }

        String strDealQuery = 'SELECT Id, Name FROM CT_PE__Project__c';
        if (String.isNotBlank(customSetting.Deal_Filter__c)) {
            strDealQuery += ' WHERE (' + customSetting.Deal_Filter__c + ') OR Id in :setAlreadyAddedDeals ORDER BY Name';
        } else {
            strDealQuery += ' WHERE Id in :setAlreadyAddedDeals ORDER BY Name LIMIT 10';
        }


        List<Contact> lstContacts = Database.query(strContactQuery);
        List<CT_PE__Project__c> lstDeals = Database.query(strDealQuery);


        List<String> lstRank = new List<String>{'1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20'};
        List<String> lstIntensity = new List<String>{'High', 'Medium', 'Low'};

        system.debug('timesheet: ' + timesheet);
        response.put('lstContacts', JSON.serialize(lstContacts));
        response.put('lstDeals', JSON.serialize(lstDeals));
        response.put('lstRank', JSON.serialize(lstRank));
        response.put('lstIntensity', JSON.serialize(lstIntensity));
        response.put('timesheetPeriod', JSON.serialize(timesheetPeriod));
        response.put('timesheetPeriodId', JSON.serialize(timesheetPeriod.Id));
        response.put('timesheetPicklist', JSON.serialize(timesheetPeriods));
        response.put('timesheet', JSON.serialize(timesheet));
        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItems));
        response.put('hasPreviousTimesheets', String.valueOf(hasPreviousTimesheets(timesheetPeriod)));
        response.put('generateReportURL', JSON.serialize(customSetting.Generate_Report_URL__c));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> changePeriod(String timesheetPeriodId) {
        Map<String,String> response = new Map<String,String>();

        CT_PE__Timesheet_Period__c timesheetPeriod = [select Id, CT_PE__Start__c, CT_PE__End__c, CT_PE__Timesheet_Type__c from CT_PE__Timesheet_Period__c where Id=:timesheetPeriodId];
        CT_PE__Timesheet__c timesheet = getTimesheetFromPeriod(timesheetPeriod.Id);
        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems = new List<CT_PE__Timesheet_Line_Item__c>();
        if (timesheet.Id != null) {
            lstTimesheetLineItems = getLineItemsFromTimesheet(timesheet.Id);
        }
        lstTimesheetLineItems.add(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheet.Id));

        response.put('timesheetPeriod', JSON.serialize(timesheetPeriod));
        response.put('timesheet', JSON.serialize(timesheet));
        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItems));
        response.put('hasPreviousTimesheets', String.valueOf(hasPreviousTimesheets(timesheetPeriod)));

        return response;
    }

    @AuraEnabled
    public static Map<String, String> saveAndQueryLineItems(String timesheetListItemJSON, String timesheetId) {
        Map<String,String> response = new Map<String,String>();
        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems = (List<CT_PE__Timesheet_Line_Item__c>) System.JSON.deserialize(timesheetListItemJSON, List<CT_PE__Timesheet_Line_Item__c>.class);

        Boolean createNew = true;
        for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItems) {
            if (String.isBlank(tli.CT_PE__Related_Project__c)) {
                createNew = false;
            }
        }

        if (createNew) {
            lstTimesheetLineItems.add(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheetId));
        }

        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItems));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> deleteLineItem(String timesheetListItemJSON, Integer row) {
        Map<String,String> response = new Map<String,String>();
        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems = (List<CT_PE__Timesheet_Line_Item__c>) System.JSON.deserialize(timesheetListItemJSON, List<CT_PE__Timesheet_Line_Item__c>.class);

        CT_PE__Timesheet_Line_Item__c tli = lstTimesheetLineItems.get(row);
        lstTimesheetLineItems.remove(row);
        if (tli.Id != null) {
            delete tli;
        }

        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItems));
        return response;
    }

    @AuraEnabled
    public static Map<String, String> save(String timesheetListItemJSON, String timesheetJSON) {
        Map<String,String> response = new Map<String,String>();

        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems = (List<CT_PE__Timesheet_Line_Item__c>) System.JSON.deserialize(timesheetListItemJSON, List<CT_PE__Timesheet_Line_Item__c>.class);
        CT_PE__Timesheet__c timesheet = (CT_PE__Timesheet__c) System.JSON.deserialize(timesheetJSON, CT_PE__Timesheet__c.class);
        system.debug('timesheet: ' + timesheet);

        Set<String> setDuplicateDeals = new Set<String>();
        List<String> lstDuplicateDealIds = new List<String>();
        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItemsToUpdate = new List<CT_PE__Timesheet_Line_Item__c>();
        for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItems) {
            if (!String.isBlank(tli.CT_PE__Related_Project__c)) {
                if (!setDuplicateDeals.add(tli.CT_PE__Related_Project__c)) {
                    lstDuplicateDealIds.add(tli.CT_PE__Related_Project__c);
                } else {
                    lstTimesheetLineItemsToUpdate.add(tli);
                }
            }
        }

        if (lstDuplicateDealIds.size() > 0) {
            List<String> lstDuplicateDeals = new List<String>();
            for (CT_PE__Project__c deal : [SELECT Id, Name from CT_PE__Project__c where Id in :lstDuplicateDealIds ORDER BY Name]) {
                lstDuplicateDeals.add(deal.Name);
            }
            throw new AuraHandledException('There are duplicate deals listed below, please remove and save: ' + String.join(lstDuplicateDeals, ', '));
        }

        system.debug('lstTimesheetLineItemsToUpdate: ' + lstTimesheetLineItemsToUpdate);

        try {
            upsert lstTimesheetLineItemsToUpdate;
            upsert timesheet;
        } catch (exception e) {
            throw new AuraHandledException(e.getMessage());
        }

        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItemsToReturn = new List<CT_PE__Timesheet_Line_Item__c>();
        for (Integer i=0; i<=20; i++) {
            for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItemsToUpdate) {
                if (String.isNotBlank(tli.Rank__c) && Integer.valueOf(tli.Rank__c) == i) {
                    lstTimesheetLineItemsToReturn.add(tli);
                }
            }
        }

        for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItems) {
            if (String.isBlank(tli.Rank__c) && String.isNotBlank(tli.CT_PE__Related_Project__c)) {
                lstTimesheetLineItemsToReturn.add(tli);
            }
        }

        lstTimesheetLineItemsToReturn.add(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c=timesheet.Id));

        response.put('timesheetLineItems', JSON.serialize(lstTimesheetLineItemsToReturn));

        return response;
    }

    @AuraEnabled
    public static Map<String, String> copyFromPreviousWeek(String timesheetListItemJSON, String timesheetPeriodId, String lstDealsJSON) {
        Map<String, String> response = new Map<String, String>();

        List<CT_PE__Timesheet_Line_Item__c> lstExistingTimesheetLineItems = (List<CT_PE__Timesheet_Line_Item__c>) System.JSON.deserialize(timesheetListItemJSON, List<CT_PE__Timesheet_Line_Item__c>.class);
        List<CT_PE__Project__c> lstDeals = (List<CT_PE__Project__c>) System.JSON.deserialize(lstDealsJSON, List<CT_PE__Project__c>.class);

        Set<Id> setDealIds = new Set<Id>();
        for (CT_PE__Project__c deal : lstDeals) {
            setDealIds.add(deal.Id);
        }

        CT_PE__Timesheet_Type__c reeTimesheetType = [SELECT Id from CT_PE__Timesheet_Type__c where Name='REE Staffing Tracker' limit 1];
        List<CT_PE__Timesheet_Period__c> lstTimesheetPeriods = [SELECT Id, CT_PE__Start__c, CT_PE__End__c, CT_PE__Timesheet_Type__c, (select Id from CT_PE__Timesheets__r) from CT_PE__Timesheet_Period__c where CT_PE__Timesheet_Type__c = :reeTimesheetType.Id AND CT_PE__Start__c < THIS_WEEK ORDER BY CT_PE__Start__c DESC limit 1];

        CT_PE__Timesheet_Period__c lastWeekPeriod;
        if (lstTimesheetPeriods.size() > 0) {
            lastWeekPeriod = lstTimesheetPeriods[0];
        }

        CT_PE__Timesheet__c timesheet = getTimesheetFromPeriod(timesheetPeriodId);
        if (lastWeekPeriod != null) {
            CT_PE__Timesheet__c lastWeekTimesheet = getTimesheetFromPeriod(lastWeekPeriod.Id);

            List<CT_PE__Timesheet_Line_Item__c> lstLastWeekTLI = getLineItemsFromTimesheet(lastWeekTimesheet.Id, setDealIds);

            Set<String> setAlreadyAddedDeals = new Set<String>();
            for (CT_PE__Timesheet_Line_Item__c tli : lstExistingTimesheetLineItems) {
                setAlreadyAddedDeals.add(tli.CT_PE__Related_Project__c);
            }

            if (lstLastWeekTLI != null && lstLastWeekTLI.size() > 0) {
                List<CT_PE__Timesheet_Line_Item__c> lstTLIToInsert = new List<CT_PE__Timesheet_Line_Item__c>();
                for (CT_PE__Timesheet_Line_Item__c tli : lstLastWeekTLI) {
                    if (!setAlreadyAddedDeals.contains(tli.CT_PE__Related_Project__c)) {
                        CT_PE__Timesheet_Line_Item__c newTLI = tli.clone(false);
                        newTLI.CT_PE__Timesheet__c = timesheet.Id;
                        lstTLIToInsert.add(newTLI);

                        setAlreadyAddedDeals.add(tli.CT_PE__Related_Project__c);
                    }
                }

                lstExistingTimesheetLineItems.addAll(lstTLIToInsert);
            }
        }

        List<CT_PE__Timesheet_Line_Item__c> lstReturnTLI = new List<CT_PE__Timesheet_Line_Item__c>();
        for (CT_PE__Timesheet_Line_Item__c tli : lstExistingTimesheetLineItems) {
            if (String.isNotBlank(tli.CT_PE__Related_Project__c)) {
                lstReturnTLI.add(tli);
            }
        }
        lstReturnTLI.add(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c = timesheet.Id));

        system.debug('lstReturnTLI: ' + lstReturnTLI);
        response.put('timesheetLineItems', JSON.serialize(lstReturnTLI));
        return response;
    }

    private static CT_PE__Timesheet__c getTimesheetFromPeriod(Id timesheetPeriodId) {
        List<CT_PE__Timesheet__c> lstTimesheets = [select Id from CT_PE__Timesheet__c where CT_PE__Timesheet_Period__c = :timesheetPeriodId];

        CT_PE__Timesheet__c timesheet;
        if (!lstTimesheets.isEmpty()) {
            timesheet = lstTimesheets.get(0);
        } else {
            timesheet = new CT_PE__Timesheet__c(CT_PE__Timesheet_Period__c = timesheetPeriodId);
            insert timesheet;
        }

        return timesheet;
    }

    private static List<CT_PE__Timesheet_Line_Item__c> getLineItemsFromTimesheet(Id timesheetId) {
        return getLineItemsFromTimesheet(timesheetId, null);
    }

    private static List<CT_PE__Timesheet_Line_Item__c> getLineItemsFromTimesheet(Id timesheetId, Set<Id> setDealIds) {
        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems;

        if (setDealIds != null && setDealIds.size() > 0) {
            lstTimesheetLineItems = [SELECT Id, CT_PE__Timesheet__c, CT_PE__Related_Project__c, Deal_Lead__c, Deal_Lead_Intensity__c,
                    Execution__c, Execution_Intensity__c, Further_Support__c, Further_Support_Intensity__c, U_W__c, U_W_Intensity__c, Rank__c, Priority__c from CT_PE__Timesheet_Line_Item__c
                    where CT_PE__Timesheet__c = :timesheetId AND CT_PE__Related_Project__c IN :setDealIds order by CT_PE__Related_Project__r.Name];
        } else {
            lstTimesheetLineItems = [SELECT Id, CT_PE__Timesheet__c, CT_PE__Related_Project__c, Deal_Lead__c, Deal_Lead_Intensity__c,
                    Execution__c, Execution_Intensity__c, Further_Support__c, Further_Support_Intensity__c, U_W__c, U_W_Intensity__c, Rank__c, Priority__c from CT_PE__Timesheet_Line_Item__c where CT_PE__Timesheet__c = :timesheetId order by CT_PE__Related_Project__r.Name];
        }

        List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItemsToReturn = new List<CT_PE__Timesheet_Line_Item__c>();
        for (Integer i=0; i<=20; i++) {
            for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItems) {
                if (String.isNotBlank(tli.Rank__c) && Integer.valueOf(tli.Rank__c) == i) {
                    lstTimesheetLineItemsToReturn.add(tli);
                }
            }
        }

        for (CT_PE__Timesheet_Line_Item__c tli : lstTimesheetLineItems) {
            if (String.isBlank(tli.Rank__c)) {
                lstTimesheetLineItemsToReturn.add(tli);
            }
        }

        return lstTimesheetLineItemsToReturn;
    }

    private static Boolean hasPreviousTimesheets(CT_PE__Timesheet_Period__c timesheetPeriod) {
        Date weekStart = timesheetPeriod.CT_PE__Start__c;
        List<CT_PE__Timesheet_Period__c> timesheetPeriods = [select Id from CT_PE__Timesheet_Period__c where CT_PE__Start__c<:weekStart and CT_PE__Timesheet_Type__c = :timesheetPeriod.CT_PE__Timesheet_Type__c order by CT_PE__Start__c desc limit 1];
        if (timesheetPeriods.size() > 0)
            return true;
        else
                return false;
    }
}