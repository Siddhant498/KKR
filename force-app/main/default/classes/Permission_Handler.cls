public with sharing class Permission_Handler {
    private static Set<Id> setFiredIds = new Set<Id>();
    private static final string CAPITAL_CALLS_DISTRIBUTIONS = 'Capital Calls/Distributions';
    public static final String SUB_STATUS = 'Submitted';
    
 public void updatealerttrue(Map<Id, CT_PE__Permission__c> mapOld, List<CT_PE__Permission__c> lstPermissions) {
 String permissionTypestr = System.Label.Permissions_Alert_true;
List<String> permissionTypestlst = permissionTypestr.split('\\|');
for(CT_PE__Permission__c permission : lstPermissions){
 if(permissionTypestlst.contains(permission.CT_PE__Permission_Type__c) && permission.CT_PE__Status__c =='Active' 
 && (String.isEmpty(permission.CT_PE__Alert_Status__c) || permission.CT_PE__Alert_Status__c != 'Active')){
 
 permission.CT_PE__Alert_Status__c = 'Active';
 
 }
     
	} 
	 
	 }
    public void createPlatformEvents(Map<Id, CT_PE__Permission__c> mapOld, List<CT_PE__Permission__c> lstPermissions) {
        List<String> lstChangedFields = new List<String>{'CT_PE__Status__c', 'CT_PE__Alert_Status__c', 'CT_PE__Fund__c', 'CT_PE_Fund_Vehicle__c',
                'CT_PE__Account__c', 'CT_PE__Account_Vehicle__c', 'CT_PE__Investment__c', 'CT_PE__Contact__c', 'CT_PE__Permission_Type__c'};
        Set<Id> setContactIds = new Set<Id>();
        System.debug('setFiredIds: ' + setFiredIds);
        for (CT_PE__Permission__c permission : lstPermissions) {
            if (!setFiredIds.contains(permission.CT_PE__Contact__c) && permission.CT_PE__Contact__c != null && validatePermission(mapOld, permission, lstChangedFields)) {
                setContactIds.add(permission.CT_PE__Contact__c);
                setFiredIds.add(permission.CT_PE__Contact__c);
            }
        }

        if (!setContactIds.isEmpty()) {
            List<Record_Event__e> lstPermissionPlatformEvents = new List<Record_Event__e>();
            for (Contact c : [select Id, Name, Contact_Id__c from Contact where Id in :setContactIds]) {
                if (String.isNotBlank(c.Contact_Id__c)) {
                    lstPermissionPlatformEvents.add(new Record_Event__e(
                            Event_Type__c = 'update',
                            Object_Name__c = 'Contact',
                            Record_Id__c = c.Contact_Id__c,
                            Record_Name__c = c.Name
                    ));
                }
            }


            System.debug('Creating ' + lstPermissionPlatformEvents.size() + ' Platform Events');
            // Call method to publish events
            List<Database.SaveResult> results = EventBus.publish(lstPermissionPlatformEvents);

            // Inspect publishing result for each event
            for (Database.SaveResult sr : results) {
                if (sr.isSuccess()) {
                    System.debug('Successfully published event.');
                } else {
                    for (Database.Error err : sr.getErrors()) {
                        System.debug('Error returned: ' +
                                err.getStatusCode() +
                                ' - ' +
                                err.getMessage());
                    }
                }
            }
        }
    }

    private Boolean validatePermission(Map<Id, CT_PE__Permission__c> mapOld, CT_PE__Permission__c permission, List<String> lstFields) {
        if (mapOld != null && mapOld.get(permission.Id) != null) {
            for (String sField : lstFields) {
                if (mapOld.get(permission.Id).get(sField) != permission.get(sField)) {
                    System.debug(sField + ' - ' + 'Old: ' + mapOld.get(permission.Id).get(sField) + ', New: ' + permission.get(sField) + ', Contact: ' + permission.CT_PE__Contact__c);
                    return true;
                }
            }
        } else {
            // If Insert
            return true;
        }
        return false;
    }

    //FECS-4432
    //Intent: Investments that are tagged to a different Company than the Company of the Investor that made the Investment, which affects Company Investment totals.
    //Decision: Automation
    //Scenario: When Investor's Company changes, RIO should update Company on the Investor as well as downstream Investments and Permissions
    //Given: Investor exists in RIO linked to 'Company A' (Company <> NULL)
    //When: Investor's Company changes from 'Company A' to 'Company B'
    //Then: Update any Investments related to the Investor (Company field) to 'Company B'
    //AND update any Permissions related to the Investor (Company field) to 'Company B'
    public void updateCompanyOnInvestorCompanyChange(List<CT_PE__Permission__c> lstPermissions) {
        Set<Id> setInvestorIds = new Set<Id>();
        List<CT_PE__Permission__c> lstPermissionsOutOfSync = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c permission : lstPermissions) {
            if (permission.CT_PE__Account_Vehicle__c != null && permission.Permission_Company_Investor_Company__c) { // if Permission Company <> Investor Company
                setInvestorIds.add(permission.CT_PE__Account_Vehicle__c);
                lstPermissionsOutOfSync.add(permission);
            }
        }

        if (setInvestorIds.size() > 0) {
            Map<Id, Id> mapInvestor_Account = new Map<Id, Id>();
            for (CT_PE__Account_Vehicle__c investor : [SELECT Id, CT_PE__Account__c from CT_PE__Account_Vehicle__c where Id in :setInvestorIds]) {
                mapInvestor_Account.put(investor.Id, investor.CT_PE__Account__c);
                
            }

            for (CT_PE__Permission__c permission : lstPermissionsOutOfSync) {
                permission.CT_PE__Account__c = mapInvestor_Account.get(permission.CT_PE__Account_Vehicle__c);
            }
        }
    }

    public void updatePermissionInvestment(List<CT_PE__Permission__c> lstPermissions) {
        Set<Id> setAccountVehicles = new Set<Id>();
        Set<Id> setFundVehicles = new Set<Id>();
        Set<Id> setFundVehiclesWithoutAccount = new Set<Id>();
        List<CT_PE__Permission__c> lstReleventPermissions = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c permission : lstPermissions) {
            if (permission.CT_PE_Fund_Vehicle__c != null) {
                lstReleventPermissions.add(permission);
                if(permission.CT_PE__Account_Vehicle__c != null){
                    setAccountVehicles.add(permission.CT_PE__Account_Vehicle__c);
                    setFundVehicles.add(permission.CT_PE_Fund_Vehicle__c);
                } else {
                    setFundVehiclesWithoutAccount.add(permission.CT_PE_Fund_Vehicle__c);
                }
            }
        }
        system.debug(setAccountVehicles);
        system.debug(setFundVehicles);
        system.debug(setFundVehiclesWithoutAccount);


        Map<String, Id> mapKey_FindAccountId = new Map<String, Id>();
        //Note this is for the  CT Fund Id, KKR Product Id
        Map<String, Id> mapKey_FindFundId = new Map<String, Id>();
        if(!setAccountVehicles.isEmpty() && !setFundVehicles.isEmpty()){
            for (CT_PE__Finaccount__c finAccount:
            [select Id, CT_PE__Account_Vehicle__c, CT_PE__Fund_Vehicle__c, CT_PE__Fund_Vehicle__r.CT_PE__Fund__c, Active_Investor__c
            from CT_PE__Finaccount__c
            where CT_PE__Account_Vehicle__c in :setAccountVehicles
            and CT_PE__Fund_Vehicle__c in :setFundVehicles]) {
                if (finAccount.Active_Investor__c && mapKey_FindAccountId.get(finAccount.CT_PE__Account_Vehicle__c + '_' + finAccount.CT_PE__Fund_Vehicle__c) == null) {
                    mapKey_FindAccountId.put(finAccount.CT_PE__Account_Vehicle__c + '_' + finAccount.CT_PE__Fund_Vehicle__c, finAccount.Id);
                }
                if(!mapKey_FindFundId.containsKey(finAccount.CT_PE__Account_Vehicle__c + '_' + finAccount.CT_PE__Fund_Vehicle__c)){
                    mapKey_FindFundId.put(finAccount.CT_PE__Account_Vehicle__c + '_' + finAccount.CT_PE__Fund_Vehicle__c, finAccount.CT_PE__Fund_Vehicle__r.CT_PE__Fund__c);
                }
            }
        }

        for (CT_PE__Permission__c permission : lstReleventPermissions) {
            if (mapKey_FindAccountId.get(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c) != null) {
                permission.CT_PE__Investment__c = mapKey_FindAccountId.get(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c);
            }
            if(mapKey_FindFundId.containsKey(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c)){
                system.debug('Looking for key:'+permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c);
                permission.CT_PE__Fund__c = mapKey_FindFundId.get(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c);
            } else if(permission.CT_PE_Fund_Vehicle__c != null) {
                setFundVehiclesWithoutAccount.add(permission.CT_PE_Fund_Vehicle__c);
            }
        }

        if(!setFundVehiclesWithoutAccount.isEmpty()) {
            for (CT_PE__Fund_Vehicle__c fv:
            [select Id, CT_PE__Fund__c
            from CT_PE__Fund_Vehicle__c
            where Id in :setFundVehiclesWithoutAccount]) {
                if (!mapKey_FindFundId.containsKey('null_' + fv.ID)) {
                    mapKey_FindFundId.put(fv.Id, fv.CT_PE__Fund__c);
                }
            }
        }

        for (CT_PE__Permission__c permission : lstReleventPermissions) {
            if(mapKey_FindFundId.containsKey(permission.CT_PE_Fund_Vehicle__c)) {
                permission.CT_PE__Fund__c = mapKey_FindFundId.get(permission.CT_PE_Fund_Vehicle__c);
            }
        }
    }

    public static void buildCompositeIds(List<CT_PE__Permission__c> permissions, Map<Id, CT_PE__Permission__c> oldMap, Boolean forceRecalc){
        for(CT_PE__Permission__c permission:permissions){
            CT_PE__Permission__c oldValue = (oldMap != null)?oldMap.get(permission.Id):new CT_PE__Permission__c();
            
            if(oldMap == null || (
                permission.CT_PE__Permission_Type__c != oldValue.CT_PE__Permission_Type__c ||
                permission.CT_PE__Contact__c != oldValue.CT_PE__Contact__c ||
                permission.CT_PE__Account__c != oldValue.CT_PE__Account__c ||
                permission.CT_PE_Fund_Vehicle__c != oldValue.CT_PE_Fund_Vehicle__c ||
                permission.CT_PE__Account_Vehicle__c != oldValue.CT_PE__Account_Vehicle__c ||
                permission.CT_PE__Investment__c != oldValue.CT_PE__Investment__c ||
                permission.LPAC_Membership__c != oldValue.LPAC_Membership__c ||
                permission.Composite_Id__c == null ||
                permission.SFDC_Composite_Id__c == null ||
                forceRecalc
            )){
                system.debug('Permission_Type_External_Id__c: ' + permission.Permission_Type_External_Id__c);
                system.debug('Contact_External_Id__c: ' + permission.Contact_External_Id__c);
                system.debug('Company_External_Id__c: ' + permission.Company_External_Id__c);
                system.debug('Fund_External_Id__c: ' + permission.Fund_External_Id__c);
                system.debug('Investor_External_Id__c: ' + permission.Investor_External_Id__c);
                system.debug('LPAC_Membership__c: ' + permission.LPAC_Membership__c);
                List<String> idComponents = new List<String>{
                        permission.Permission_Type_External_Id__c,
                        permission.Contact_External_Id__c,
                        permission.Company_External_Id__c,
                        permission.Fund_External_Id__c,
                        permission.Investor_External_Id__c,
                        permission.LPAC_Membership__c
                };

                List<String> sfdcIdComponents = new List<String>{
                        permission.CT_PE__Permission_Type__c,
                        permission.CT_PE__Contact__c,
                        permission.CT_PE__Account__c,
                        permission.CT_PE_Fund_Vehicle__c,
                        permission.CT_PE__Account_Vehicle__c,
                        permission.LPAC_Membership__c
                };

                permission.Composite_Id__c = String.join(idComponents,'|');
                permission.SFDC_Composite_Id__c = String.join(sfdcIdComponents,'|');

                system.debug('Permission Id: '+permission.Id);
                system.debug('Permission Composite Id: '+permission.Composite_Id__c);
                system.debug('Permission SFDC Composite Id: '+permission.SFDC_Composite_Id__c);
            }
        }
    }

    public void updateRelatedInvestments(List<CT_PE__Permission__c> lstPermissions) {
        CT_PE__Permission_Type__c capitalCallsPermissionType;
        for (CT_PE__Permission_Type__c permissionType : [select Id from CT_PE__Permission_Type__c where Name=:CAPITAL_CALLS_DISTRIBUTIONS limit 1]) {
            capitalCallsPermissionType = permissionType;
        }
        if (capitalCallsPermissionType != null) {
            Set<String> setIrisIds = new Set<String>();
            Set<String> setFundIds = new Set<String>();
            for (CT_PE__Permission__c permission : lstPermissions) {
                if (permission.CT_PE__Permission_Type__c == capitalCallsPermissionType.Id) {
                    setIrisIds.add(permission.IRIS_Id__c);
                    setFundIds.add(permission.CT_PE_Fund_Vehicle__c);
                }
            }

            List<Id> lstInvestmentIds = new List<Id>();
            for (CT_PE__Finaccount__c investment : [select Id from CT_PE__FinAccount__c where IRIS_Id__c in :setIrisIds and CT_PE__Fund_Vehicle__c in :setFundIds]) {
                lstInvestmentIds.add(investment.Id);
            }
            if (lstInvestmentIds.size() > 0) {
                insert new CT_PE__System_Deferred_Batch_Job__c(
                        CT_PE__Status__c = 'Pending',
                        Id_List__c = String.join(lstInvestmentIds, ';')
                );
            }
        }
    }

    //FECS-4367
    public void cloneGroupContactPermissions(Map<Id, CT_PE__Permission__c> oldMap, List<CT_PE__Permission__c> lstPermissions) {
        Set<Id> setReleventContacts = new Set<Id>();
        Map<Id, List<CT_PE__Permission__c>> mapGroupContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
        for (CT_PE__Permission__c permission : lstPermissions) {
            //When editing OR adding Permissions (creating new Permissions or adding mailing Alert Status to existing Permissions)
            if ((permission.CT_PE__Alert_Status__c != null && (oldMap == null || oldMap.get(permission.Id) == null || permission.CT_PE__Alert_Status__c != oldMap.get(permission.Id).CT_PE__Alert_Status__c) 
                && permission.CT_PE__Status__c != 'Draft') || (oldMap != null && permission.CT_PE__Status__c == 'Active' && oldMap.get(permission.Id).CT_PE__Status__c == 'Draft')) {
                setReleventContacts.add(permission.CT_PE__Contact__c);

                if (mapGroupContact_Permissions.get(permission.CT_PE__Contact__c) == null) {
                    mapGroupContact_Permissions.put(permission.CT_PE__Contact__c, new List<CT_PE__Permission__c>());
                }
                mapGroupContact_Permissions.get(permission.CT_PE__Contact__c).add(permission);
            }
        }

        if (!setReleventContacts.isEmpty()) {
            Map<Id, List<Contact_Association__c>> mapGroupContactId_SetIndividualContactIds = new Map<Id, List<Contact_Association__c>>();
            Set<Id> setAllIndividualContactIds = new Set<Id>();
            for (Contact_Association__c contactAssociation : [SELECT Id, Group_Contact__c, Group_Contact__r.FirstName, Group_Contact__r.LastName,
                    Individual_Contact__c, Individual_Contact__r.FirstName, Individual_Contact__r.LastName
                    from Contact_Association__c where Group_Contact__c in :setReleventContacts]) {

                if (mapGroupContactId_SetIndividualContactIds.get(contactAssociation.Group_Contact__c) == null) {
                    mapGroupContactId_SetIndividualContactIds.put(contactAssociation.Group_Contact__c, new List<Contact_Association__c>());
                }
                mapGroupContactId_SetIndividualContactIds.get(contactAssociation.Group_Contact__c).add(contactAssociation);
                setAllIndividualContactIds.add(contactAssociation.Individual_Contact__c);
            }

            if (!mapGroupContactId_SetIndividualContactIds.keySet().isEmpty()) {
                /*Map<Id, List<CT_PE__Permission__c>> mapIndividualContact_ListPermissions = new Map<Id, List<CT_PE__Permission__c>>();
                for (CT_PE__Permission__c permission : [SELECT Id, CT_PE__Contact__c from CT_PE__Permission__c where CT_PE__Contact__c in :setAllIndividualContactIds and CT_PE__Contact__c not in :mapGroupContactId_SetIndividualContactIds.keySet()]) {
                    if (mapIndividualContact_ListPermissions.get(permission.CT_PE__Contact__c) == null) {
                        mapIndividualContact_ListPermissions.put(permission.CT_PE__Contact__c, new List<CT_PE__Permission__c>());
                    }
                    mapIndividualContact_ListPermissions.get(permission.CT_PE__Contact__c).add(permission);
                }*/

                Map<Id, CT_PE__Bulk_Action__c> mapGroupContact_BulkActionsToInsert = new Map<Id, CT_PE__Bulk_Action__c>();
                for (Id groupContactId : mapGroupContactId_SetIndividualContactIds.keySet()) {
                    CT_PE__Bulk_Action__c newBulkAction = new CT_PE__Bulk_Action__c();
                    newBulkAction.Name = 'Group Contact Sync';
                    newBulkAction.CT_PE__Filter__c = '(CT_PE__Contact__c=\'' + groupContactId + '\')';
                    newBulkAction.CT_PE__Type__c = 'Permission';
                    newBulkAction.CT_PE__Status__c = 'Submitted';
                    mapGroupContact_BulkActionsToInsert.put(groupContactId, newBulkAction);
                }
                insert mapGroupContact_BulkActionsToInsert.values();

                List<CT_PE__Bulk_Action_Item__c> lstBulkActionItemsToInsert = new List<CT_PE__Bulk_Action_Item__c>();
                for (Id groupContactId : mapGroupContactId_SetIndividualContactIds.keySet()) {
                    if (mapGroupContactId_SetIndividualContactIds.get(groupContactId) != null) {
                        CT_PE__Bulk_Action__c bulkAction = mapGroupContact_BulkActionsToInsert.get(groupContactId);
                        for (CT_PE__Permission__c permission : mapGroupContact_Permissions.get(groupContactId)) {
                            for (Contact_Association__c contactAssociation : mapGroupContactId_SetIndividualContactIds.get(groupContactId)) {
                                CT_PE__Bulk_Action_Item__c bai = new CT_PE__Bulk_Action_Item__c(CT_PE__Bulk_Action__c = bulkAction.Id);
                                bai.CT_PE__Source_Field__c = 'CT_PE__Contact__c';
                                bai.CT_PE__Source_Value__c = groupContactId;
                                bai.CT_PE__Target_Value__c = contactAssociation.Individual_Contact__c;
                                bai.CT_PE__Type__c = 'Clone';
                                bai.CT_PE__Source_Label__c = contactAssociation.Group_Contact__r.FirstName + ' ' + contactAssociation.Group_Contact__r.LastName;
                                bai.CT_PE__Target_Label__c = contactAssociation.Individual_Contact__r.FirstName + ' ' + contactAssociation.Individual_Contact__r.LastName;
                                bai.CT_PE__Unique_Key_Fields__c = 'CT_PE__Account_Vehicle__c;CT_PE_Fund_Vehicle__c';
                                bai.CT_PE__Unique_Key_Values__c = permission.CT_PE__Account_Vehicle__c + ';' + permission.CT_PE_Fund_Vehicle__c;

                                lstBulkActionItemsToInsert.add(bai);
                            }
                        }
                    }
                }
                insert lstBulkActionItemsToInsert;
            }
        }
    }

    public void permissionFieldUpdates(List<CT_PE__Permission__c> lstPermissions, Map<Id, CT_PE__Permission__c> mapOld) {
        // If Set Permissions, set Alert Status to Active where Status is Active
        Set<Id> setPermissionTypeIds = new Set<Id>();
        for (CT_PE__Permission_Type__c setPermissionType : [SELECT Id from CT_PE__Permission_Type__c where Type__c='Set' AND Name != 'Reporting & PortCo Documents']) {
            setPermissionTypeIds.add(setPermissionType.Id);
        }

        for (CT_PE__Permission__c permission : lstPermissions) {
            if (setPermissionTypeIds.contains(permission.CT_PE__Permission_Type__c) && permission.CT_PE__Status__c == 'Active' &&
                    (mapOld == null || mapOld.get(permission.Id) == null || mapOld.get(permission.Id).CT_PE__Status__c != permission.CT_PE__Status__c)) { // New record or Status changed
                permission.CT_PE__Alert_Status__c = 'Active';
            }
        }
    }

    public void preventWireCallbackType(List<CT_PE__Permission__c> lstPermissions, Map<Id, CT_PE__Permission__c> mapOld) {
        CT_PE__Permission_Type__c wireCallbackPermissionType = getPermissionTypeByName('Wire Callback');
        CT_PE__Permission_Type__c wireInstructionsPermissionType = getPermissionTypeByName('Wire Instructions');
        if (wireCallbackPermissionType != null && wireInstructionsPermissionType != null) {
            List<CT_PE__Permission__c> lstWirePermissions = new List<CT_PE__Permission__c>();
            Set<String> setContactIds = new Set<String>();
            Set<String> setFundIds = new Set<String>();
            Set<String> setInvestorIds = new Set<String>();
            Set<String> setPermissionIds = new Set<String>();
            Set<String> setWireKeys = new Set<String>();
            for (CT_PE__Permission__c p : lstPermissions) {
                CT_PE__Permission__c oldPermission = mapOld == null ? null : mapOld.get(p.Id);
                if (p.CT_PE__Permission_Type__c == wireCallbackPermissionType.Id || p.CT_PE__Permission_Type__c == wireInstructionsPermissionType.Id) {
                    if (isStatusChanged(p, oldPermission)) {
                        lstWirePermissions.add(p);
                        setContactIds.add(p.CT_PE__Contact__c);
                        setFundIds.add(p.CT_PE_Fund_Vehicle__c);
                        setInvestorIds.add(p.CT_PE__Account_Vehicle__c);
                    } else {
                        setWireKeys.add(p.CT_PE__Contact__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c + '|' + p.CT_PE__Status__c + '|' + p.CT_PE__Alert_Status__c);
                    }
                    if (p.Id != null) {
                        setPermissionIds.add(p.Id);
                    }
                }
            }

            if (!setContactIds.isEmpty()) {
                for (CT_PE__Permission__c p : [
                        SELECT Id, Name, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c,
                                CT_PE__Status__c, CT_PE__Alert_Status__c
                        FROM CT_PE__Permission__c
                        WHERE CT_PE__Contact__c IN :setContactIds
                        AND CT_PE_Fund_Vehicle__c IN :setFundIds
                        AND CT_PE__Account_Vehicle__c IN :setInvestorIds
                        AND Id NOT IN :setPermissionIds
                        AND (CT_PE__Permission_Type__c = :wireInstructionsPermissionType.Id
                        OR CT_PE__Permission_Type__c = :wireCallbackPermissionType.Id)
                        AND (CT_PE__Status__c != 'Inactive' OR CT_PE__Alert_Status__c != 'Inactive')
                ]) {
                    setWireKeys.add(p.CT_PE__Contact__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c + '|' + p.CT_PE__Status__c + '|' + p.CT_PE__Alert_Status__c);
                }

                for (CT_PE__Permission__c p : lstWirePermissions) {
                    if (p.CT_PE__Permission_Type__c == wireCallbackPermissionType.Id || p.CT_PE__Permission_Type__c == wireInstructionsPermissionType.Id) {
                        String sKey = p.CT_PE__Contact__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c + '|' + p.CT_PE__Status__c + '|' + p.CT_PE__Alert_Status__c;
                        if (!setWireKeys.add(sKey)) {
                            p.addError('A Contact cannot have more than one Wire Instruction or Wire Callback Permission per Fund/Investor combination.');
                        }
                    }
                }
            }
        }
    }

    private boolean isStatusChanged(CT_PE__Permission__c newPermission, CT_PE__Permission__c oldPermission) {
        return (newPermission.CT_PE__Status__c == 'Active' && (oldPermission == null || oldPermission.CT_PE__Status__c != 'Active')) ||   // Status is changed
                (newPermission.CT_PE__Alert_Status__c == 'Active' && (oldPermission == null || oldPermission.CT_PE__Alert_Status__c != 'Active'));
    }
    
    public void updatePermAppRecords(Map<Id, CT_PE__Permission__c> mapOld) {
    
    Set<Id> setOfContactIds = new Set<Id>();
    Set<Id> setOfInvestors = new Set<Id>();
    Set<Id> setOfFunds = new Set<Id>();
    Set<Id> setOfInvestments = new Set<Id>();
    Set<String> setOfMigrationIds = new Set<String>();
    Map<Id, String> permTypeMap = new Map<Id, String>();
    List<Permission_Approval_Request__c> updateAppList = new List<Permission_Approval_Request__c>();
    
        for(CT_PE__Permission_Type__c permType : [SELECT Id, Migration_Id__c from CT_PE__Permission_Type__c]) {
            permTypeMap.put(permType.Id, permType.Migration_Id__c);
        }
    
        for(CT_PE__Permission__c permRec : mapOld.values()) {
            if(permRec.CT_PE__Status__c == 'Draft') {
                if(permRec.CT_PE__Contact__c != null){
                    setOfContactIds.add(permRec.CT_PE__Contact__c);
                }
                if(permRec.CT_PE__Investment__c != null){
                    setOfInvestments.add(permRec.CT_PE__Investment__c);
                }
                if(permRec.CT_PE__Account_Vehicle__c != null){
                    setOfInvestors.add(permRec.CT_PE__Account_Vehicle__c);
                }
                if(permRec.CT_PE_Fund_Vehicle__c != null){
                     setOfFunds.add(permRec.CT_PE_Fund_Vehicle__c);
                }
                if(permTypeMap.containsKey(permRec.CT_PE__Permission_Type__c) && permRec.CT_PE__Permission_Type__c != null){
                    setOfMigrationIds.add(permTypeMap.get(permRec.CT_PE__Permission_Type__c));
                }
            }
        }
        String query = 'SELECT Id, Fund__c, Investor__c, Contact__c, Status__c, Investment__c, Permission_Migration_ID__c From Permission_Approval_Request__c';
        query += ' WHERE Status__c =: SUB_STATUS';
        if(!setOfContactIds.isEmpty()){
            query += ' AND Contact__c IN :setOfContactIds';
        }
        if(!setOfInvestors.isEmpty() || !setOfInvestments.isEmpty() || !setOfFunds.isEmpty() ){
            query += ' AND (Investor__c IN : setOfInvestors OR Investment__c IN :setOfInvestments OR Fund__c IN : setOfFunds)';
        }
        for(Permission_Approval_Request__c permAppObj: Database.query(query)){
            for(CT_PE__Permission__c  perm : mapOld.values()) {
                if(perm.CT_PE__Status__c == 'Draft') {
                    if(permAppObj.Contact__c == perm.CT_PE__Contact__c && permAppObj.Permission_Migration_ID__c.contains(permTypeMap.get(perm.CT_PE__Permission_Type__c))) {
                        permAppObj.Status__c = 'Deleted';
                        updateAppList.add(permAppObj);
                    }
                } 
            }
        }
        if(!updateAppList.isEmpty()) {
            Database.update(updateAppList, false);
        }
    
    }
  public void archivePermissionstodeletedObject(List<CT_PE__Permission__c> lstPermissions) {
      ArchivePermissions archivePermission=new ArchivePermissions(lstPermissions);
      System.enqueueJob(archivePermission);

  }
    //FECS-4867
    //Script for updating group permissions
    /*@AuraEnabled(cacheable=true)
    public static void updateGroupContactPermissions(Id groupContactId) {
        Set<Id> setRelatedContactIds = new Set<Id>();
        for (Contact relatedContact : [SELECT Id from Contact where Id in (SELECT Individual_Contact__c from Contact_Association__c where Group_Contact__c=:groupContactId)]) {
            setRelatedContactIds.add(relatedContact.Id);
        }
        Map<String, CT_PE__Permission__c> mapGroupType_Permission = new Map<String, CT_PE__Permission__c>();
        Map<Id, Map<String, CT_PE__Permission__c>> mapContactId_Permissions = new Map<Id, Map<String, CT_PE__Permission__c>>();
        for (CT_PE__Permission__c permission : [SELECT Id, CT_PE__Contact__c, CT_PE__Permission_Type__c, CT_PE__Status__c, CT_PE__Alert_Status__c from CT_PE__Permission__c where CT_PE__Contact__c=:groupContactId OR CT_PE__Contact__c in :setRelatedContactIds]) {
            if (permission.CT_PE__Contact__c == groupContactId) {
                mapGroupType_Permission.put(permission.CT_PE__Permission_Type__c, permission);
            } else {
                if (mapContactId_Permissions.get(permission.CT_PE__Contact__c) == null) {
                    mapContactId_Permissions.put(permission.CT_PE__Contact__c, new Map<String, CT_PE__Permission__c>());
                }
                mapContactId_Permissions.get(permission.CT_PE__Contact__c).put(permission.CT_PE__Permission_Type__c, permission);
            }
        }

        List<CT_PE__Permission__c> lstPermissionsToUpsert = new List<CT_PE__Permission__c>();
        for (String groupPermissionType : mapGroupType_Permission.keySet()) {
            CT_PE__Permission__c groupPermission = mapGroupType_Permission.get(groupPermissionType);
            for (Id contactId : mapContactId_Permissions.keySet()) {
                CT_PE__Permission__c individualPermission = mapContactId_Permissions.get(contactId).get(groupPermissionType);
                if (individualPermission == null) {
                    individualPermission = groupPermission.clone(false, true, false, false);
                    individualPermission.CT_PE__Contact__c = contactId;
                } else {
                    individualPermission.CT_PE__Status__c = groupPermission.CT_PE__Status__c;
                    individualPermission.CT_PE__Alert_Status__c = groupPermission.CT_PE__Alert_Status__c;
                }
                lstPermissionsToUpsert.add(individualPermission);
            }
        }

        upsert lstPermissionsToUpsert;
    }*/

    /*public void assignGroupPermissionsToIndividuals(List<CT_PE__Permission__c> lstPermissions) {
        Map<Id, List<CT_PE__Permission__c>> mapGroupContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
        for (CT_PE__Permission__c permission : lstPermissions) {
            if (permission.Group_Permission__c) {
                if (mapGroupContact_Permissions.get(permission.CT_PE__Contact__c) == null) {
                    mapGroupContact_Permissions.put(permission.CT_PE__Contact__c, new List<CT_PE__Permission__c>());
                }
                mapGroupContact_Permissions.get(permission.CT_PE__Contact__c).add(permission);
            }
        }

        if (!mapGroupContact_Permissions.isEmpty()) {
            Map<Id, List<Id>> mapGroupContact_Individuals = new Map<Id, List<Id>>();
            Set<Id> setIndividualContactIds = new Set<Id>();
            for (Contact c : [SELECT Id, (SELECT Id, Group_Contact__c, Individual_Contact__c from Contact_Associations__r) FROM Contact WHERE Id IN :mapGroupContact_Permissions.keySet() AND Group_Contact__c = TRUE]) {
                if (c.Contact_Associations__r != null) {
                    if (mapGroupContact_Individuals.get(c.Id) == null) {
                        mapGroupContact_Individuals.put(c.Id, new List<Id>());
                    }
                    for (Contact_Association__c ca : c.Contact_Associations__r) {
                        mapGroupContact_Individuals.get(c.Id).add(ca.Individual_Contact__c);
                        setIndividualContactIds.add(ca.Individual_Contact__c);
                    }
                }
            }

            // permission.Permission_Type_External_Id__c,
            // permission.Contact_External_Id__c,
            // permission.Company_External_Id__c,
            // permission.Fund_External_Id__c,
            // permission.Investor_External_Id__c,
            // permission.LPAC_Membership__c
            Map<String, Id> mapCompositeId_Permission = new Map<String, Id>();
            for (CT_PE__Permission__c permission : [SELECT Id, Permission_Type_External_Id__c, CT_PE__Contact__c, Company_External_Id__c, Fund_External_Id__c, Investor_External_Id__c, LPAC_Membership__c from CT_PE__Permission__c where CT_PE__Contact__c IN :setIndividualContactIds]) {
                mapCompositeId_Permission.put(
                        permission.Permission_Type_External_Id__c + '|' +
                        permission.CT_PE__Contact__c + '|' +
                        permission.Company_External_Id__c + '|' +
                        permission.Fund_External_Id__c + '|' +
                        permission.Investor_External_Id__c + '|' +
                        permission.LPAC_Membership__c
                , permission.Id);
            }

            List<CT_PE__Permission__c> lstPermissionsToUpsert = new List<CT_PE__Permission__c>();
            for (Id groupContactId : mapGroupContact_Permissions.keySet()) {
                for (CT_PE__Permission__c p : mapGroupContact_Permissions.get(groupContactId)) {
                    for (Id individualContactId : mapGroupContact_Individuals.get(groupContactId)) {
                        CT_PE__Permission__c newPermission = p.clone(false, true, false, false);
                        newPermission.Id = mapCompositeId_Permission.get(
                                p.Permission_Type_External_Id__c + '|' + individualContactId + '|' + p.Company_External_Id__c + '|' + p.Fund_External_Id__c + '|' + p.Investor_External_Id__c + '|' + p.LPAC_Membership__c
                        );
                        newPermission.CT_PE__Contact__c = individualContactId;
                        lstPermissionsToUpsert.add(newPermission);
                    }
                }
            }

            system.debug(lstPermissionsToUpsert.size());
            system.debug(lstPermissionsToUpsert);
            //upsert lstPermissionsToUpsert;
        }
    }*/

  //RIO - FECS-9108- preventDuplicateinternalSetPermissionCreation
    public void preventDuplicateSetPermissionCreation(List<CT_PE__Permission__c> lstPermissions){
        Map<String, Set<String>> permissionTypeMap = new Map<String, Set<String>>();

        //Collect Contact and Investor IDs and PermissionType IDs for new Permission records
        Set<Id> contactIds = new Set<Id>();
        Set<Id> investorIds = new Set<Id>();
        Set<Id> permTypeIds = new Set<Id>();
        Set<Id> permIds = new Set<Id>();
        Set<String> duplicateRecords = new Set<string>();
        for(CT_PE__Permission__c permission : lstPermissions) {
            if(permission.CT_PE__Status__c == RIO_ObjectConstantsUtility.PERMISSION_STATUS_ACTIVE) { //'Active'
                permTypeIds.add(permission.CT_PE__Permission_Type__c);
            }
        }
        //Query related CT_PE__Permission_Type__c records
        Map<Id, CT_PE__Permission_Type__c> permissionTypeMapById = new Map<Id, CT_PE__Permission_Type__c>(
                                                                    [SELECT Id, Name,Type__c
                                                                     FROM CT_PE__Permission_Type__c
                                                                     WHERE Id IN :permTypeIds AND
                                                                     Name IN: RIO_ObjectConstantsUtility.PERMISSION_NAMES //'All Portal','All Mailing','Tax Provider'
                                                                     AND Type__c =: RIO_ObjectConstantsUtility.PERMISSION_TYPE_INTERNALSET]); //'Internal Set'
        if(permissionTypeMapById == NULL) {
            return;
        }
        for(CT_PE__Permission__c permission : lstPermissions) {
            if(permissionTypeMapById.get(permission.CT_PE__Permission_Type__c) != null
               && permission.CT_PE__Status__c == RIO_ObjectConstantsUtility.PERMISSION_STATUS_ACTIVE) { //'Active'
                if(permission.CT_PE__Status__c == RIO_ObjectConstantsUtility.PERMISSION_STATUS_ACTIVE
                   && ((permissionTypeMapById.get(permission.CT_PE__Permission_Type__c).Name == RIO_ObjectConstantsUtility.PERMISSION_TYPE_ALLPORTAL) //'All Portal'
                       || (permissionTypeMapById.get(permission.CT_PE__Permission_Type__c).Name == RIO_ObjectConstantsUtility.PERMISSION_TYPE_ALLMAILING) //'All Mailing'
                       || (permissionTypeMapById.get(permission.CT_PE__Permission_Type__c).Name == RIO_ObjectConstantsUtility.PERMISSION_TYPE_TAXPROVIDER))) {  //'Tax Provider'
                    contactIds.add(permission.CT_PE__Contact__c);
                    investorIds.add(permission.CT_PE__Account_Vehicle__c);
                    if(!duplicateRecords.contains(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c + '_' + permission.CT_PE__Contact__c)) {
                        duplicateRecords.add(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c + '_' + permission.CT_PE__Contact__c);
                        permIds.add(permission.Id);
                    } else {
                        permission.addError(Label.RIO_PreventDuplicatePermission);//'Duplicate Permission: Set type permission already exists.'
                    }
                } else {
                    permIds.add(permission.Id);
                }
            }
            else {
                permIds.add(permission.Id);
            }

        }
        //Populate permissionTypeMap with related Permission Type names
        for(CT_PE__Permission__c permission : lstPermissions){
            String permissionTypeKey = permission.CT_PE__Contact__c + '_' + permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c;

            if(permissionTypeMapById.containsKey(permission.CT_PE__Permission_Type__c)){
                String permissionTypeName = permissionTypeMapById.get(permission.CT_PE__Permission_Type__c).Name;
                if(!permissionTypeMap.containsKey(permissionTypeKey)) {
                    permissionTypeMap.put(permissionTypeKey, new Set<String>());
                }
                permissionTypeMap.get(permissionTypeKey).add(permissionTypeName);
            }
        }

        //Query for existing Permission records
        List<CT_PE__Permission__c> existingPermissions = [SELECT Id,
                                                          CT_PE__Contact__c,
                                                          CT_PE__Account_Vehicle__c,
                                                          CT_PE_Fund_Vehicle__c,
                                                          CT_PE__Permission_Type__r.Name
                                                          FROM CT_PE__Permission__c
                                                          WHERE CT_PE__Contact__c IN :contactIds
                                                          AND CT_PE__Account_Vehicle__c IN: investorIds
                                                          AND Id NOT IN: permIds
                                                          AND CT_PE__Permission_Type__r.Name IN: RIO_ObjectConstantsUtility.PERMISSION_NAMES //'All Portal','All Mailing','Tax Provider'
                                                          AND CT_PE__Status__c =: RIO_ObjectConstantsUtility.PERMISSION_STATUS_ACTIVE
                                                          AND CT_PE__Permission_Type__r.Type__c =: RIO_ObjectConstantsUtility.PERMISSION_TYPE_INTERNALSET]; //'Internal Set'


        //Check for duplicate Permission Type names
        Map<string, String> existingPerm = new Map<string, String>();
        for (CT_PE__Permission__c existingPermission : existingPermissions) {
            String key = existingPermission.CT_PE__Contact__c + '_' + existingPermission.CT_PE__Account_Vehicle__c + '_' + existingPermission.CT_PE_Fund_Vehicle__c;
            existingPerm.put(key, existingPermission.CT_PE__Permission_Type__r.Name);
        }

        for(CT_PE__Permission__c permission : lstPermissions){
            if(permissionTypeMapById.get(permission.CT_PE__Permission_Type__c) != null){
                if(existingPerm.get(permission.CT_PE__Contact__c + '_' + permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c) != NULL){
                    permission.addError(Label.RIO_PreventDuplicatePermission); //'Duplicate Permission: Set type permission already exists.'
                }
            }
        }
    }


    private Map<String, CT_PE__Permission_Type__c> mapPermissionTypesByName;
    private CT_PE__Permission_Type__c getPermissionTypeByName(String permissionTypeName) {
        if (mapPermissionTypesByName == null) {
            mapPermissionTypesByName = new Map<String, CT_PE__Permission_Type__c>();

            for (CT_PE__Permission_Type__c permType : [SELECT Id, Name FROM CT_PE__Permission_Type__c]) {
                mapPermissionTypesByName.put(permType.Name, permType);
            }
        }

        return mapPermissionTypesByName.get(permissionTypeName);
    }
}