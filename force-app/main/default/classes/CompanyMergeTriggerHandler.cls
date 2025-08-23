/**
 * Created by codecaesar on 5/5/20.
 */

public with sharing class CompanyMergeTriggerHandler {
    public static void mergeCompanies(List<Company_Merge__c> newCompanyMergeList) {
        List<String> CKAList = new List<String>();
        List<String> CKAFROMList = new List<String>();
        List<String> CKATOList = new List<String>();
        Map<String, String> CKAIDMap = new Map<String, String>();
        Map<String, Account> CKAIDToAccountMap = new Map<String, Account>();
        List<ID> CKAFROMIDList = new List<ID>();

        Map<String, Set<Id>> mapSurvivorAccountContacts = new Map<String, Set<Id>>();
        Map<String, String> mapSubsumedToSurvivor = new Map<String, String>();
        for (Company_Merge__c thisCompanyMerge : newCompanyMergeList) {
            CKAList.add(thisCompanyMerge.MergeFrom_CPG_Company_Id__c);
            CKAFROMList.add(thisCompanyMerge.MergeFrom_CPG_Company_Id__c);
            CKAList.add(thisCompanyMerge.MergeTo_CPG_Company_Id__c);
            CKATOList.add(thisCompanyMerge.MergeTo_CPG_Company_Id__c);
            CKAIDMap.put(thisCompanyMerge.MergeFrom_CPG_Company_Id__c, thisCompanyMerge.MergeTo_CPG_Company_Id__c);
            mapSurvivorAccountContacts.put(thisCompanyMerge.MergeTo_CPG_Company_Id__c, new Set<Id>());
            mapSubsumedToSurvivor.put(
                thisCompanyMerge.MergeFrom_CPG_Company_Id__c,
                thisCompanyMerge.MergeTo_CPG_Company_Id__c
            );
        }
        List<Account> AccountList = [SELECT ID, Name, CKA_ID__c FROM Account WHERE CKA_ID__c IN :CKAList];
        Map<ID, Account> accountMap = new Map<ID, Account>(AccountList);
        for (Account thisAccount : AccountList) {
            CKAIDToAccountMap.put(thisAccount.CKA_ID__c, thisAccount);
            if (CKAFROMList.contains(thisAccount.CKA_ID__c))
                CKAFROMIDList.add(thisAccount.ID);
        }
        /* REMOVING manual merge. Database.merge should automatically merge child records into the new account
        List<CT_PE__Permission__c> PermissionList = [
            SELECT ID, CT_PE__Account__c, Migration_Id__c
            FROM CT_PE__Permission__c
            WHERE CT_PE__Account__c IN :CKAFROMIDList
        ];
        for (CT_PE__Permission__c thisPermission : PermissionList) {
            System.debug(thisPermission.Migration_Id__c);
            String CKAFROM = accountMap.get(thisPermission.CT_PE__Account__c).CKA_ID__c;
            String CKATO = CKAIDMap.get(CKAFROM);
            thisPermission.CT_PE__Account__c = CKAIDToAccountMap.get(CKATO).ID;
        }
        update PermissionList;

        List<CT_PE__Finaccount__c> finAccountList = [
            SELECT ID, CT_PE__Account__c
            FROM CT_PE__Finaccount__c
            WHERE CT_PE__Account__c IN :CKAFROMIDList
        ];
        for (CT_PE__Finaccount__c thisFinAccount : finAccountList) {
            System.debug('CT_PE__Finaccount__c');
            String CKAFROM = accountMap.get(thisFinAccount.CT_PE__Account__c).CKA_ID__c;
            String CKATO = CKAIDMap.get(CKAFROM);
            thisFinAccount.CT_PE__Account__c = CKAIDToAccountMap.get(CKATO).ID;
        }
        update finAccountList;

        List<Case> caseList = [SELECT ID, AccountId FROM Case WHERE AccountId IN :CKAFROMIDList];
        for (Case thisCase : caseList) {
            System.debug('Case');
            String CKAFROM = accountMap.get(thisCase.AccountId).CKA_ID__c;
            String CKATO = CKAIDMap.get(CKAFROM);
            thisCase.AccountId = CKAIDToAccountMap.get(CKATO).ID;
        }
        update caseList;

        List<Company_Note__c> companyNoteList = [
            SELECT Id, Company__c
            FROM Company_Note__c
            WHERE Company__c IN :CKAFROMIDList
        ];
        for (Company_Note__c thisNote : companyNoteList) {
            String CKAFROM = accountMap.get(thisNote.Company__c).CKA_ID__c;
            String CKATO = CKAIDMap.get(CKAFROM);
            thisNote.Company__c = CKAIDToAccountMap.get(CKATO).ID;
        }
        update companyNoteList;
        */

        List<AccountContactRelation> subsumedRelations = new List<AccountContactRelation>();
        for (AccountContactRelation relation : [
            SELECT Id, Account.CKA_ID__c, ContactId, IsDirect
            FROM AccountContactRelation
            WHERE
                Account.CKA_ID__c IN :mapSurvivorAccountContacts.keySet()
                OR Account.CKA_ID__c IN :mapSubsumedToSurvivor.keySet()
        ]) {
            if (mapSurvivorAccountContacts.get(relation.Account.CKA_ID__c) != null) {
                mapSurvivorAccountContacts.get(relation.Account.CKA_ID__c).add(relation.ContactId);
            }
            if (mapSubsumedToSurvivor.get(relation.Account.CKA_ID__c) != null && relation.IsDirect == false) {
                subsumedRelations.add(relation);
            }
        }
        List<AccountContactRelation> relationsToDelete = new List<AccountContactRelation>();
        for (AccountContactRelation relation : subsumedRelations) {
            String survivorId = mapSubsumedToSurvivor.get(relation.Account.CKA_ID__c);
            if (
                survivorId != null &&
                mapSurvivorAccountContacts.get(survivorId) != null &&
                mapSurvivorAccountContacts.get(survivorId).contains(relation.ContactId)
            ) {
                relationsToDelete.add(relation);
            }
        }
        delete relationsToDelete;

        for (Company_Merge__c thisCompanyMerge : newCompanyMergeList) {
            List<Account> MergeAccount = new List<Account>();
            MergeAccount.add(CKAIDToAccountMap.get(thisCompanyMerge.MergeFrom_CPG_Company_Id__c));
            Database.MergeResult[] results = database.merge(
                CKAIDToAccountMap.get(thisCompanyMerge.MergeTo_CPG_Company_Id__c),
                MergeAccount,
                false
            );

            for (Database.MergeResult res : results) {
                if (res.isSuccess()) {
                    Company_Note__c thisCompanyNote = new Company_Note__c();
                    thisCompanyNote.Company__c = CKAIDToAccountMap.get(thisCompanyMerge.MergeTo_CPG_Company_Id__c).ID;
                    thisCompanyNote.Notes__c =
                        'Company Merge from ' +
                        CKAIDToAccountMap.get(thisCompanyMerge.MergeFrom_CPG_Company_Id__c).Name +
                        ' to ' +
                        CKAIDToAccountMap.get(thisCompanyMerge.MergeTo_CPG_Company_Id__c).Name;
                    thisCompanyMerge.MergeFrom_CPG_Company_Name__c = CKAIDToAccountMap.get(
                            thisCompanyMerge.MergeFrom_CPG_Company_Id__c
                        )
                        .Name;
                    thisCompanyMerge.MergeTo_CPG_Company_Name__c = CKAIDToAccountMap.get(
                            thisCompanyMerge.MergeTo_CPG_Company_Id__c
                        )
                        .Name;
                    thisCompanyMerge.Status__c = 'Success';
                } else {
                    for (Database.Error err : res.getErrors()) {
                        // Write each error to the debug output
                        thisCompanyMerge.Exception__c = (thisCompanyMerge.Exception__c + err).left(255);
                    }
                }
            }
        }
    }
}