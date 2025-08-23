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
public with sharing class GICS_ModalController {
    @AuraEnabled
    public static boolean GICSSave(String GICSID, ID thisRecordID){
        // Gets SObject API Name from recordId, converts to String
        String sObjectTypeFromId = String.valueOf(thisRecordID.getSObjectType());
        System.debug(sObjectTypeFromId);
            CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE ID =: GICSID LIMIT 1];
            if (sObjectTypeFromId.equalsIgnoreCase('CT_PE__Project__c')) {
            CT_PE__Project__c thisProject = new CT_PE__Project__c();
            thisProject.ID = thisRecordID;
            thisProject.GICS_Id__c = thisOption.CT_PE__External_Id__c;
            thisProject.GICS_Name__c = thisOption.CT_PE__Display_Label__c;
            update thisProject;
        } else {
            Account thisAccount = new Account();
            thisAccount.ID = thisRecordID;
            thisAccount.GICS_Id__c = thisOption.CT_PE__External_Id__c;
            thisAccount.GICS_Name__c = thisOption.CT_PE__Display_Label__c;
            update thisAccount;
        }

        return true;
    }
    @AuraEnabled
    public static Map<String,String> initializeGICS(ID thisRecordID){
        String sObjectTypeFromId = String.valueOf(thisRecordID.getSObjectType());
        Map<String,String> GICSMap = new Map<String,String>();
        if (sObjectTypeFromId.equalsIgnoreCase('CT_PE__Project__c')) {
            CT_PE__Project__c thisProject = [SELECT ID, GICS_Id__c, GICS_Name__c, CT_PE__Account__r.GICS_Id__c, CT_PE__Account__r.GICS_Name__c, Industry_Team__c FROM CT_PE__Project__c WHERE ID =: thisRecordID LIMIT 1];
            System.debug(thisProject.GICS_Id__c);
            if (thisProject.GICS_Id__c != NULL) {
                try{
                    CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE CT_PE__External_Id__c =: thisProject.GICS_Id__c LIMIT 1];
                    if (thisOption != null) {
                        GICSMap.put('GICSID', thisOption.Id);
                        GICSMap.put('GICSName', thisOption.CT_PE__Display_Label__c);
                    }
                } catch(Exception EXE) {
                    System.debug(EXE);
                }
            } else {
                if (thisProject.CT_PE__Account__r.GICS_Id__c != NULL) {
                    GICSMap.put('GICSID', thisProject.CT_PE__Account__r.GICS_Id__c);
                    GICSMap.put('GICSName', thisProject.CT_PE__Account__r.GICS_Name__c); 
                } else {
                    GICSMap.put('GICSID', '');
                    GICSMap.put('GICSName', ''); 
                }
            }
            GICSMap.put('Industry', thisProject.Industry_Team__c); 

        } else {
            Account thisAccount = [SELECT ID, GICS_Id__c, GICS_Name__c FROM Account WHERE ID =: thisRecordID LIMIT 1];
            if (thisAccount.GICS_Id__c != NULL) {
                try{
                    CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE CT_PE__External_Id__c =: thisAccount.GICS_Id__c LIMIT 1];
                    if(thisOption != null) {
                        GICSMap.put('GICSID', thisOption.Id);
                        GICSMap.put('GICSName', thisOption.CT_PE__Display_Label__c);
                    }
                } catch (Exception EXE) {
                    System.debug(EXE);
                }
            } else {
                GICSMap.put('GICSID', '');
                GICSMap.put('GICSName', '');                 
            }
        }
        return GICSMap;

    }
    
}