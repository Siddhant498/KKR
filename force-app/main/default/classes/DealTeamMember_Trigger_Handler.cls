public without sharing class DealTeamMember_Trigger_Handler {
    EntitlementMapping_Helper emHelper;

    public void generateDealSharingRule(List<CT_PE__Project_Team_Member__c> triggerNew) {
        emHelper = new EntitlementMapping_Helper();
        List<Id> lstTeamMemberIds = new List<Id>();
        List<Id> lstDealIds = new List<Id>();
        for (CT_PE__Project_Team_Member__c dealTM : triggerNew) {
            lstDealIds.add(dealTM.CT_PE__Project__c);
            lstTeamMemberIds.add(dealTM.CT_PE__Team_Member__c);
        }

        Map<Id, Id> mapTeamMember_Employee = new Map<Id, Id>();
        for (Contact c : [
                select Id, LastName, CT_PE__Employee_User__c from Contact where Id in :lstTeamMemberIds
                and CT_PE__Employee_User__c != null and CT_PE__Employee_User__r.IsActive = true
        ]) {
            if (c.CT_PE__Employee_User__c != null) {
                mapTeamMember_Employee.put(c.Id, c.CT_PE__Employee_User__c);
            }
        }

        // Check if sharing already created
        Map<Id, Set<Id>> mapDealSharing = new Map<Id, Set<Id>>();
        for (CT_PE__Project__Share dealShare : [select Id, ParentId, UserOrGroupId from CT_PE__Project__Share where ParentID in :lstDealIds and UserOrGroupId in :mapTeamMember_Employee.values()]) {
            if (mapDealSharing.get(dealShare.ParentId) == null)
                mapDealSharing.put(dealShare.ParentId, new Set<Id>());
            mapDealSharing.get(dealShare.ParentId).add(dealShare.UserOrGroupId);
        }

        Map<Id, Set<Id>> expectedSharingMap_Note = new Map<Id, Set<Id>>();

        List<CT_PE__Project__Share> dealShareForInsert = new List<CT_PE__Project__Share>();
        for (CT_PE__Project_Team_Member__c dealTM : getDealTeamMembers(triggerNew)) {
            system.debug('mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c): ' + mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c));
            CT_PE__Project__c tempDeal = new CT_PE__Project__c(
                High_Security__c = dealTM.CT_PE__Project__r.High_Security__c,
                Confi_Locked__c = dealTM.CT_PE__Project__r.Confi_Locked__c,
                Ultrasecure__c = dealTM.CT_PE__Project__r.Ultrasecure__c,
                Confidential_Deal__c = dealTM.CT_PE__Project__r.Confidential_Deal__c
            );
            if (!emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.DEAL_TEAM_MEMBER, tempDeal)) {
                System.debug('Security Level Check not passed: ' + dealTM.Id);
                continue;
            }

            if (mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c) != null) {
                system.debug('mapDealSharing.get(dealTM.CT_PE__Project__c): ' + mapDealSharing.get(dealTM.CT_PE__Project__c));
                system.debug('mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c): ' + mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c));
                if (mapDealSharing.get(dealTM.CT_PE__Project__c) == null || !mapDealSharing.get(dealTM.CT_PE__Project__c).contains(mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c))) {
                    dealShareForInsert.add(new CT_PE__Project__Share(
                        ParentId = dealTM.CT_PE__Project__c,
                        UserOrGroupId = mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c),
                        AccessLevel = 'Edit',
                        RowCause = Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
                    ));
                }

                if (expectedSharingMap_Note.get(dealTM.CT_PE__Project__c) == null) {
                    expectedSharingMap_Note.put(dealTM.CT_PE__Project__c, new Set<Id>());
                }
                expectedSharingMap_Note.get(dealTM.CT_PE__Project__c).add(mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c));
            }
        }

        insert dealShareForInsert;
    }

    public void deleteDealSharingRule(List<CT_PE__Project_Team_Member__c> triggerOld) {
        Set<Id> lstTeamMemberIds = new Set<Id>();
        Set<Id> lstDealIds = new Set<Id>();
        for (CT_PE__Project_Team_Member__c delTM : triggerOld) {
            lstDealIds.add(delTM.CT_PE__Project__c);
            lstTeamMemberIds.add(delTM.CT_PE__Team_Member__c);
        }

        Map<Id, Id> mapTeamMember_Employee = new Map<Id, Id>();
        for (Contact c : [
                select Id, CT_PE__Employee_User__c from Contact where Id in :lstTeamMemberIds
                and CT_PE__Employee_User__c != null and CT_PE__Employee_User__r.IsActive = true
        ]) {
            if (c.CT_PE__Employee_User__c != null) {
                mapTeamMember_Employee.put(c.Id, c.CT_PE__Employee_User__c);
            }
        }

        Map<Id, Set<Id>> mapEmployee_Share = new Map<Id, Set<Id>>();
        for (CT_PE__Project__Share dealShare : [
                select Id, UserOrGroupId, RowCause from CT_PE__Project__Share
                where ParentId in :lstDealIds
                and RowCause = :Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
        ]) {
            if (mapEmployee_Share.get(dealShare.UserOrGroupId) == null)
                mapEmployee_Share.put(dealShare.UserOrGroupId, new Set<Id>());
            mapEmployee_Share.get(dealShare.UserOrGroupId).add(dealShare.Id);
        }

        //List<CT_PE__Project__Share> lstDealSharesToDelete = new List<CT_PE__Project__Share>();
        Map<Id, Set<Id>> deleteSharingMap_Note = new Map<Id, Set<Id>>();
        Map<Id, CT_PE__Project__Share> sharesToDelete = new Map<Id, CT_PE__Project__Share>();
        for (CT_PE__Project_Team_Member__c dealTM : triggerOld) {
            if (mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c) != null && mapEmployee_Share.get(mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c)) != null) {
                for (Id shareId : mapEmployee_Share.get(mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c))) {
                    //lstDealSharesToDelete.add(new CT_PE__Project__Share(Id = shareId));
                    sharesToDelete.put(shareId, new CT_PE__Project__Share(Id = shareId));

                    if (deleteSharingMap_Note.get(dealTM.CT_PE__Project__c) == null) {
                        deleteSharingMap_Note.put(dealTM.CT_PE__Project__c, new Set<Id>());
                    }
                    deleteSharingMap_Note.get(dealTM.CT_PE__Project__c).add(mapTeamMember_Employee.get(dealTM.CT_PE__Team_Member__c));
                }
            }
        }

        delete sharesToDelete.values();
    }

    public void updateRelatedDealForTriggerRollup(List<CT_PE__Project_Team_Member__c> lstDealTeamMembers) {
        Set<Id> setDealIds = new Set<Id>();
        List<CT_PE__Project__c> lstDealsToUpdate = new List<CT_PE__Project__c>();
        for (CT_PE__Project_Team_Member__c dtm : lstDealTeamMembers) {
            if (setDealIds.add(dtm.CT_PE__Project__c)) {
                lstDealsToUpdate.add(new CT_PE__Project__c(Id=dtm.CT_PE__Project__c));
            }
        }

        update lstDealsToUpdate;
    }

    private List<CT_PE__Project_Team_Member__c> getDealTeamMembers(List<CT_PE__Project_Team_Member__c> dtmList) {
        return [
            SELECT Id, CT_PE__Team_Member__c, CT_PE__Project__c, CT_PE__Project__r.Confidential_Deal__c,
                CT_PE__Project__r.Confi_Locked__c, CT_PE__Project__r.Ultrasecure__c, CT_PE__Project__r.High_Security__c
            FROM CT_PE__Project_Team_Member__c WHERE Id IN :dtmList
        ];
    }
}