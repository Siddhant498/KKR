public interface RIO_InternalPermissionsDAOInterface {
 User getUserDetailsData();
    List<PermissionSetAssignment> getPermissionSetAssigmentDetails();
    List<Manage_Permission_Tab__mdt> getMetadataDetails(String objName);
    List<Permission_Sub_Tabs__mdt> getPermissionSubTypes(String[] mainTab, String roleName);
    List<Permission_Tab_Configuration__mdt> getPermConfigMDTDetails(List<String> widget);
    List<Permission_Sub_Tabs__mdt> getPermissionSubTabs(String mainTab);
    List<Permission_Tab_Configuration__mdt> getPermissionTabConfig(list<string> masterlabels, String roleName);
   // map<String,CT_PE__Permission_Type__c> getPermissionTypeIds(string permType);
    list<CT_PE__Permission_Type__c> getPermissionTypes(String[] names, String[] types);
    List<CT_PE__Permission__c> lstInvestors (Id ContactID, List<Id> fundIds, List<Id> invIds, List<String> permCategories);
    List<CT_PE__Permission__c> lstFunds (Id ContactID, List<Id> fundIds, List<Id> invIds, List<String> permCategories);
    Dynamic_Query__mdt getDynamicQueryMdtForWidget (string masterLabel);
    List<CT_PE__Finaccount__c> getInvestmentDetails(Dynamic_Query__mdt dyInv, Id contactID);
    Contact getContactFromContactId (Id contactID);
   // List<CT_PE__Account_Vehicle__c> getInvestorList(Dynamic_Query__mdt dyInv, Id contactID, string mainTab, Contact contRecord );
    List<CT_PE__Fund_Vehicle__c> getFundList(Dynamic_Query__mdt dyFund, Id contactID, string mainTab, Contact contRecord );
   // Dynamic_Query__mdt getDynamicQueryMdtForDynamicName (String dynamicName);
    //Contact getContactDetails(Dynamic_Query__mdt dyCon,Id ContactID);
    sObject getObjectDetails(Dynamic_Query__mdt dyCon,Id ContactID);
    //List<CT_PE__Permission__c> getpermissionList(list<Permission_Tab_Configuration__mdt> customMetadata);
    List<CT_PE__Permission__c> getpermissionList(list<Permission_Tab_Configuration__mdt> customMetadata,string contactId);
    list<Permission_Tab_Configuration__mdt> getRolePermissionCustomMetadata (String tabName);
    boolean insertRioPermActionItemList(list<RIO_Permission_Action_Item__c> rioPermActionItemList);
    
    // The following methods have been added by Priya.
    List<RIO_Permission_Action__c> GetAllRIOPermissionActionsByStatus(String status, String actionType);
    // Set<Id> UpdateContactPermissions(Map<Id, List<RIO_Permission_Action_Item__c>> mapBulkActionId_BulkActionItemsDELETE, Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions , Set<Id> setBulkActionsWithErrors, Map<Id, Map<String, Id>> mapBulkActionId_MapUniqueKeyFieldsValues);
    List<CT_PE__Permission__c> GetPEPermissions(List<String> lstPermissionFields, string  strFilter);
    void UpdateRIOBulkActions(List<RIO_Permission_Action__c> lstBulkActions);
    Set<Id> UpdatePermissionsByRIOBulkActionActionItems(List<CT_PE__Permission__c> lstPermissionsToDelete , List<RIO_Permission_Action_Item__c> lstBulkActionItemsRelatedToDelete );
}