public without sharing class Deal_Trigger_Handler {
    EntitlementMapping_Helper emHelper;
    private static final String RECORDTYPE_DIRECTLENDING = 'Real_Estate_Credit_Direct_Lending';

    public void setPrimaryOffice(List<CT_PE__Project__c> newList) {
        emHelper = new EntitlementMapping_Helper();
        User currentUser = [SELECT Id, Office_Code__c FROM User WHERE Id = :UserInfo.getUserId()];
        for (CT_PE__Project__c deal : newList) {
            if (String.isBlank(deal.Primary_Office__c) && emHelper.getOffice(currentUser.Office_Code__c) != null) {
                deal.Primary_Office__c = emHelper.getOffice(currentUser.Office_Code__c).Id;
            }
        }
    }

    public void updateSharingRule(List<CT_PE__Project__c> newList) {
        generateDealSharingRule(newList);
    }

    public void updateSharingRule(List<CT_PE__Project__c> oldList, List<CT_PE__Project__c> newList) {
        emHelper = new EntitlementMapping_Helper();

        List<CT_PE__Project__c> dealList = new List<CT_PE__Project__c>();
        for (Integer i = 0; i < oldList.size(); i++) {
            if (newList[i].Regenerate_Entitlements__c) {
                newList[i].Regenerate_Entitlements__c = false;
                dealList.add(newList[i]);
            } else if (oldList[i].Industry_Team__c != newList[i].Industry_Team__c) {
                dealList.add(newList[i]);
            } else if (
                (oldList[i].CT_PE__Status__c == 'Portfolio' || oldList[i].CT_PE__Status__c == 'Ex-Portfolio') &&
                (newList[i].CT_PE__Status__c != 'Portfolio' &&
                newList[i].CT_PE__Status__c != 'Ex-Portfolio')
            ) {
                dealList.add(newList[i]);
            } else if (
                (oldList[i].CT_PE__Status__c != 'Portfolio' && oldList[i].CT_PE__Status__c != 'Ex-Portfolio') &&
                (newList[i].CT_PE__Status__c == 'Portfolio' ||
                newList[i].CT_PE__Status__c == 'Ex-Portfolio')
            ) {
                dealList.add(newList[i]);
            } else if (oldList[i].Primary_Office__c != newList[i].Primary_Office__c) {
                dealList.add(newList[i]);
            } else if (
                oldList[i].Ultrasecure__c != newList[i].Ultrasecure__c ||
                oldList[i].High_Security__c != newList[i].High_Security__c ||
                oldList[i].Confidential_Deal__c != newList[i].Confidential_Deal__c ||
                oldList[i].Confi_Locked__c != newList[i].Confi_Locked__c
            ) {
                dealList.add(newList[i]);
            }
        }
        if (!dealList.isEmpty())
            generateDealSharingRule(dealList);
    }

    public void updateSharingRule_AfterInsert(List<CT_PE__Project__c> oldList, List<CT_PE__Project__c> newList) {
        emHelper = new EntitlementMapping_Helper();

        List<CT_PE__Project__c> dealList = new List<CT_PE__Project__c>();
        for (Integer i = 0; i < oldList.size(); i++) {
            if (newList[i].High_Security__c || newList[i].Confidential_Deal__c) {
                dealList.add(newList[i]);
            }
        }
        if (!dealList.isEmpty())
            generateDealSharingRule(dealList);
    }

    private void generateDealSharingRule(List<CT_PE__Project__c> dealList) {
        if (dealList == null || dealList.isEmpty())
            return;
        if (emHelper == null)
            emHelper = new EntitlementMapping_Helper();

        Map<Id, Set<String>> officeRegionMap = new Map<Id, Set<String>>();
        for (Deal_Office__c dealOffice : [
            SELECT Deal__c, Office__r.Office_Region__c
            FROM Deal_Office__c
            WHERE Deal__c IN :dealList
        ]) {
            if (officeRegionMap.get(dealOffice.Deal__c) == null)
                officeRegionMap.put(dealOffice.Deal__c, new Set<String>());
            officeRegionMap.get(dealOffice.Deal__c).add(dealOffice.Office__r.Office_Region__c);
        }
        for (CT_PE__Project__c deal : dealList) {
            if (officeRegionMap.get(deal.Id) == null)
                officeRegionMap.put(deal.Id, new Set<String>());
            officeRegionMap.get(deal.Id).add(emHelper.getOfficeRegion(deal.Primary_Office__c));
        }

        List<CT_PE__Project__Share> deleteShares = new List<CT_PE__Project__Share>();
        List<CT_PE__Project__Share> newDealShares = new List<CT_PE__Project__Share>();

        //Generate existing deal sharing map
        //deal Id > Group Id > dealShare record
        Map<Id, Map<Id, CT_PE__Project__Share>> existingDealShares = new Map<Id, Map<Id, CT_PE__Project__Share>>();
        for (CT_PE__Project__Share dealShare : [
            SELECT Id, ParentId, UserOrGroupId, RowCause
            FROM CT_PE__Project__Share
            WHERE
                RowCause != :Schema.CT_PE__Project__Share.RowCause.Owner
                AND RowCause != :Schema.CT_PE__Project__Share.RowCause.Rule
                AND RowCause != :Schema.CT_PE__Project__Share.RowCause.Manual
                AND ParentId IN :dealList
        ]) {
            if (existingDealShares.get(dealShare.ParentId) == null) {
                existingDealShares.put(dealShare.parentId, new Map<Id, CT_PE__Project__Share>());
            }
            existingDealShares.get(dealShare.ParentId).put(dealShare.UserOrGroupId, dealShare);
        }

        //Deal Grouping map
        Map<Id, List<Deal_Grouping__c>> dealGroupingMap = new Map<Id, List<Deal_Grouping__c>>();
        for (Deal_Grouping__c dg : [
            SELECT Id, Deal__c, Grouping__c, Grouping__r.Type__c, Grouping__r.Public_Group_Id__c
            FROM Deal_Grouping__c
            WHERE Deal__c IN :dealList
        ]) {
            if (dealGroupingMap.get(dg.Deal__c) == null)
                dealGroupingMap.put(dg.Deal__c, new List<Deal_Grouping__c>());
            dealGroupingMap.get(dg.Deal__c).add(dg);
        }

        // Process deal sharing records for each Deal
        for (CT_PE__Project__c deal : dealList) {
            System.debug('----- Processing deal: ' + deal.Name + ' - ' + deal.Id);
            if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.ENTITLEMENT, deal)) {
                Set<String> egmNames = new Set<String>();
                String status = ('Portfolio'.equalsIgnoreCase(deal.CT_PE__Status__c) ||
                    'Ex-Portfolio'.equalsIgnoreCase(deal.CT_PE__Status__c))
                    ? 'Portfolio'
                    : 'Pipeline';
                for (String officeRegion : officeRegionMap.get(deal.Id)) {
                    if (emHelper.getTeam(deal.Industry_Team__c) != null)
                        egmNames.add(
                            'Deal_' +
                            status +
                            '_' +
                            officeRegion +
                            '_' +
                            emHelper.getTeam(deal.Industry_Team__c).Industry_Team_Code__c
                        );
                    egmNames.add('Deal_' + status + '_' + officeRegion + '_All');
                }
                if (emHelper.getTeam(deal.Industry_Team__c) != null)
                    egmNames.add(
                        'Deal_' +
                        status +
                        '_Global_' +
                        emHelper.getTeam(deal.Industry_Team__c).Industry_Team_Code__c
                    );
                egmNames.add('Deal_' + status + '_Global_All');

                for (String egmName : egmNames) {
                    if (emHelper.getEGM(egmName) == null) {
                        System.debug('NOT MATCHED egmName: ' + egmName);
                        continue;
                    }
                    setDealSharingRecord(
                        emHelper.getEGM(egmName).Public_Group_Id__c,
                        deal.Id,
                        newDealShares,
                        existingDealShares,
                        null
                    );
                    System.debug('MATCHED egmName: ' + egmName);
                }
            }

            if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.LEGAL_COMPLIANCE, deal)) {
                if (emHelper.getEGM('Flags_Legal_Compliance') != null) {
                    setDealSharingRecord(
                        emHelper.getEGM('Flags_Legal_Compliance').Public_Group_Id__c,
                        deal.Id,
                        newDealShares,
                        existingDealShares,
                        null
                    );
                }
            }

            //COMMITTE
            /*if (emHelper.hasAccess_SecurityFlag(
                    EntitlementMapping_Helper.COMMITTEE,
                    deal.High_Security__c,
                    deal.Confi_Locked__c,
                    deal.Ultrasecure__c
            )) {
                String region = emHelper.getOfficeRegion(deal.Primary_Office__c);
                String reason = Schema.CT_PE__Project__Share.RowCause.Grouping_Committee__c;
                if (region == EntitlementMapping_Helper.REGION_ASIA) {
                    if (emHelper.getGrouping('Asian PE IC') != null)
                        setDealSharingRecord(emHelper.getGrouping('Asian PE IC').Public_Group_Id__c, deal.Id, newDealShares, existingDealShares, reason);
                    if (emHelper.getGrouping('Asian PE PMC') != null)
                        setDealSharingRecord(emHelper.getGrouping('Asian PE PMC').Public_Group_Id__c, deal.Id, newDealShares, existingDealShares, reason);
                } else if (region == EntitlementMapping_Helper.REGION_AMERICAS) {
                    if (emHelper.getGrouping('Americas PE IC') != null)
                        setDealSharingRecord(emHelper.getGrouping('Americas PE IC').Public_Group_Id__c, deal.Id, newDealShares, existingDealShares, reason);
                    if (emHelper.getGrouping('Americas PE PMC') != null)
                        setDealSharingRecord(emHelper.getGrouping('Americas PE PMC').Public_Group_Id__c, deal.Id, newDealShares, existingDealShares, reason);
                } else if (region == EntitlementMapping_Helper.REGION_EMEA) {
                    if (emHelper.getGrouping('European PE IC') != null)
                        setDealSharingRecord(emHelper.getGrouping('European PE IC').Public_Group_Id__c, deal.Id, newDealShares, existingDealShares, reason);
                    if (emHelper.getGrouping('European PE PMC') != null)
                        setDealSharingRecord(emHelper.getGrouping('European PE PMC').Public_Group_Id__c, deal.Id, newDealShares, existingDealShares, reason);
                }
            }*/

            if (dealGroupingMap.get(deal.Id) != null) {
                for (Deal_Grouping__c dealGrouping : dealGroupingMap.get(deal.Id)) {
                    if (dealGrouping.Grouping__c != null) {
                        if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.BUSINESS, deal)) {
                            if (dealGrouping.Grouping__r.Type__c == EntitlementMapping_Helper.BUSINESS) {
                                setDealSharingRecord(
                                    dealGrouping.Grouping__r.Public_Group_Id__c,
                                    deal.Id,
                                    newDealShares,
                                    existingDealShares,
                                    Schema.CT_PE__Project__Share.RowCause.Grouping_Business__c
                                );
                            }
                        }

                        if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.GEOGRAPHIC, deal)) {
                            if (dealGrouping.Grouping__r.Type__c == EntitlementMapping_Helper.GEOGRAPHIC) {
                                setDealSharingRecord(
                                    dealGrouping.Grouping__r.Public_Group_Id__c,
                                    deal.Id,
                                    newDealShares,
                                    existingDealShares,
                                    Schema.CT_PE__Project__Share.RowCause.Grouping_Geographic__c
                                );
                            }
                        }
                    }
                }
            }

            if (existingDealShares.get(deal.Id) != null && !existingDealShares.get(deal.Id).values().isEmpty()) {
                deleteShares.addAll(existingDealShares.get(deal.Id).values());
            }
        }
        System.debug('delete share size: ' + deleteShares.size());

        delete deleteShares;
        insert newDealShares;

        recalculateDealTeamMemberSharing(dealList);
    }

    private void setDealSharingRecord(
        Id groupId,
        Id dealId,
        List<CT_PE__Project__Share> newDealShares,
        Map<Id, Map<Id, CT_PE__Project__Share>> existingDealShares,
        String reason
    ) {
        if (groupId != null) {
            if (String.isBlank(reason))
                reason = Schema.CT_PE__Project__Share.RowCause.Deal_Entitlement__c;

            CT_PE__Project__Share dealShare = new CT_PE__Project__Share();
            dealShare.AccessLevel = 'Edit';
            dealShare.ParentId = dealId;
            dealShare.UserOrGroupId = groupId;
            dealShare.RowCause = reason;

            if (existingDealShares.get(dealId) == null) {
                newDealShares.add(dealShare);
            } else {
                if (existingDealShares.get(dealId).get(dealShare.UserOrGroupId) == null) {
                    newDealShares.add(dealShare);
                } else {
                    existingDealShares.get(dealId).remove(dealShare.UserOrGroupId);
                }
            }
        }
    }

    // -----------------
    // Deal Grouping
    // -----------------
    public void updateDealGroupings(List<CT_PE__Project__c> oldList, List<CT_PE__Project__c> newList) {
        List<CT_PE__Project__c> dealList = new List<CT_PE__Project__c>();
        for (Integer i = 0; i < oldList.size(); i++) {
            if (
                oldList[i].HQ_Country__c != newList[i].HQ_Country__c ||
                oldList[i].HQ_Country_Lookup__c != newList[i].HQ_Country_Lookup__c ||
                oldList[i].BU__c != newList[i].BU__c ||
                oldList[i].Ultrasecure__c != newList[i].Ultrasecure__c ||
                oldList[i].High_Security__c != newList[i].High_Security__c ||
                oldList[i].Confidential_Deal__c != newList[i].Confidential_Deal__c ||
                oldList[i].Confi_Locked__c != newList[i].Confi_Locked__c
            ) {
                dealList.add(newList[i]);
            }
        }
        if (!dealList.isEmpty())
            generateDealGroupings(dealList);
    }

    public void generateDealGroupings(List<CT_PE__Project__c> dealList) {
        emHelper = new EntitlementMapping_Helper();

        Map<Id, Set<Id>> expectedCountries = new Map<Id, Set<Id>>();
        Map<Id, Set<Id>> expectedBusinesses = new Map<Id, Set<Id>>();

        Set<Id> setHQCountry = new Set<Id>();
        for (CT_PE__Project__c deal : dealList) {
            setHQCountry.add(deal.HQ_Country_Lookup__c);
        }
        Map<Id, Country__c> mapCountry = new Map<Id, Country__c>(
            [SELECT Id, Grouping__c FROM Country__c WHERE Id IN :setHQCountry]
        );

        for (CT_PE__Project__c deal : dealList) {
            if (String.isNotBlank(deal.BU__c)) {
                for (String business : deal.BU__c.split(';')) {
                    Grouping__c grouping = emHelper.getGrouping(business);
                    if (grouping != null) {
                        if (expectedBusinesses.get(deal.Id) == null)
                            expectedBusinesses.put(deal.Id, new Set<Id>());
                        expectedBusinesses.get(deal.Id).add(grouping.Id);
                    }
                }
            }
            if (String.isNotBlank(deal.HQ_Country_Lookup__c)) {
                Id idGrouping = mapCountry.get(deal.HQ_Country_Lookup__c)?.Grouping__c;
                if (idGrouping != null) {
                    if (expectedCountries.get(deal.Id) == null)
                        expectedCountries.put(deal.Id, new Set<Id>());
                    expectedCountries.get(deal.Id).add(idGrouping);
                }
            }
        }
        System.debug('Expected Deal Groupings (Business): ' + expectedBusinesses);
        System.debug('Expected Deal Groupings (Countries): ' + expectedCountries);

        List<Deal_Grouping__c> deleteDealGroupings = new List<Deal_Grouping__c>();
        List<id> undeletedGroups= new List<id>(); //POL-1495
        for (Deal_Grouping__c dg : [SELECT Id, Deal__c, Grouping__c, Reason__c FROM 
        Deal_Grouping__c  WHERE Deal__c IN :dealList] ) {
          if(dg.Reason__c != 'Manual'){
            if (EntitlementMapping_Helper.BUSINESS == dg.Reason__c) {
                if (expectedBusinesses.get(dg.Deal__c) == null) {
                    deleteDealGroupings.add(dg);
                } else {
                    if (expectedBusinesses.get(dg.Deal__c).contains(dg.Grouping__c)) {
                        expectedBusinesses.get(dg.Deal__c).remove(dg.Grouping__c);
                    } else {
                        deleteDealGroupings.add(dg);
                    }
                }
            } else if (EntitlementMapping_Helper.GEOGRAPHIC == dg.Reason__c) {
                if (expectedCountries.get(dg.Deal__c) == null) {
                    deleteDealGroupings.add(dg);
                } else {
                    if (expectedCountries.get(dg.Deal__c).contains(dg.Grouping__c)) {
                        expectedCountries.get(dg.Deal__c).remove(dg.Grouping__c);
                    } else {
                        deleteDealGroupings.add(dg);
                    }
                }
            }
          } else {
            undeletedGroups.add(dg.Grouping__c); //POL-1495
                }
        }
        System.debug('Delete Deal Grouping size: ' + deleteDealGroupings.size());
        System.debug('Undelete Deal Grouping : ' + undeletedGroups);
        
        List<Deal_Grouping__c> newDealGroupings = new List<Deal_Grouping__c>();
        for (Id dealId : expectedBusinesses.keySet()) {
            for (Id groupingId : expectedBusinesses.get(dealId)) {
                if (String.isNotBlank(groupingId) && (!undeletedGroups.contains(groupingId))) { //POL-1495
                    Deal_Grouping__c dg = new Deal_Grouping__c(
                        Deal__c = dealId,
                        Grouping__c = groupingId,
                        Reason__c = EntitlementMapping_Helper.BUSINESS
                    );
                    if (!deleteDealGroupings.isEmpty()) {
                        dg.Id = deleteDealGroupings.get(deleteDealGroupings.size() - 1).Id;
                        deleteDealGroupings.remove(deleteDealGroupings.size() - 1);
                    }
                   
                    newDealGroupings.add(dg);
                }
            }
        }
        for (Id dealId : expectedCountries.keySet()) {
            for (Id groupingId : expectedCountries.get(dealId)) {
                if (String.isNotBlank(groupingId) && (!undeletedGroups.contains(groupingId))) { //POL-1495
                    Deal_Grouping__c dg = new Deal_Grouping__c(
                        Deal__c = dealId,
                        Grouping__c = groupingId,
                        Reason__c = EntitlementMapping_Helper.GEOGRAPHIC
                    );
                    if (!deleteDealGroupings.isEmpty()) {
                        dg.Id = deleteDealGroupings.get(deleteDealGroupings.size() - 1).Id;
                        deleteDealGroupings.remove(deleteDealGroupings.size() - 1);
                    }
                    newDealGroupings.add(dg);
                }
            }
        }
        System.debug('New Deal Grouping: ' + newDealGroupings);

        if (!deleteDealGroupings.isEmpty())
            delete deleteDealGroupings;
        if (!newDealGroupings.isEmpty())
            upsert newDealGroupings;
    }

    // -------------------
    // Deal Country lookup
    // -------------------
    public void setDealCountry(List<CT_PE__Project__c> oldList, List<CT_PE__Project__c> newList) {
        emHelper = new EntitlementMapping_Helper();
        Map<Id, Set<String>> mapDealOfficeCodes = new Map<Id, Set<String>>();
        for (Deal_Office__c objDealOffice : [
            SELECT Id, Office__c, Office__r.Office_Code__c, Deal__c
            FROM Deal_Office__c
            WHERE Deal__c IN :newList
        ]) {
            if (mapDealOfficeCodes.get(objDealOffice.Deal__c) == null) {
                mapDealOfficeCodes.put(objDealOffice.Deal__c, new Set<String>());
            }
            mapDealOfficeCodes.get(objDealOffice.Deal__c).add(objDealOffice.Office__r.Office_Code__c);
        }
        for (Integer i = 0; i < newList.size(); i++) {
            if (oldList == null || oldList[i].Re__c != newList[i].Re__c) {
                newList[i].Deal_Country__c = emHelper.getCountry(
                        newList[i].Re__c,
                        mapDealOfficeCodes.get(newList[i].Id)
                    )
                    ?.Id;
            }
            if (
                oldList == null ||
                oldList[i].HQ_Country__c != newList[i].HQ_Country__c ||
                newList[i].HQ_Country_Lookup__c == null
            ) {
                newList[i].HQ_Country_Lookup__c = emHelper.getCountry(
                        newList[i].HQ_Country__c,
                        mapDealOfficeCodes.get(newList[i].Id)
                    )
                    ?.Id;
            }
        }
    }

    public void setOwner_SecurityFlags(List<CT_PE__Project__c> newList) {
        emHelper = new EntitlementMapping_Helper();
        for (Integer i = 0; i < newList.size(); i++) {
            if (newList[i].OwnerId == emHelper.getCTAdminId()) {
                System.debug('Record owner is already CT Admin: ' + newList[i].Name + ' - ' + newList[i].Id);
            }
            if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.OWNER, newList[i])) {
                newList[i].OwnerId = emHelper.getCTAdminId();
            }
        }
    }

    // ------------------------------
    // Deal Team Member recalculation
    // ------------------------------
    public void recalculateDealTeamMemberSharing(List<CT_PE__Project__c> dealList) {
        System.debug('Recalculate Deal Team Member sharing');
        Map<Id, Set<Id>> dealAccessTrue = new Map<Id, Set<Id>>();
        Set<Id> dealAccessFalse = new Set<Id>();
        for (CT_PE__Project__c deal : dealList) {
            if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.DEAL_TEAM_MEMBER, deal)) {
                dealAccessTrue.put(deal.Id, new Set<Id>());
            } else {
                dealAccessFalse.add(deal.Id);
            }
        }

        Set<Id> dtmAccessTrue = new Set<Id>();
        Set<Id> dtmAccessFalse = new Set<Id>();
        for (CT_PE__Project_Team_Member__c dtm : [
            SELECT Id, CT_PE__Team_Member__r.CT_PE__Employee_User__c, CT_PE__Project__c
            FROM CT_PE__Project_Team_Member__c
            WHERE
                (CT_PE__Project__c IN :dealAccessTrue.keySet()
                OR CT_PE__Project__c IN :dealAccessFalse)
                AND CT_PE__Team_Member__r.CT_PE__Employee_User__r.IsActive = TRUE
        ]) {
            if (dealAccessFalse.contains(dtm.CT_PE__Project__c)) {
                dtmAccessFalse.add(dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__c);
            }
            if (dealAccessTrue.get(dtm.CT_PE__Project__c) != null) {
                dealAccessTrue.get(dtm.CT_PE__Project__c).add(dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__c);
                dtmAccessTrue.add(dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__c);
            }
        }

        List<CT_PE__Project__Share> deleteSharings = new List<CT_PE__Project__Share>();
        if (!dtmAccessFalse.isEmpty()) {
            deleteSharings = [
                SELECT Id
                FROM CT_PE__Project__Share
                WHERE
                    ParentId IN :dealAccessFalse
                    AND UserOrGroupId IN :dtmAccessFalse
                    AND RowCause = :Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
            ];
        }

        if (!dtmAccessTrue.isEmpty()) {
            for (CT_PE__Project__Share sharing : [
                SELECT Id, ParentId, UserOrGroupId
                FROM CT_PE__Project__Share
                WHERE ParentId IN :dealAccessFalse AND UserOrGroupId IN :dtmAccessFalse
            ]) {
                if (dealAccessTrue.get(sharing.ParentId) != null) {
                    if (!dealAccessTrue.get(sharing.ParentId).remove(sharing.UserOrGroupId)) {
                        deleteSharings.add(sharing);
                    }
                }
            }

            List<CT_PE__Project__Share> insertSharings = new List<CT_PE__Project__Share>();
            for (Id parentId : dealAccessTrue.keySet()) {
                if (!dealAccessTrue.get(parentId).isEmpty()) {
                    for (Id memberId : dealAccessTrue.get(parentId)) {
                        insertSharings.add(
                            new CT_PE__Project__Share(
                                ParentId = parentId,
                                UserOrGroupId = memberId,
                                AccessLevel = 'Edit',
                                RowCause = Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
                            )
                        );
                    }
                }
            }

            System.debug('Insert Deal Team Member sharings: ' + insertSharings.size());
            insert insertSharings;
        }

        System.debug('Delete Deal Team Member sharings: ' + deleteSharings.size());
        delete deleteSharings;
    }

    // ------------------------------
    // Note & IC Note Sharings
    // ------------------------------
    public void processDealRecordsForNoteSharing(List<CT_PE__Project__c> newList) {
        // NO COMMITTEE
        Set<Id> dealIds = new Set<Id>();
        Set<Id> dealIdsUltrasecure = new Set<Id>();
        for (CT_PE__Project__c deal : newList) {
            if (deal.Ultrasecure__c) {
                dealIdsUltrasecure.add(deal.Id);
            } else {
                dealIds.add(deal.Id);
            }
        }

        generateNoteSharings_Future(JSON.serialize(dealIds), JSON.serialize(dealIdsUltrasecure));

        // COMMITTEE
        /*
        emHelper = new EntitlementMapping_Helper();
        Map<String,Set<Id>> dealIdsMap = new Map<String,Set<Id>>();
        dealIdsMap.put('normal', new Set<Id>());
        dealIdsMap.put('ultrasecure', new Set<Id>());
        dealIdsMap.put(EntitlementMapping_Helper.REGION_ASIA, new Set<Id>());
        dealIdsMap.put(EntitlementMapping_Helper.REGION_AMERICAS, new Set<Id>());
        dealIdsMap.put(EntitlementMapping_Helper.REGION_EMEA, new Set<Id>());
        dealIdsMap.put('all', new Set<Id>());
        for (CT_PE__Project__c deal : newList) {
            if (deal.Ultrasecure__c) {
                dealIdsMap.get('ultrasecure').add(deal.Id);

                String region = emHelper.getOfficeRegion(deal.Primary_Office__c);
                if (String.isNotBlank(region)) {
                    dealIdsMap.get(region).add(deal.Id);
                }
            } else {
                dealIdsMap.get('normal').add(deal.Id);
            }

            dealIdsMap.get('all').add(deal.Id);
        }
        generateNoteSharings_Future(JSON.serialize(dealIdsMap));*/
    }

    private static void generateNoteSharings(Map<Id, List<CT_PE__Project__Share>> expectedSharingMap) {
        List<Note__c> noteList = [SELECT Id, Deal__c FROM Note__c WHERE Deal__c IN :expectedSharingMap.keySet()];
        Map<String, Note__Share> existingShareMap = new Map<String, Note__Share>();
        for (
            Note__Share ns : [
                SELECT Id, ParentId, UserOrGroupId, RowCause
                FROM Note__Share
                WHERE ParentId IN :noteList
                //AND RowCause != :Schema.Note__Share.RowCause.Owner
            ]
        ) {
            existingShareMap.put(ns.ParentId + '' + ns.UserOrGroupId, ns);
        }

        List<Note__Share> newShareList = new List<Note__Share>();
        for (Note__c n : noteList) {
            if (expectedSharingMap.get(n.Deal__c) != null) {
                for (CT_PE__Project__Share dealShare : expectedSharingMap.get(n.Deal__c)) {
                    if (existingShareMap.containsKey(n.Id + '' + dealShare.UserOrGroupId)) {
                        existingShareMap.remove(n.Id + '' + dealShare.UserOrGroupId);
                    } else {
                        Note__Share ns = new Note__Share(
                            AccessLevel = 'Edit',
                            RowCause = dealShare.RowCause,
                            ParentId = n.Id,
                            UserOrGroupId = dealShare.UserOrGroupId
                        );

                        if (
                            dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Rule ||
                            dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Owner
                        ) {
                            ns.RowCause = Schema.Note__Share.RowCause.Parent_Criteria_Sharing__c;
                        }

                        newShareList.add(ns);
                    }
                }
            }
        }

        if (!newShareList.isEmpty()) {
            for (Database.SaveResult sr : Database.insert(newShareList, false)) {
                for (Database.Error error : sr.errors) {
                    System.debug(error.getMessage());
                }
            }
        }
        if (!existingShareMap.isEmpty()) {
            Database.delete(existingShareMap.values(), false);
        }
    }

    private static void generateInteractionSharings(Map<Id, List<CT_PE__Project__Share>> expectedSharingMap) {
        List<CT_PE__Activity__c> interactionList = [
            SELECT Id, Deal__c
            FROM CT_PE__Activity__c
            WHERE Deal__c IN :expectedSharingMap.keySet()
        ];
        Map<String, CT_PE__Activity__Share> existingShareMap = new Map<String, CT_PE__Activity__Share>();
        for (
            CT_PE__Activity__Share iShare : [
                SELECT Id, ParentId, UserOrGroupId, RowCause
                FROM CT_PE__Activity__Share
                WHERE ParentId IN :interactionList
                //AND RowCause != :Schema.CT_PE__Activity__Share.RowCause.Owner
            ]
        ) {
            existingShareMap.put(iShare.ParentId + '' + iShare.UserOrGroupId, iShare);
        }

        List<CT_PE__Activity__Share> newShareList = new List<CT_PE__Activity__Share>();
        for (CT_PE__Activity__c interaction : interactionList) {
            if (expectedSharingMap.get(interaction.Deal__c) != null) {
                for (CT_PE__Project__Share dealShare : expectedSharingMap.get(interaction.Deal__c)) {
                    if (existingShareMap.containsKey(interaction.Id + '' + dealShare.UserOrGroupId)) {
                        existingShareMap.remove(interaction.Id + '' + dealShare.UserOrGroupId);
                    } else {
                        CT_PE__Activity__Share iShare = new CT_PE__Activity__Share(
                            AccessLevel = 'Edit',
                            RowCause = dealShare.RowCause,
                            ParentId = interaction.Id,
                            UserOrGroupId = dealShare.UserOrGroupId
                        );

                        if (
                            dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Rule ||
                            dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Owner
                        ) {
                            iShare.RowCause = Schema.CT_PE__Activity__Share.RowCause.Parent_Criteria_Sharing__c;
                        }

                        newShareList.add(iShare);
                    }
                }
            }
        }

        if (!newShareList.isEmpty()) {
            for (Database.SaveResult sr : Database.insert(newShareList, false)) {
                for (Database.Error error : sr.errors) {
                    System.debug(error.getMessage());
                }
            }
        }
        if (!existingShareMap.isEmpty()) {
            Database.delete(existingShareMap.values(), false);
        }
    }

    // NO COMMITTEE
    @future
    public static void generateNoteSharings_Future(String dealIdsJSON, String dealIdsUltrasecureJSON) {
        System.debug('----- Process sharing records for Note and IC Note');
        Set<Id> dealIds = (Set<Id>) JSON.deserialize(dealIdsJSON, Set<Id>.class);
        Set<Id> dealIdsUltrasecure = (Set<Id>) JSON.deserialize(dealIdsUltrasecureJSON, Set<Id>.class);

        processNoteAndICNoteSharings(dealIds, dealIdsUltrasecure);
    }

    public static void processNoteAndICNoteSharings(Set<Id> dealIds, Set<Id> dealIdsUltrasecure) {
        Map<Id, List<CT_PE__Project__Share>> expectedSharingMap = new Map<Id, List<CT_PE__Project__Share>>();
        for (
            CT_PE__Project__Share dealShare : [
                SELECT Id, ParentId, UserOrGroupId, RowCause
                FROM CT_PE__Project__Share
                WHERE ParentId IN :dealIds OR ParentId IN :dealIdsUltrasecure
                //AND RowCause != :Schema.CT_PE__Project__Share.RowCause.Owner
            ]
        ) {
            if (expectedSharingMap.get(dealShare.ParentId) == null)
                expectedSharingMap.put(dealShare.ParentId, new List<CT_PE__Project__Share>());

            if (dealIdsUltrasecure.contains(dealShare.ParentId)) {
                if (
                    dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c ||
                    dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Manual ||
                    dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Rule
                ) {
                    expectedSharingMap.get(dealShare.ParentId).add(dealShare);
                }
            } else if (dealIds.contains(dealShare.ParentId)) {
                expectedSharingMap.get(dealShare.ParentId).add(dealShare);
            }
        }

        //Generating sharing records
        generateNoteSharings(expectedSharingMap);
        generateInteractionSharings(expectedSharingMap);
    }

    public void generateInteractionSharing_AfterInsert(List<CT_PE__Activity__c> newList) {
        Set<Id> dealIds = new Set<Id>();
        Set<Id> dealIdsUltrasecure = new Set<Id>();
        for (CT_PE__Activity__c interaction : [
            SELECT Id, Deal__c, Deal__r.Ultrasecure__c
            FROM CT_PE__Activity__c
            WHERE Id IN :newList
        ]) {
            if (interaction.Deal__r.Ultrasecure__c) {
                dealIdsUltrasecure.add(interaction.Deal__c);
            } else {
                dealIds.add(interaction.Deal__c);
            }
        }

        Map<Id, List<CT_PE__Project__Share>> expectedSharingMap = new Map<Id, List<CT_PE__Project__Share>>();
        for (
            CT_PE__Project__Share dealShare : [
                SELECT Id, ParentId, UserOrGroupId, RowCause
                FROM CT_PE__Project__Share
                WHERE ParentId IN :dealIds OR ParentId IN :dealIdsUltrasecure
                //AND RowCause != :Schema.CT_PE__Project__Share.RowCause.Owner
            ]
        ) {
            if (expectedSharingMap.get(dealShare.ParentId) == null)
                expectedSharingMap.put(dealShare.ParentId, new List<CT_PE__Project__Share>());

            if (dealIdsUltrasecure.contains(dealShare.ParentId)) {
                if (
                    dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c ||
                    dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Manual
                ) {
                    expectedSharingMap.get(dealShare.ParentId).add(dealShare);
                }
            } else if (dealIds.contains(dealShare.ParentId)) {
                expectedSharingMap.get(dealShare.ParentId).add(dealShare);
            }
        }

        List<CT_PE__Activity__Share> newShareList = new List<CT_PE__Activity__Share>();
        for (CT_PE__Activity__c interaction : newList) {
            if (expectedSharingMap.get(interaction.Deal__c) != null) {
                for (CT_PE__Project__Share dealShare : expectedSharingMap.get(interaction.Deal__c)) {
                    if (dealShare != null) {
                        CT_PE__Activity__Share iShare = new CT_PE__Activity__Share(
                            AccessLevel = 'Edit',
                            RowCause = dealShare.RowCause,
                            ParentId = interaction.Id,
                            UserOrGroupId = dealShare.UserOrGroupId
                        );

                        if (
                            dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Rule ||
                            dealShare.RowCause == Schema.CT_PE__Project__Share.RowCause.Owner
                        ) {
                            iShare.RowCause = Schema.CT_PE__Activity__Share.RowCause.Parent_Criteria_Sharing__c;
                        }

                        newShareList.add(iShare);
                    }
                }
            }
        }

        if (!newShareList.isEmpty())
            Database.insert(newShareList, false);
    }
    public static void updateCompanyGICS(Map<ID, CT_PE__Project__c> oldMap, List<CT_PE__Project__c> newList) {
        Set<ID> AcccountIDSet = new Set<ID>();
        List<Account> updateAccounts = new List<Account>();
        for (CT_PE__Project__c thisProject : newList) {
            if (thisProject.GICS_Id__c != oldMap.get(thisProject.ID).GICS_Id__c) {
                AcccountIDSet.add(thisProject.CT_PE__Account__c);
            }
        }
        List<Account> AccountList = [SELECT ID, GICS_Id__c, GICS_Name__c FROM ACCOUNT WHERE ID IN :AcccountIDSet];
        for (CT_PE__Project__c thisProject : newList) {
            for (Account thisAccount : AccountList) {
                if (thisProject.CT_PE__Account__c == thisAccount.ID) {
                    //if (thisAccount.GICS_Id__c == NULL) {
                    thisAccount.GICS_Id__c = thisProject.GICS_Id__c;
                    thisAccount.GICS_Name__c = thisProject.GICS_Name__c;
                    updateAccounts.add(thisAccount);
                    //}
                }
            }
        }

        if (updateAccounts.size() > 0)
            update updateAccounts;
    }
    public static void updateCompanyGICS(List<CT_PE__Project__c> newList) {
        List<Account> updateAccounts = new List<Account>();
        for (CT_PE__Project__c thisProject : newList) {
            if (thisProject.GICS_Id__c != null) {
                Account thisAccount = new Account();
                thisAccount.ID = thisProject.CT_PE__Account__c;
                thisAccount.GICS_Id__c = thisProject.GICS_Id__c;
                thisAccount.GICS_Name__c = thisProject.GICS_Name__c;
                updateAccounts.add(thisAccount);
            }
        }
        if (updateAccounts.size() > 0)
            update updateAccounts;
    }

    /*public void updateRequestDealCodeProperties(Map<Id, CT_PE__Project__c> mapOld, List<CT_PE__Project__c> lstDeals) {
        for (CT_PE__Project__c deal : lstDeals) {
            // Some change on request deal code
            if (((mapOld == null || mapOld.get(deal.Id) == null) && String.isNotBlank(deal.Deal_Code_Approver__c)) || (mapOld != null && mapOld.get(deal.Id) != null && mapOld.get(deal.Id).Deal_Code_Approver__c != deal.Deal_Code_Approver__c)) {
                // Set deal code request
                deal.Create_new_code_or_revive_old__c = true;
                deal.Deal_Code_Requestor__c = deal.LastModifiedById;
            }
        }
    }*/

    public void rollupTeamMemberFields(List<CT_PE__Project__c> lstDeals) {
        List<Id> lstDealIds = new List<Id>();
        for (CT_PE__Project__c deal : lstDeals) {
            lstDealIds.add(deal.Id);
        }

        Map<Id, List<String>> mapProject_TeamMember = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_AnalysisAssociates = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_Associate = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_AssociateInitials = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_CoreTeam = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_DealTeamCode = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_DealTeamOffices = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamEmails = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamInfra = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamInitials = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamInitialsJapan = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamInitialsEUR = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamLead = new Map<Id, List<String>>();
        Map<Id, List<String>> mapProject_TeamTerritoryREE = new Map<Id, List<String>>();

        // Count
        Map<Id, Integer> mapDeal_AmericasOfficeCount = new Map<Id, Integer>();
        Map<Id, Integer> mapDeal_AsiaOfficeCount = new Map<Id, Integer>();
        Map<Id, Integer> mapDeal_EuropeOfficeCount = new Map<Id, Integer>();
        for (CT_PE__Project_Team_Member__c dealTeamMember : [
            SELECT
                Id,
                CT_PE__Project__c,
                CT_PE__Team_Member__r.Name,
                Member_Last_Name__c,
                CT_PE__Team_Member__r.Initials__c,
                CT_PE__Team_Member__r.Email,
                CT_PE__Team_Member__r.Status_Workday__c,
                Initials_Japan__c,
                Initials_Europe__c,
                Initials__c,
                Is_Infra__c,
                Team_Code__c,
                Office_Name__c,
                CT_PE__Team_Member_Title__c,
                Is_Core__c,
                Team_Lead__c,
                Americas_Office__c,
                Asia_Office__c,
                Europe_Office__c,
                Territory_REE__c
            FROM CT_PE__Project_Team_Member__c
            WHERE CT_PE__Project__c IN :lstDealIds AND CT_PE__Team_Member__r.Status_Workday__c != 'Terminated'
            ORDER BY Report_Sort__c
        ]) {
            mapProject_TeamMember = addRollupString(
                mapProject_TeamMember,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Name,
                true
            );
            mapProject_AnalysisAssociates = addRollupString(
                mapProject_AnalysisAssociates,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Name,
                dealTeamMember.CT_PE__Team_Member_Title__c == 'Associate' ||
                dealTeamMember.CT_PE__Team_Member_Title__c == 'Analyst'
            );
            mapProject_Associate = addRollupString(
                mapProject_Associate,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Member_Last_Name__c,
                dealTeamMember.CT_PE__Team_Member_Title__c == 'Associate'
            );
            mapProject_AssociateInitials = addRollupString(
                mapProject_AssociateInitials,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Initials__c,
                dealTeamMember.CT_PE__Team_Member_Title__c == 'Associate'
            );
            mapProject_CoreTeam = addRollupString(
                mapProject_CoreTeam,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Initials__c,
                dealTeamMember.Is_Core__c == 'Yes'
            );
            mapProject_DealTeamCode = addRollupString(
                mapProject_DealTeamCode,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Team_Code__c,
                true
            );
            mapProject_DealTeamOffices = addRollupString(
                mapProject_DealTeamOffices,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Office_Name__c,
                true
            );
            mapProject_TeamEmails = addRollupString(
                mapProject_TeamEmails,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Email,
                dealTeamMember.CT_PE__Team_Member__r.Status_Workday__c != 'Terminated'
            );
            mapProject_TeamInfra = addRollupString(
                mapProject_TeamInfra,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Initials__c,
                dealTeamMember.Is_Infra__c == 'Yes'
            );
            mapProject_TeamInitials = addRollupString(
                mapProject_TeamInitials,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.CT_PE__Team_Member__r.Initials__c,
                true
            );
            mapProject_TeamInitialsJapan = addRollupString(
                mapProject_TeamInitialsJapan,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Initials_Japan__c,
                true
            );
            mapProject_TeamInitialsEUR = addRollupString(
                mapProject_TeamInitialsEUR,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Initials_Europe__c,
                true
            );
            mapProject_TeamLead = addRollupString(
                mapProject_TeamLead,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Initials__c,
                dealTeamMember.Team_Lead__c
            );
            mapProject_TeamTerritoryREE = addRollupString(
                mapProject_TeamTerritoryREE,
                dealTeamMember.CT_PE__Project__c,
                dealTeamMember.Territory_REE__c,
                true
            );

            //Count
            if (dealTeamMember.Americas_Office__c == 'Yes') {
                if (mapDeal_AmericasOfficeCount.get(dealTeamMember.CT_PE__Project__c) != null) {
                    mapDeal_AmericasOfficeCount.put(dealTeamMember.CT_PE__Project__c, mapDeal_AmericasOfficeCount.get(dealTeamMember.CT_PE__Project__c)+1);
                } else {
                    mapDeal_AmericasOfficeCount.put(dealTeamMember.CT_PE__Project__c, 1);
                }
            }
            if (dealTeamMember.Asia_Office__c == 'Yes') {
                if (mapDeal_AsiaOfficeCount.get(dealTeamMember.CT_PE__Project__c) != null) {
                    mapDeal_AsiaOfficeCount.put(dealTeamMember.CT_PE__Project__c, mapDeal_AsiaOfficeCount.get(dealTeamMember.CT_PE__Project__c)+1);
                } else {
                    mapDeal_AsiaOfficeCount.put(dealTeamMember.CT_PE__Project__c, 1);
                }
            }
            if (dealTeamMember.Europe_Office__c == 'Yes') {
                if (mapDeal_EuropeOfficeCount.get(dealTeamMember.CT_PE__Project__c) != null) {
                    mapDeal_EuropeOfficeCount.put(dealTeamMember.CT_PE__Project__c, mapDeal_EuropeOfficeCount.get(dealTeamMember.CT_PE__Project__c)+1);
                } else {
                    mapDeal_EuropeOfficeCount.put(dealTeamMember.CT_PE__Project__c, 1);
                }
            }
        }

        for (CT_PE__Project__c deal : lstDeals) {
            deal.CT_PE__Related_Team_Members__c = setRollupString(mapProject_TeamMember.get(deal.Id));
            deal.Deal_Team_Analysts_Associates__c = setRollupString(mapProject_AnalysisAssociates.get(deal.Id));
            deal.Associate_s__c = setRollupString(mapProject_Associate.get(deal.Id));
            deal.Associates_Initials__c = setRollupString(mapProject_AssociateInitials.get(deal.Id));
            deal.Core_Team__c = setRollupString(mapProject_CoreTeam.get(deal.Id));
            deal.Deal_Team_Industry_Codes__c = setRollupString(mapProject_DealTeamCode.get(deal.Id), '|');
            deal.Deal_Offices__c = setRollupString(mapProject_DealTeamOffices.get(deal.Id));
            deal.Deal_Team_Emails__c = setRollupString(mapProject_TeamEmails.get(deal.Id), ',');
            deal.Deal_Team_Infra__c = setRollupString(mapProject_TeamInfra.get(deal.Id), '/');
            deal.Deal_Team_Initials__c = setRollupString(mapProject_TeamInitials.get(deal.Id), '/');
            deal.Deal_Team_Japan__c = setRollupString(mapProject_TeamInitialsJapan.get(deal.Id), '/');
            deal.Initials_Europe__c = setRollupString(mapProject_TeamInitialsEUR.get(deal.Id), '/');
            deal.Deal_Team_Lead__c = setRollupString(mapProject_TeamLead.get(deal.Id));
            deal.Deal_Team_Member_Territories_Ree__c = setRollupString(mapProject_TeamTerritoryREE.get(deal.Id));

            deal.Americas_Office_Count__c = mapDeal_AmericasOfficeCount.get(deal.Id);
            deal.Asia_Office_Count__c = mapDeal_AsiaOfficeCount.get(deal.Id);
            deal.Europe_Office_Count__c = mapDeal_EuropeOfficeCount.get(deal.Id);
        }
    }

    private Map<Id, List<String>> addRollupString(Map<Id, List<String>> rollupMap, Id i, String s, Boolean b) {
        if (b) {
            if (rollupMap.get(i) == null) {
                rollupMap.put(i, new List<String>());
            }
            Set<String> uniqueSet = new Set<String>();
            uniqueSet.addAll(rollupMap.get(i));
            if (String.isNotBlank(s) && uniqueSet.add(s)) {
                rollupMap.get(i).add(s.trim());
            }
        }
        return rollupMap;
    }

    private String setRollupString(List<String> lstRollups) {
        return setRollupString(lstRollups, ', ');
    }

    private String setRollupString(List<String> lstRollups, String delimiter) {
        if (lstRollups == null)
            return null;
        return String.join(lstRollups, delimiter);
    }

    public void handleUpdateCuratedStatus(
        List<CT_PE__Project__c> lstDeal,
        Map<Id, CT_PE__Project__c> mapOld,
        boolean updatedFromAccount
    ) {
        Id idDealRecTypeEurope = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName()
            .get(Constants.DEAL_RECORD_TYPE_NAME_EURPORE)
            .getRecordTypeId();
        Set<String> setDealCuratedStatusFilter = new Set<String>{ null, Constants.DEAL_CURATED_STATUS_REMOVED };
        Set<String> setDealStageFilter = new Set<String>{
            Constants.DEAL_STAGE_EARLY_DILIGENCE,
            Constants.DEAL_STAGE_FIRST_ROUND_BIDS,
            Constants.DEAL_STAGE_BINDING_BIDS,
            Constants.DEAL_STAGE_COMPLETED
        };
        Map<Id, CT_PE__Project__c> mapDealForDealTeamContactUpdate = new Map<Id, CT_PE__Project__c>();
        List<CT_PE__Project__c> lstDealsThatNeedContacts = new List<CT_PE__Project__c>();
        for (CT_PE__Project__c objDeal : lstDeal) {
            CT_PE__Project__c objOldDeal = mapOld?.get(objDeal.Id);
            if (
                objDeal.CT_PE__Account__c != null &&
                objDeal.RecordTypeId == idDealRecTypeEurope &&
                setDealStageFilter.contains(objDeal.Deal_Stage__c)
            ) {
                system.debug('objDeal.Company_Interest_Level__c: ' + objDeal.Company_Interest_Level__c);
                system.debug('updatedFromAccount: ' + updatedFromAccount);
                system.debug('objDeal.Id: ' + objDeal.Id);
                if (
                    objDeal.Company_Interest_Level__c == Constants.COMPANY_INTEREST_LEVEL_HIGH_PRIORITY_NEAR_TERM &&
                    setDealCuratedStatusFilter.contains(objDeal.CS__c) &&
                    (objOldDeal == null || updatedFromAccount)
                ) {
                    //objDeal.RecordTypeId != objOldDeal.RecordTypeId || objDeal.Deal_Stage__c!=objOldDeal.Deal_Stage__c || updatedFromAccount)) {
                    objDeal.CS__c = Constants.DEAL_CURATED_STATUS_INCLUDE;
                    if (objDeal.Id != null) {
                        mapDealForDealTeamContactUpdate.put(objDeal.Id, objDeal);
                    }
                    lstDealsThatNeedContacts.add(objDeal);
                } else if (
                    objDeal.Company_Interest_Level__c != Constants.COMPANY_INTEREST_LEVEL_HIGH_PRIORITY_NEAR_TERM &&
                    (updatedFromAccount || objDeal.Id == null)
                ) {
                    if (objDeal.CS__c == Constants.DEAL_CURATED_STATUS_INCLUDE)
                        objDeal.CS__c = null;
                }
            }
        }
        if (!mapDealForDealTeamContactUpdate.isEmpty()) {
            for (
                CT_PE__Project__c objDeal : [
                    SELECT
                        Id,
                        // Senior-most Deal Team Member for Deal
                        (
                            SELECT CT_PE__Team_Member__c
                            FROM CT_PE__Project_Team_Members__r
                            WHERE CT_PE__Team_Member__r.Current_Employee__c = TRUE
                            ORDER BY Report_Sort__c
                            LIMIT 1
                        )
                    FROM CT_PE__Project__c
                    WHERE Id IN :mapDealForDealTeamContactUpdate.keySet()
                ]
            ) {
                if (!objDeal.CT_PE__Project_Team_Members__r.isEmpty()) {
                    mapDealForDealTeamContactUpdate.get(objDeal.Id).DC__c = objDeal.CT_PE__Project_Team_Members__r[0]
                        .CT_PE__Team_Member__c;
                }
            }
        }
        updateDCToPlaceholderContact(lstDealsThatNeedContacts);
        system.debug('lstDeal: ' + lstDeal);
    }

    public void updateDCToPlaceholderContact(List<CT_PE__Project__c> lstDeals) {
        Map<Id, Id> mapCreatedBy_Contact = new Map<Id, Id>();
        Set<Id> setCreatedByIds = new Set<Id>();
        for (CT_PE__Project__c objDeal : lstDeals) {
            if (objDeal.DC__c == null) {
                if (objDeal.CreatedById == null) {
                    setCreatedByIds.add(UserInfo.getUserId());
                } else {
                    setCreatedByIds.add(objDeal.CreatedById);
                }
            }
        }
        if (!setCreatedByIds.isEmpty()) {
            for (Contact userContact : [
                SELECT Id, CT_PE__Employee_User__c
                FROM Contact
                WHERE CT_PE__Employee_User__c IN :setCreatedByIds
            ]) {
                mapCreatedBy_Contact.put(userContact.CT_PE__Employee_User__c, userContact.Id);
            }
            for (CT_PE__Project__c objDeal : lstDeals) {
                if (objDeal.DC__c == null) {
                    if (objDeal.CreatedById == null) {
                        objDeal.DC__c = mapCreatedBy_Contact.get(UserInfo.getUserId());
                    } else {
                        objDeal.DC__c = mapCreatedBy_Contact.get(objDeal.CreatedById);
                    }
                }
            }
        }
    }

    public void updateGICSNameFromCode(Map<Id, CT_PE__Project__c> oldMap, List<CT_PE__Project__c> lstDeals) {
        Set<String> setGICSIds = new Set<String>();
        List<CT_PE__Project__c> lstUpdatedProjects = new List<CT_PE__Project__c>();
        for (CT_PE__Project__c deal : lstDeals) {
            if (deal.GICS_Id__c == null) {
                deal.GICS_Name__c = null;
            } else {
                if (oldMap == null || oldMap.get(deal.Id) == null || oldMap.get(deal.Id).GICS_Id__c != deal.GICS_Id__c) {
                    setGICSIds.add(deal.GICS_Id__c);
                    lstUpdatedProjects.add(deal);
                }
            }
        }

        if (setGICSIds.size() > 0) {
            Map<String, String> mapGICSId_GICSName = new Map<String, String>();
            for (CT_PE__XN_Option__c gicsOption : [select Id, CT_PE__External_Id__c, Name, CT_PE__Display_Label__c from CT_PE__XN_Option__c where CT_PE__External_Id__c in :setGICSIds]) {
                mapGICSId_GICSName.put(gicsOption.CT_PE__External_Id__c, gicsOption.CT_PE__Display_Label__c);
            }

            system.debug('mapGICSId_GICSName: ' + mapGICSId_GICSName);
            for (CT_PE__Project__c deal : lstUpdatedProjects) {
                system.debug('gicsName: ' + mapGICSId_GICSName.get(deal.GICS_Id__c));
                deal.GICS_Name__c = mapGICSId_GICSName.get(deal.GICS_Id__c);
            }
        }
    }

    public static boolean reEntry = false;
    public void emailAlertRECMarkedClosed(Map<Id, CT_PE__Project__c> oldMap, List<CT_PE__Project__C> lstDeals) {
        system.debug('ReEntry =====' +reEntry);
        if (!reEntry) {
            // Added to prevent multiple Notification Emails from being created on recursion
            // AND(OR(TEXT(Allocation_Account_1__c)=&quot;GA&quot;,TEXT(Allocation_Account_2__c)=&quot;GA&quot;,TEXT(Allocation_Account_3__c)=&quot;GA&quot;), ISPICKVAL( REC_Status__c , &quot;1. Circled / Due Diligence&quot;), NOT(BEGINS(UPPER(CT_PE__Account__r.Name), &quot;ITTEST&quot;)),AND(NOT(ISPICKVAL(IT_REC__c, &quot;Securities – Investment Grade&quot;)),NOT(ISPICKVAL(IT_REC__c, &quot;Securities – SASB (BIG + Non Control)&quot;)),NOT(ISPICKVAL(IT_REC__c, &quot;Securities – SASB (Control / First Loss)&quot;)),NOT(ISPICKVAL(IT_REC__c, &quot;Securities – Conduit BIG / B-Pieces&quot;))), NOT(BEGINS(UPPER(Name), &quot;ITTEST&quot;)) )
            Set<Id> setValidDealIds = new Set<Id>();
            Map<Id, List<String>> mapDealId_Emails = new Map<Id, List<String>>();
            Set<Id> setAccountIds = new Set<Id>();
            for (CT_PE__Project__c deal : lstDeals) {
                setAccountIds.add(deal.CT_PE__Account__c);
            }

            Map<Id, String> mapAccountId_Name = new Map<Id, String>();
            for (Account a : [SELECT Id, Name FROM Account WHERE Id IN :setAccountIds]) {
                mapAccountId_Name.put(a.Id, a.Name);
            }
            for (CT_PE__Project__c deal : lstDeals) {
                system.debug('BEFORE:');
                if (
                    oldMap == null ||
                    oldMap.get(deal.Id) == null ||
                    !validate_emailAlertRECMarkedClosed(oldMap.get(deal.Id), mapAccountId_Name)
                ) {
                    system.debug('AFTER:');
                    if (validate_emailAlertRECMarkedClosed(deal, mapAccountId_Name)) {
                        // Email Alert
                        setValidDealIds.add(deal.Id);
                        mapDealId_Emails.put(deal.Id, new List<String>());
                        mapDealId_Emails.get(deal.Id)
                            .addAll(
                                CT_UI.Common_Type.convertDelimitedStringToTrimmedList(
                                    System.Label.GALoanClosedEmailRecipients,
                                    ';'
                                )
                            );
                    }
                }
            }

            if (setValidDealIds.size() > 0) {
                reEntry = true;
                Map<Id, Id> mapDeal_TargetId = new Map<Id, Id>();
                for (CT_PE__Project_Team_Member__c dealTeamMember : [
                    SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__c, CT_PE__Team_Member__r.Email
                    FROM CT_PE__Project_Team_Member__c
                    WHERE
                        CT_PE__Project__c IN :setValidDealIds
                        AND CT_PE__Team_Member__r.Status_Workday__c != 'Terminated'
                ]) {
                    mapDealId_Emails.get(dealTeamMember.CT_PE__Project__c)
                        .add(dealTeamMember.CT_PE__Team_Member__r.Email);
                    if (mapDeal_TargetId.get(dealTeamMember.CT_PE__Project__c) == null)
                        mapDeal_TargetId.put(dealTeamMember.CT_PE__Project__c, dealTeamMember.CT_PE__Team_Member__c);
                }

                String targetId = [SELECT Id FROM Contact WHERE CT_PE__Employee_User__c = :UserInfo.getUserId()].Id;
                List<CT_PE__Notification_Email__c> notificationEmailsToInsert = new List<CT_PE__Notification_Email__c>();
                for (Id dealId : mapDealId_Emails.keySet()) {
                    CT_PE__Notification_Email__c notificationEmail = new CT_PE__Notification_Email__c();
                    notificationEmail.CT_PE__What_Id__c = dealId;
                    notificationEmail.CT_PE__To_Addresses__c = String.join(mapDealId_Emails.get(dealId), ';');
                    notificationEmail.CT_PE__Template_Unique_Name__c = 'GA_New_Loan_Closed_Notification';
                    notificationEmail.CT_PE__Delivery_Status__c = 'Pending';

                    if (mapDeal_TargetId.get(dealId) == null) {
                        notificationEmail.CT_PE__Target_Id__c = targetId;
                    } else {
                        notificationEmail.CT_PE__Target_Id__c = mapDeal_TargetId.get(dealId);
                    }

                    notificationEmailsToInsert.add(notificationEmail);
                }

                insert notificationEmailsToInsert;
            }
        }
    }

    public static boolean reEntry2 = false;
    /*public void emailAlertRECMarkedCircled(Map<Id, CT_PE__Project__c> oldMap, List<CT_PE__Project__C> lstDeals) {
        if (!reEntry2) {
            List<CT_PE__Project__c> lstValidDeals = new List<CT_PE__Project__c>();
            Set<Id> setAccountIds = new Set<Id>();
            for (CT_PE__Project__c deal : lstDeals) {
                setAccountIds.add(deal.CT_PE__Account__c);
            }

            Map<Id, String> mapAccountId_Name = new Map<Id, String>();
            for (Account a : [SELECT Id, Name FROM Account WHERE Id IN :setAccountIds]) {
                mapAccountId_Name.put(a.Id, a.Name);
            }
            for (CT_PE__Project__c deal : lstDeals) {
                system.debug('BEFORE:');
                if (oldMap == null || oldMap.get(deal.Id) == null || !validate_emailAlertRECMarkedCircled(oldMap.get(deal.Id), mapAccountId_Name)) {
                    system.debug('AFTER:');
                    if (validate_emailAlertRECMarkedCircled(deal, mapAccountId_Name)) {
                        // Email Alert
                        lstValidDeals.add(deal);
                    }
                }
            }

            if (lstValidDeals.size() > 0) {
                reEntry2 = true;
                List<Deal_Trigger_Handler.DealEmail> lstDealEmails = new List<Deal_Trigger_Handler.DealEmail>();
                List<String> lstAdditionalEmails = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.GALoanCircledEmailRecipients,';');
                for (CT_PE__Project__c deal : lstValidDeals) {
                    lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(deal.Id, 'GA New Term Sheet Executed Loan Terms - ' + deal.Name, 'GA_New_Loan_Notification', deal.Id, lstAdditionalEmails));
                }
                insert Deal_Trigger_Handler.createNotificationEmailsFromDeals(lstDealEmails);
            }
        }
    }*/

    // POL-141
    public void emailAlertRECMarkedCircled(Map<Id, CT_PE__Project__c> oldMap, List<CT_PE__Project__C> lstDeals) {
        if (!reEntry2) {
            Id directLendingRecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName().get(RECORDTYPE_DIRECTLENDING).getRecordTypeId();
            if (directLendingRecordTypeId == null) {
                system.debug(RECORDTYPE_DIRECTLENDING + ' record type not found.');
                return;
            }
            Set<Id> setAccountIds = new Set<Id>();
            for (CT_PE__Project__c deal : lstDeals) {
                if (deal.RecordTypeId == directLendingRecordTypeId) {
                setAccountIds.add(deal.CT_PE__Account__c);
            }
            }

            Map<Id, String> mapAccountId_Name = new Map<Id, String>();
            for (Account a : [SELECT Id, Name FROM Account WHERE Id IN :setAccountIds]) {
                mapAccountId_Name.put(a.Id, a.Name);
            }

            Set<String> setITREC = new Set<String>{
                    'Securities – Investment Grade',
                    'Securities – SASB (BIG + Non Control)',
                    'Securities – SASB (Control / First Loss)',
                    'Securities – Conduit BIG / B-Pieces'
            };
            List<Deal_Trigger_Handler.DealEmail> lstDealEmails = new List<Deal_Trigger_Handler.DealEmail>();
            List<String> lstGAEmails = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.GALoanCircledEmailRecipients,';');
            List<String> lstNonGAEmails = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.KKRLoanCircledEmailRecipients,';');
            for (CT_PE__Project__c deal : lstDeals) {
                if (deal.RecordTypeId == directLendingRecordTypeId) {
                    if (validate_emailAlertRECMarkedCircled(deal, mapAccountId_Name, setITREC) &&
                            !validate_emailAlertRECMarkedCircled(oldMap.get(deal.Id), mapAccountId_Name, setITREC)) {
                        if (validateIsGA(deal)) {
                            lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(deal.Id, 'GA New Term Sheet Executed Loan Terms - ' + deal.Name, 'GA_New_Loan_Notification', deal.Id, lstGAEmails));
                        } else if (!validateIsGA(deal)) {
                            lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(deal.Id, 'New Term Sheet Executed Loan Terms - ' + deal.Name, 'REC_New_Loan_Notification', deal.Id, lstNonGAEmails));
                        }
                    }
                }
            }

            if (!lstDealEmails.isEmpty()) {
                reEntry2 = true;
                insert Deal_Trigger_Handler.createNotificationEmailsFromDeals(lstDealEmails);
            }
        }
    }

    private boolean validateIsGA(CT_PE__Project__c deal) {
        if (
            deal.Allocation_Account_1__c == 'GA' ||
            deal.Allocation_Account_2__c == 'GA' ||
            deal.Allocation_Account_3__c == 'GA'
        ) {
            return true;
        }
        return false;
    }



    private boolean validate_emailAlertRECMarkedCircled(CT_PE__Project__c deal, Map<Id, String> mapAccountId_Name, Set<String> setITREC) {
        Boolean returnValue = false;
        if (deal.REC_Status__c == '1. Circled / Due Diligence' &&
            (
                deal.Europe_Office_Count__c == 0 ||
                deal.Europe_Office_Count__c == null
            ) &&
            (
                deal.CT_PE__Account__c == null ||
                !mapAccountId_Name.get(deal.CT_PE__Account__c).toLowerCase().startsWith('ittest')
            ) &&
            !deal.Name.toLowerCase().startsWith('ittest') &&
            !setITREC.contains(deal.IT_REC__c)
        ) {
            returnValue = true;
        }
        return returnValue;
    }

    public static List<CT_PE__Notification_Email__c> createNotificationEmailsFromDeals(List<DealEmail> lstDealEmails) {
        Set<Id> setDealIds = new Set<Id>();
        Set<String> setTargetEmails = new Set<String>();
        for (DealEmail dealEmail : lstDealEmails) {
            setDealIds.add(dealEmail.dealId);
            setTargetEmails.addAll(dealEmail.additionalEmails);

        }

        Map<Id, List<String>> mapDeal_TeamMemberEmails = new Map<Id, List<String>>();
        for (CT_PE__Project_Team_Member__c dealTeamMember : [select Id, CT_PE__Project__c, CT_PE__Team_Member__c, CT_PE__Team_Member__r.Email from CT_PE__Project_Team_Member__c where CT_PE__Project__c in :setDealIds and CT_PE__Team_Member__r.Status_Workday__c != 'Terminated' ORDER BY CT_PE__Team_Member__r.Title_Sort__c ASC]) {
            if (dealTeamMember.CT_PE__Team_Member__c != null && dealTeamMember.CT_PE__Team_Member__r.Email != null && !dealTeamMember.CT_PE__Team_Member__r.Email.endsWith('invalid')) {
                setTargetEmails.add(dealTeamMember.CT_PE__Team_Member__r.Email);
                if (mapDeal_TeamMemberEmails.get(dealTeamMember.CT_PE__Project__c) == null) {
                    mapDeal_TeamMemberEmails.put(dealTeamMember.CT_PE__Project__c, new List<String>());
                }
                mapDeal_TeamMemberEmails.get(dealTeamMember.CT_PE__Project__c).add(dealTeamMember.CT_PE__Team_Member__r.Email);
            }
        }

        Map<String, Id> mapEmail_Target = new Map<String, Id>();
        for (Contact c : [select Id, Email from Contact where Email in :setTargetEmails]) {
            mapEmail_Target.put(c.Email, c.Id);
        }

        List<CT_PE__Notification_Email__c> lstNotificationEmailsToInsert = new List<CT_PE__Notification_Email__c>();
        for (DealEmail dealEmail : lstDealEmails) {
            if (mapDeal_TeamMemberEmails.get(dealEmail.dealId) != null) {
                CT_PE__Notification_Email__c notificationEmail = new CT_PE__Notification_Email__c(
                        CT_PE__What_Id__c = dealEmail.whatId,
                        CT_PE__Subject__c = dealEmail.subject,
                        CT_PE__Template_Unique_Name__c = dealEmail.templateName,
                        CT_PE__Delivery_Status__c = 'Pending'
                );


                String targetId;
                Set<String> setEmails = new Set<String>();
                List<String> lstEmails = new List<String>();

                if (dealEmail.additionalEmails != null && dealEmail.additionalEmails.size() > 0) {
                    for (String sEmail : dealEmail.additionalEmails) {
                        if (setEmails.add(sEmail)) {
                            if (targetId == null && mapEmail_Target.get(sEmail) != null) {
                                targetId = mapEmail_Target.get(sEmail);
                            } else {
                                lstEmails.add(sEmail);
                            }
                        }
                    }
                }

                if (mapDeal_TeamMemberEmails.get(dealEmail.dealId) != null) {
                    for (String sEmail : mapDeal_TeamMemberEmails.get(dealEmail.dealId)) {
                        if (setEmails.add(sEmail)) {
                            if (targetId == null && mapEmail_Target.get(sEmail) != null) {
                                targetId = mapEmail_Target.get(sEmail);
                            } else {
                                lstEmails.add(sEmail);
                            }
                        }
                    }
                }

                notificationEmail.CT_PE__To_Addresses__c = String.join(lstEmails, ';');


                notificationEmail.CT_PE__Target_Id__c = targetId;
                lstNotificationEmailsToInsert.add(notificationEmail);
            }
        }

        return lstNotificationEmailsToInsert;
    }

    public class DealEmail {
        public Id dealId;
        public String subject;
        public String templateName;
        public Id whatId;
        public List<String> additionalEmails;

        public DealEmail(Id d, String s, String t, Id w) {
            dealId = d;
            subject = s;
            templateName = t;
            whatId = w;
            additionalEmails = new List<String>();
        }

        public DealEmail(Id d, String s, String t, Id w, List<String> e) {
            dealId = d;
            subject = s;
            templateName = t;
            whatId = w;
            additionalEmails = e;
        }
    }

    private boolean validate_emailAlertRECMarkedClosed(CT_PE__Project__c deal, Map<Id, String> mapAccountId_Name) {
        system.debug('deal.REC_Status__c: ' + deal.REC_Status__c);
        system.debug('deal.IT_REC__c: ' + deal.IT_REC__c);
        system.debug('deal.CT_PE__Account__c: ' + deal.CT_PE__Account__c);
        system.debug('deal.CT_PE__Account__r.Name: ' + deal.CT_PE__Account__r.Name);
        system.debug('deal.Name: ' + deal.Name);
        Boolean returnValue = false;
        Set<String> setITREC = new Set<String>{
            'Securities – Investment Grade',
            'Securities – SASB (BIG + Non Control)',
            'Securities – SASB (Control / First Loss)',
            'Securities – Conduit BIG / B-Pieces'
        };
        if (
            deal.REC_Status__c == '7. Portfolio' && (deal.Europe_Office_Count__c == 0 || deal.Europe_Office_Count__c == null) &&
            (deal.CT_PE__Account__c == null ||
            !mapAccountId_Name.get(deal.CT_PE__Account__c).toLowerCase().startsWith('ittest')) &&
            !deal.Name.toLowerCase().startsWith('ittest') &&
            !setITREC.contains(deal.IT_REC__c)
        ) {
            system.debug('Deal: ' + deal.Name + ', Status: ' + deal.REC_Status__c + 'Account: ' + deal.CT_PE__Account__c);
            returnValue = true;
        }
        return returnValue;
    }

    /*private boolean validate_emailAlertRECMarkedCircled(CT_PE__Project__c deal, Map<Id, String> mapAccountId_Name) {
        system.debug('deal.Allocation_Account_1__c: ' + deal.Allocation_Account_1__c);
        system.debug('deal.Allocation_Account_2__c: ' + deal.Allocation_Account_2__c);
        system.debug('deal.Allocation_Account_3__c: ' + deal.Allocation_Account_3__c);
        system.debug('deal.REC_Status__c: ' + deal.REC_Status__c);
        system.debug('deal.IT_REC__c: ' + deal.IT_REC__c);
        system.debug('deal.CT_PE__Account__c: ' + deal.CT_PE__Account__c);
        if (deal.CT_PE__Account__c != null) {
            system.debug('deal.CT_PE__Account__r.Name: ' + mapAccountId_Name.get(deal.CT_PE__Account__c));
        }
        system.debug('deal.Name: ' + deal.Name);
        Boolean returnValue = false;
        Set<String> setITREC = new Set<String>{
                'Securities – Investment Grade',
                'Securities – SASB (BIG + Non Control)',
                'Securities – SASB (Control / First Loss)',
                'Securities – Conduit BIG / B-Pieces'
        };
        if (
                (deal.Allocation_Account_1__c == 'GA' ||
                deal.Allocation_Account_2__c == 'GA' ||
                deal.Allocation_Account_3__c == 'GA') &&
                deal.REC_Status__c == '1. Circled / Due Diligence' && (deal.Europe_Office_Count__c == 0 || deal.Europe_Office_Count__c == null) &&
                (deal.CT_PE__Account__c == null ||
                        !mapAccountId_Name.get(deal.CT_PE__Account__c).toLowerCase().startsWith('ittest')) &&
                !deal.Name.toLowerCase().startsWith('ittest') &&
                !setITREC.contains(deal.IT_REC__c)
            ) {
            returnValue = true;
        }
        return returnValue;
    }*/
}