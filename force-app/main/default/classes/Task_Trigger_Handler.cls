public with sharing class Task_Trigger_Handler {
    private static final String STATUS_ONHOLD_INTERNAL = 'On Hold - Internal';
    private static final String STATUS_ONHOLD_REQUESTOR = 'On Hold - Requestor';
    private static final String STATUS_INPROGRESS = 'In Progress';
    private static final String STATUS_NOTSTARTED = 'Not Started';
    private static final String STATUS_CLOSED = 'Closed';
    private static final String STATUS_RESOLVED = 'Resolved';
    private static final String STATUS_REOPENED = 'Re-Opened';
    private static final String PROFILE_NONCST = 'Non-CST';

    public void statusAutomation(List<Task> lstTasks) {
        Set<Id> setCaseIds = new Set<Id>();
        Set<Id> setContactIds = new Set<Id>();
        List<String> lstEmails = new List<String>();
        for (Task t : lstTasks) {
            if (t.WhatId != null && CT_UI.Common_Schema.getObjectNameFromId(t.WhatId) == 'Case') {
                setCaseIds.add(t.WhatId);
                if (t.WhoId != null && CT_UI.Common_Schema.getObjectNameFromId(t.WhoId) == 'Contact') {
                    setContactIds.add(t.WhoId);
                }
            }
            if (t.From_Contact__c != null) {
                setContactIds.add(t.From_Contact__c);
            }
            if (String.isNotBlank(t.From_Address__c)) {
                lstEmails.add(t.From_Address__c);
            }
            system.debug('t.From_Contact__c: ' + t.From_Contact__c);
        }

        Map<Id, Contact> mapContacts = new Map<Id, Contact>();
        for (Contact c : [select Id, CT_PE__Employee_User__c, CT_PE__Employee_User__r.Profile.Name from Contact where Id in :setContactIds]) {
            mapContacts.put(c.Id, c);
        }

        Map<String, Id> mapEmail_UserID = new Map<String, Id>();
       // Profile cstProfile = [SELECT Id FROM Profile WHERE Name in( 'Client Services','Treasury')];
		
		Set<Id> ids = (new Map<Id, Profile>([SELECT Id FROM Profile WHERE Name in( 'Client Services','Treasury')])).keySet();
        for (User u : [select Id, Email from User where Email in :lstEmails and Email != null and ProfileId IN :ids and IsActive=true and Name != 'Client Services']) {
            mapEmail_UserID.put(u.Email, u.Id);
        }

        Map<Id, Case> mapCase = new Map<Id, Case>([select Id, OwnerId, Owner.Email, Status,recordtypeid from Case where Id in :setCaseIds]);

        List<Case> lstCasesToUpdate = new List<Case>();
        for (Task t : lstTasks) {
            if ((t.WhatId != null && CT_UI.Common_Schema.getObjectNameFromId(t.WhatId) == 'Case')) {
                Case c = mapCase.get(t.WhatId);
                Case updatedCase;
                if (c != null) {
                    updatedCase = new Case(Id = c.Id);
					
                    // FECS-3646
                    // When Inquiry Status = "Resolved" and non-CST KKR Contact (non-CST User Profile) responds THEN "Re-Opened"
                    // When Inquiry Status = "Resolved" and CST KKR Contact (on the CST User Profile) responds THEN Inquiry Status remains "Resolved"
                    if (c.Status == STATUS_CLOSED || c.Status == STATUS_RESOLVED ) {
                        updatedCase.Status = STATUS_REOPENED;
                    } /*else if (c.Status == STATUS_RESOLVED && t.From_Contact__c != null) {      FECS-4725 - Commented out as this code wouldn't be reached
                        Contact fromContact = mapContacts.get(t.From_Contact__c);
                        system.debug('fromContact: ' + fromContact);
                        if (fromContact != null &&
                                (fromContact.CT_PE__Employee_User__c == null ||
                                (fromContact.CT_PE__Employee_User__c != null &&
                                fromContact.CT_PE__Employee_User__r.Profile.Name == PROFILE_NONCST))) {
                            updatedCase.Status = STATUS_REOPENED;
                        }
                    }*/ else {
                        if (t.WhoId == null ||
                                (CT_UI.Common_Schema.getObjectNameFromId(t.WhoId) == 'Contact' && mapContacts.get(t.WhoId) != null && c.OwnerId != mapContacts.get(t.WhoId).CT_PE__Employee_User__c)) {
                            if (c.Status == STATUS_ONHOLD_REQUESTOR || c.Status == STATUS_ONHOLD_INTERNAL) {
                                updatedCase.Status = STATUS_INPROGRESS;
                            }
                        }
                        if (c.Owner.Email != t.From_Address__c && mapEmail_UserID.get(t.From_Address__c) != null) {
                          System.debug('First Method'+system.Label.Private_Wealth_Investor_Relations_User);
                            System.debug('First Method'+UserInfo.getUserId());
                            if(!(UserInfo.getUserId()).equals(system.Label.Private_Wealth_Investor_Relations_User)){
                            updatedCase.OwnerId = mapEmail_UserID.get(t.From_Address__c);
                           }
                            if (updatedCase.Status == STATUS_NOTSTARTED) {
                            System.debug('@@Inside Status');
                                updatedCase.Status = STATUS_INPROGRESS;
                            }
                        }
                    }
System.debug('****c.recordtypeid*****'+c.recordtypeid);
                    System.debug('****system.Label.ICS_Recordtype*****'+system.Label.ICS_Recordtype);
					if(c.recordtypeid.equals(system.Label.ICS_Recordtype)){
                        System.debug('****we are inn*****'+c.recordtypeid.equals(system.Label.ICS_Recordtype));
						updatedCase.L0_L1_Inquiry_Type__c='Treasury (Inquiries)';
                     	}
                    system.debug('First update:::'+updatedCase);
                    lstCasesToUpdate.add(updatedCase);
                }
            }
        }

        update lstCasesToUpdate;
    }

    public void captureFromAddress(List<Task> lstTasks) {
        List<String> lstEmails = new List<String>();
        for (Task t : lstTasks) {
            List<String> lstToAddresses = new List<String>();
            if (String.isNotBlank(t.Description)) {
                if (t.Description.contains('From:')) {
                    for (String emailRow : t.Description.split('\n')) {
                        if (String.isNotBlank(emailRow) && emailRow.contains('From:') && String.isBlank(t.From_Address__c)) {
                            String emailString = emailRow.remove('<').remove('>').trim();

                            Matcher m = Pattern.compile('[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+').matcher(emailString);
                            String reducedEmail = '';
                            while (m.find()) {
                                reducedEmail = m.group();
                                System.debug(reducedEmail);
                            }

                            if (String.isNotBlank(reducedEmail)) {
                                t.From_Address__c = reducedEmail;
                                lstEmails.add(reducedEmail);
                            }
                        }
                    }
                }

                if (t.Description.contains('To:')) {
                    Boolean toAddressSet = false;
                    for (String emailRow : t.Description.split('\n')) {
                        if (String.isNotBlank(emailRow) && emailRow.contains('To:') && !toAddressSet) {
                            String emailString = emailRow.substringAfter('To:').trim();
                            lstToAddresses.addAll(emailString.split(';'));
                            toAddressSet = true;
                            //lstEmails.add(emailString);
                        }
                    }
                }

                /*if (t.Description.contains('CC:')) {
                    for (String emailRow : t.Description.split('\n')) {
                        if (String.isNotBlank(emailRow) && emailRow.contains('CC:')) {
                            String emailString = emailRow.substringAfter('CC:').trim();
                            //t.To_Address__c = emailString;
                            lstToAddresses.addAll(emailString.split(';'));
                            //lstEmails.add(emailString);
                        }
                    }
                }*/
                t.To_Address__c = truncateString(String.join(lstToAddresses, '; '), 255);
            }
        }

        Map<String, Id> mapEmail_ContactId = new Map<String, Id>();
        for (Contact c : [select Id, Email, Portal_Email__c from Contact where Email in :lstEmails OR Portal_Email__c in :lstEmails]) {
            if (String.isNotBlank(c.Email))
                mapEmail_ContactId.put(c.Email.toLowerCase(), c.Id);
            if (String.isNotBlank(c.Portal_Email__c))
                mapEmail_ContactId.put(c.Portal_Email__c.toLowerCase(), c.Id);
        }

        for (Task t : lstTasks) {
            if (String.isNotBlank(t.From_Address__c) && mapEmail_ContactId.get(t.From_Address__c.toLowerCase()) != null) {
                t.From_Contact__c = mapEmail_ContactId.get(t.From_Address__c.toLowerCase());
            }
            system.debug('t.From_Contact__c: ' + t.From_Contact__c);
        }
    }

    public void updateCaseStatusFromToAddress(List<Task> lstTasks) {
        List<String> lstEmails = new List<String>();
        Map<Id, Case> mapCase = new Map<Id, Case>();
        for (Task t : lstTasks) {
            if ((t.WhatId != null && CT_UI.Common_Schema.getObjectNameFromId(t.WhatId) == 'Case')) {
                mapCase.put(t.WhatId, null);
                if (String.isNotBlank(t.From_Address__c)) {
                    lstEmails.add(t.From_Address__c);
                }
                if (String.isNotBlank(t.To_Address__c)) {
                    for (String toAddress : t.To_Address__c.split(';')) {
                        lstEmails.add(toAddress.trim());
                    }
                }
            }
        }

        mapCase = new Map<Id, Case>([SELECT Id, Contact.Email, Status,recordtypeid FROM Case WHERE Id IN :mapCase.keyset()]);

        Map<String, User> mapEmail_User = new Map<String, User>();
        Map<String, Contact> mapEmail_Contact = new Map<String, Contact>();
      // Profile cstProfile = [SELECT Id FROM Profile WHERE Name = 'Client Services'];
	  Set<Id> ids = (new Map<Id, Profile>([SELECT Id FROM Profile WHERE Name in( 'Client Services','Treasury')])).keySet();
      
        for (User u : [select Id, Email from User where Email in :lstEmails and Email != null and ProfileId IN :ids and IsActive=true and Name != 'Client Services']) {
            mapEmail_User.put(u.Email.toLowerCase(), u);
        }
		 
System.debug('mapEmail_User:::::'+mapEmail_User);

        for (Contact c : [select Id, Inquiry_Team__c, Email from Contact where Email in :lstEmails]) {
            mapEmail_Contact.put(c.Email.toLowerCase(), c);
        }

        List<Case> lstCasesToUpdate = new List<Case>();
        for (Task t : lstTasks) {
           if ((t.WhatId != null && CT_UI.Common_Schema.getObjectNameFromId(t.WhatId) == 'Case') && String.isNotBlank(t.From_Address__c) && t.From_Address__c.toLowerCase().endsWith('kkr.com')) {
                Case updatedCase = new Case(Id = t.WhatId);
                Boolean pendingSet = false;
                system.debug('From Address: ' + t.From_Address__c);
               System.debug('second line 195 Method'+system.Label.Private_Wealth_Investor_Relations_User);
                System.debug('second line 195 Method'+UserInfo.getUserId());
                    if (String.isNotBlank(t.From_Address__c) && 
                        mapEmail_User.get(t.From_Address__c.toLowerCase()) != null  && 
                !(UserInfo.getUserId()).equals(system.Label.Private_Wealth_Investor_Relations_User)) {
                    system.debug('USer: ' + mapEmail_User.get(t.From_Address__c.toLowerCase()));
                    updatedCase.OwnerId = mapEmail_User.get(t.From_Address__c.toLowerCase()).Id;
                }
                if (String.isNotBlank(t.To_Address__c)) {
                    for (String toAddress : t.To_Address__c.split(';')) {
                        toAddress = toAddress.trim().toLowerCase();
                        system.debug('To Address: ' + toAddress);
                        if (mapCase.containsKey(t.WhatId) && mapCase.get(t.WhatId).Status != STATUS_RESOLVED && mapCase.get(t.WhatId).Status != STATUS_CLOSED && mapCase.get(t.WhatId).Contact.Email != null && toAddress.trim().equalsIgnoreCase(mapCase.get(t.WhatId).Contact.Email.trim())) {
                            updatedCase.Status = STATUS_ONHOLD_REQUESTOR;
                            break;
                        }
                        if (mapEmail_Contact.get(toAddress) != null)system.debug('Inquiry Team: ' + mapEmail_Contact.get(toAddress).Inquiry_Team__c);
                        if (mapEmail_Contact.get(toAddress) != null && (mapEmail_Contact.get(toAddress).Inquiry_Team__c != 'Client Services' || mapEmail_Contact.get(toAddress).Inquiry_Team__c != 'Treasury' )&& toAddress.endsWith('kkr.com') && !pendingSet) {
                            updatedCase.Status = STATUS_ONHOLD_INTERNAL;
                            updatedCase.Pending__c = mapEmail_Contact.get(toAddress).Id;
                            pendingSet = true;
                        }
                    }
                }
               if(mapCase.get(t.WhatId).recordtypeid.equals(system.Label.ICS_Recordtype)){
                        System.debug('****we are inn*****'+mapCase.get(t.WhatId).recordtypeid.equals(system.Label.ICS_Recordtype));
						updatedCase.L0_L1_Inquiry_Type__c='Treasury (Inquiries)';

					}
               system.debug('Last update:::'+updatedCase);
                   // lstCasesToUpdate.add(updatedCase);
                lstCasesToUpdate.add(updatedCase);
            }
        }

        update lstCasesToUpdate;
    }

    private String truncateString(String s, Integer len) {
        if (String.isNotBlank(s)) {
            Integer maxSize = len!=null?len:255;
            if (s.length() > maxSize) {
                s = s.substring(0,maxSize);
            }
        }
        return s;
    }
}