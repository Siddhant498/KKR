public with sharing class AccountHandler {
    public void handleUpdateDealCuratedStatus(List<Account> lstNew, Map<Id, Account> mapOld) {
        Set<Id> setAccountId = new Set<Id> ();
        for(Account objNew : lstNew) {
            Account objOld = mapOld.get(objNew.Id);
            if(objOld.Interest_Level__c != objNew.Interest_Level__c) {
                setAccountId.add(objNew.Id);
            }
        }
        if(!setAccountId.isEmpty()) {
            Database.executeBatch(new BatchApex_Deal_UpdateCuratedStatus(setAccountId));
        }
    }
}