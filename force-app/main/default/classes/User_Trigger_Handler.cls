public without sharing class User_Trigger_Handler {
    private static EntitlementMapping_Helper emHelper;
    private static List<GroupMember> insertGroupMembers;
    private static List<GroupMember> deleteGroupMembers;
    private Set<String> setAuditFieldExclusion = new Set<String>{'lastmodifiedby', 'lastmodifieddate', 'systemmodstamp'};

    @future
    public static void generateGroupMembers_Async(String userIdsString) {
        List<String> userIds = userIdsString.split(';');
        System.debug('User Ids (From UPGE): ' + userIds);
        List<User> userList = [
                SELECT Id, FirstName, LastName, Primary_Team_Code__c, Primary_Team__c, Is_PE__c,
                        Additional_Team_1__c, Additional_Team_1_Code__c, Additional_Team_2__c, Additional_Team_2_Code__c,
                        Additional_Team_3__c, Additional_Team_3_Code__c, Superuser__c, User_Visibility__c,
                        Title, KKR_Entity__c, Office_Region__c
                FROM User WHERE Id IN :userIds
        ];
        generateGroupMembers(userList);
    }

    public void updateUserGroupMembers(List<User> newList) {
        List<User> userList = new List<User>();
        for (User u : newList) {
            if (u.Regenerate_Entitlement_Membership__c) userList.add(u);
        }
        generateGroupMembers(userList);
    }

    public void createUserAudit(Map<Id, User> mapOld, List<User> lstUsers) {
        Map<String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get('User').getDescribe().fields.getMap();
        Set<String> lstFields = fieldMap.keySet();

        List<Id> lstIds = new List<Id>();
        List<String> lstOldValues = new List<String>();
        List<String> lstNewValues = new List<String>();
        List<String> lstFieldEvents = new List<String>();
        List<DateTime> lstEditDate = new List<DateTime>();
        List<Id> lstEditedBy = new List<Id>();

        for (User u : lstUsers) {
            for (String sField : lstFields) {
                if (!setAuditFieldExclusion.contains(sField.toLowerCase()) && mapOld.get(u.Id).get(sField) != u.get(sField)) {
                    lstIds.add(u.Id);
                    lstOldValues.add(String.valueOf(mapOld.get(u.Id).get(sField)));
                    lstNewValues.add(String.valueOf(u.get(sField)));
                    lstFieldEvents.add(fieldMap.get(sField).getDescribe().getLabel());
                    lstEditDate.add(System.now());
                    lstEditedBy.add(UserInfo.getUserId());
                }
            }
        }

        if(!System.isBatch()){
            createUserAudit(lstIds, lstOldValues, lstNewValues, lstFieldEvents, lstEditDate, lstEditedBy);
        }
    }

    @future
    public static void createUserAudit(List<Id> lstIds, List<String> lstOldValues, List<String> lstNewValues, List<String> lstFieldEvents, List<DateTime> lstEditDate, List<Id> lstEditedBy) {
        List<User_History__c> lstUserAuditsToInsert = new List<User_History__c>();
        for (Integer i=0; i<lstIds.size(); i++) {
            lstUserAuditsToInsert.add(new User_History__c(User__c=lstIds.get(i), Old_Value__c=lstOldValues.get(i), New_Value__c=lstNewValues.get(i), Field_Event__c=lstFieldEvents.get(i), Edit_Date__c=lstEditDate.get(i), Edited_By__c=lstEditedBy.get(i)));
        }

        insert lstUserAuditsToInsert;
    }

    public static void generateGroupMembers(List<User> userList) {
        if (userList == null || userList.isEmpty()) return;

        emHelper = new EntitlementMapping_Helper();
        emHelper.setGroupExceptionMap(userList);

        insertGroupMembers = new List<GroupMember>();
        deleteGroupMembers = new List<GroupMember>();
        assignPublicGroup_UserGrouping(userList);

        Map<Id,List<Entitlement_Group_Mapping__c>> expectedMapping = new Map<Id,List<Entitlement_Group_Mapping__c>>();
        for (User u : userList) {
            System.debug('---------- User: ' + u.FirstName + ' ' + u.LastName);
            System.debug('No_UEM_Access__c: ' + u.No_UEM_Access__c);

            if (u.Primary_Team_Code__c == '990') u.Primary_Team__c = 'Legal / Compliance';
            else if (u.Additional_Team_1_Code__c == '990') u.Additional_Team_1__c = 'Legal / Compliance';
            else if (u.Additional_Team_2_Code__c == '990') u.Additional_Team_2__c = 'Legal / Compliance';
            else if (u.Additional_Team_3_Code__c == '990') u.Additional_Team_3__c = 'Legal / Compliance';

            if (!u.No_UEM_Access__c) {
                generateKeyListForExpectedMapping(u, u.Primary_Team_Code__c, u.Primary_Team__c, expectedMapping);
                if (String.isNotBlank(u.Additional_Team_1__c) || String.isNotBlank(u.Additional_Team_1_Code__c)) {
                    generateKeyListForExpectedMapping(u, u.Additional_Team_1_Code__c, u.Additional_Team_1__c, expectedMapping);
                }
                if (String.isNotBlank(u.Additional_Team_2__c) || String.isNotBlank(u.Additional_Team_2_Code__c)) {
                    generateKeyListForExpectedMapping(u, u.Additional_Team_2_Code__c, u.Additional_Team_2__c, expectedMapping);
                }
                if (String.isNotBlank(u.Additional_Team_3__c) || String.isNotBlank(u.Additional_Team_3_Code__c)) {
                    generateKeyListForExpectedMapping(u, u.Additional_Team_3_Code__c, u.Additional_Team_3__c, expectedMapping);
                }

                if (u.Superuser__c) {
                    if (expectedMapping.get(u.Id) == null) expectedMapping.put(u.Id, new List<Entitlement_Group_Mapping__c>());
                    expectedMapping.get(u.Id).add(emHelper.getEGM('Superuser'));
                    System.debug('MATCHED Superuser');
                }
                if ('Legal / Compliance'.equalsIgnoreCase(u.Primary_Team__c)
                        || 'Legal / Compliance'.equalsIgnoreCase(u.Additional_Team_1__c)
                        || 'Legal / Compliance'.equalsIgnoreCase(u.Additional_Team_2__c)
                        || 'Legal / Compliance'.equalsIgnoreCase(u.Additional_Team_3__c)
                        || u.Primary_Team_Code__c == '990'
                        || u.Additional_Team_1_Code__c == '990'
                        || u.Additional_Team_2_Code__c == '990'
                        || u.Additional_Team_3_Code__c == '990') {
                    if (expectedMapping.get(u.Id) == null) expectedMapping.put(u.Id, new List<Entitlement_Group_Mapping__c>());
                    expectedMapping.get(u.Id).add(emHelper.getEGM('Flags_Legal_Compliance'));
                    System.debug('MATCHED Legal / Compliance');
                }
            }

            generateExpectedMapping_UPGE(u, expectedMapping);
        }

        insertNewGroupMembers(userList, expectedMapping);
    }

    private static void generateKeyListForExpectedMapping(User u, String teamCode, String teamName, Map<Id,List<Entitlement_Group_Mapping__c>> expectedMapping) {
        List<String> keyList = new List<String>();
        keyList.add(String.isBlank(u.User_Visibility__c) ? 'All' : u.User_Visibility__c);
        keyList.add(String.isBlank(u.Title) ? 'All' : u.Title);
        keyList.add(String.isBlank(u.KKR_Entity__c) ? 'All' : u.KKR_Entity__c);

        Team__c tempTeam = emHelper.getTeam(String.valueOf(teamCode));
        if (tempTeam == null || !tempTeam.Is_PE__c) {
            keyList.add(String.isBlank(teamName) ? 'All' : teamName); //KKR Team
            if (u.Is_PE__c) {
                keyList.add('true'); //User.Is_PE__c = true
            } else {
                keyList.add('All'); //User.Is_PE__c = false
            }
        } else {
            u.Is_PE__c = true;
            keyList.add('All'); //KKR Team
            keyList.add('true'); //Is PE
        }
        keyList.add(String.isBlank(u.Office_Region__c) ? 'All' : u.Office_Region__c);

        System.debug('Key List: ' + keyList);
        for (User_Entitlement_Mapping__c uem : emHelper.getUEMSet(keyList)) {
            System.debug('MATCHED UEM: ' + uem.Source__c + ' - ' + uem.Id);
            generateExpectedMapping(u, teamCode, uem, expectedMapping);
        }
    }

    private static void generateExpectedMapping(User u, String teamCode, User_Entitlement_Mapping__c uem, Map<Id,List<Entitlement_Group_Mapping__c>> expectedMapping) {
        Set<String> keySet = new Set<String>();
        if (uem.Portfolio_Regional_My_Teams__c) {
            keySet.add('Deal_Portfolio_' + u.Office_Region__c + '_' + teamCode);
        }
        if (uem.Portfolio_Regional_All_Teams__c) {
            keySet.add('Deal_Portfolio_' + u.Office_Region__c + '_All');
        }
        if (uem.Portfolio_Global_My_Teams__c) {
            keySet.add('Deal_Portfolio_Global_' + teamCode);
        }
        if (uem.Portfolio_Global_All_Teams__c) {
            keySet.add('Deal_Portfolio_Global_All');
        }
        if (uem.Pipeline_Regional_My_Teams__c) {
            keySet.add('Deal_Pipeline_' + u.Office_Region__c + '_' + teamCode);
        }
        if (uem.Pipeline_Regional_All_Teams__c) {
            keySet.add('Deal_Pipeline_' + u.Office_Region__c + '_All');
        }
        if (uem.Pipeline_Global_My_Teams__c) {
            keySet.add('Deal_Pipeline_Global_' + teamCode);
        }
        if (uem.Pipeline_Global_All_Teams__c) {
            keySet.add('Deal_Pipeline_Global_All');
        }

        for (String egmName : keySet) {
            Entitlement_Group_Mapping__c egm = emHelper.getEGM(egmName);
            if (egm != null) {
                if (expectedMapping.get(u.Id) == null) expectedMapping.put(u.Id, new List<Entitlement_Group_Mapping__c>());
                expectedMapping.get(u.Id).add(egm);
                System.debug('MATCHED: ' + egm.Name);
            } else {
                System.debug('NOT MATCHED: ' + egmName);
            }
        }
    }

    private static void generateExpectedMapping_UPGE(User u, Map<Id,List<Entitlement_Group_Mapping__c>> expectedMapping) {
        Set<String> keySet = new Set<String>();
        if (emHelper.getGroupExceptionMap().get(u.Id) != null) {
            keySet.addAll(emHelper.getGroupExceptionMap().get(u.Id));
        }

        for (String egmName : keySet) {
            Entitlement_Group_Mapping__c egm = emHelper.getEGM(egmName);
            if (egm != null) {
                if (expectedMapping.get(u.Id) == null) expectedMapping.put(u.Id, new List<Entitlement_Group_Mapping__c>());
                expectedMapping.get(u.Id).add(egm);
                System.debug('MATCHED (UPGE): ' + egm.Name);
            } else {
                System.debug('NOT MATCHED (UPGE): ' + egmName);
            }
        }
    }

    private static void insertNewGroupMembers(List<User> userList, Map<Id,List<Entitlement_Group_Mapping__c>> expectedMapping) {
        List<Group> groupList = [
                SELECT Id, Name, DeveloperName FROM Group
                WHERE DeveloperName LIKE 'Deal_%' OR DeveloperName IN ('Superuser','Flags_Legal_Compliance')
        ];

        Map<Id,Map<Id,GroupMember>> oldGMMap = new Map<Id,Map<Id,GroupMember>>();
        for (GroupMember gm : [
                SELECT Id, GroupId, UserOrGroupId FROM GroupMember
                WHERE GroupId IN :groupList AND UserOrGroupId IN :userList
        ]) {
            if (oldGMMap.get(gm.UserOrGroupId) == null) oldGMMap.put(gm.UserOrGroupId, new Map<Id,GroupMember>());
            oldGMMap.get(gm.UserOrGroupId).put(gm.GroupId, gm);
        }

        Set<Id> userIds = new Set<Id>();
        for (User u : userList) {
            u.Regenerate_Entitlement_Membership__c = false;
            userIds.add(u.Id);
            if (expectedMapping.get(u.Id) == null) continue;

            for (Entitlement_Group_Mapping__c egm : expectedMapping.get(u.Id)) {
                if (egm == null) continue;

                GroupMember gm = new GroupMember(UserOrGroupId = u.Id, GroupId = egm.Public_Group_Id__c);
                if (oldGMMap.get(u.Id) == null) {
                    insertGroupMembers.add(gm);
                } else {
                    if (oldGMMap.get(u.Id).get(egm.Public_Group_Id__c) == null) {
                        insertGroupMembers.add(gm);
                    } else {
                        oldGMMap.get(u.Id).remove(egm.Public_Group_Id__c);
                    }
                }
            }
        }

        for (Map<Id,GroupMember> gmMap : oldGMMap.values()) {
            deleteGroupMembers.addAll(gmMap.values());
        }

        Savepoint sp = Database.setSavepoint();
        try {
            CT_UI.Common_Database.secureDelete2(deleteGroupMembers);
            CT_UI.Common_Database.secureInsert2(insertGroupMembers);
        } catch (Exception e) {
            System.debug(e.getMessage());
            Database.rollback(sp);
        }
    }

    private static void assignPublicGroup_UserGrouping(List<User> userList) {
        Map<Id,Set<Id>> expectedGroupMap = new Map<Id,Set<Id>>(); //Key = user Id
        for (User_Grouping__c ug : [SELECT Id, OwnerId, Grouping__r.Public_Group_Id__c FROM User_Grouping__c WHERE OwnerId IN :userList]) {
            if (expectedGroupMap.get(ug.OwnerId) == null) expectedGroupMap.put(ug.OwnerId, new Set<Id>());
            expectedGroupMap.get(ug.OwnerId).add(ug.Grouping__r.Public_Group_Id__c);
        }
        System.debug('Expected UserGrouping Map: ' + expectedGroupMap);

        for (User u : userList) {
            u.Is_PE__c = expectedGroupMap.containsKey(u.Id);
        }

        List<Group> groupingGroups = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName LIKE 'Grouping%'];
        System.debug('Grouping Public Group size: ' + groupingGroups.size());

        for (GroupMember gm : [
                SELECT Id, UserOrGroupId, GroupId FROM GroupMember
                WHERE UserOrGroupId IN :userList AND GroupId IN :groupingGroups
        ]) {
            if (expectedGroupMap.get(gm.UserOrGroupId) != null) {
                if (!expectedGroupMap.get(gm.UserOrGroupId).remove(gm.GroupId)) {
                    deleteGroupMembers.add(gm);
                }
            } else {
                deleteGroupMembers.add(gm);
            }
        }

        for (Id userId : expectedGroupMap.keySet()) {
            for (Id groupId : expectedGroupMap.get(userId)) {
                insertGroupMembers.add(new GroupMember(UserOrGroupId = userId, GroupId = groupId));
            }
        }
    }
}