trigger U_Finaccount_Trigger on CT_PE__Finaccount__c (before insert, before update) {
    private static final string FEATURE_ALL = 'FinAccount.Trigger';

    private static final string FEATURE_TRIGGER_BI = 'FinAccount.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'FinAccount.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'FinAccount.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'FinAccount.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'FinAccount.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'FinAccount.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'FinAccount.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'FinAccount.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    if(Trigger.isBefore && Trigger.isInsert){
        Investment_Handler.maintainTotalCommitmentFields(Trigger.new, null);
    }

    if(Trigger.isBefore && Trigger.isUpdate){
        Investment_Handler.maintainTotalCommitmentFields(Trigger.new, Trigger.oldMap);
    }
}