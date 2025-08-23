public class CompletedMAToastController {
	@AuraEnabled
    public static Integer findMAFees(Id get_dealid){
        Integer maFlag = 0;
        Integer returnFlag = 0;
        Date initiationDate = Date.valueOf(System.Label.MA_Fee_ReminderEmail_Initiation_Date);
        
        try{
            CT_PE__Project__c dealinquestion = [SELECT CT_PE__Status__c, Date_Closed__c, Date_Signed__c, Date_of_Divestiture__c, MA_Fee_Status__c FROM CT_PE__Project__c WHERE id = :get_dealid LIMIT 1];
            List<M_A_Fee__c> countFeeEx = [SELECT id, Status_Stamp__c, Deal__r.CT_PE__Status__c, Deal__r.MA_Fee_Status__c FROM M_A_Fee__c WHERE Deal__c = :get_dealid];
            //check if deal is before initiation date
            if (dealinquestion.CT_PE__Status__c == 'Ex-Portfolio' && dealinquestion.Date_of_Divestiture__c < initiationDate){
                returnflag = 1;
            }
            else if (dealinquestion.CT_PE__Status__c == 'Portfolio' && dealinquestion.Date_Closed__c < initiationDate){
                returnflag = 1;
            }
            else if (dealinquestion.CT_PE__Status__c == 'Completed' && dealinquestion.Date_Signed__c < initiationDate){
                returnflag = 1;
            }
            else if (dealinquestion.MA_Fee_Status__c == 'No Fee Paid'){
                returnflag = 1;
            }
            //check ma fee status stamp for ex-port
            for (M_A_Fee__c objMAfee : countFeeEx){
                if (objMAfee.Deal__r.CT_PE__Status__c == 'Ex-Portfolio' && objMAfee.Status_Stamp__c == 'Ex-Portfolio'){
                    maFlag = 1;
                }
                else if (objMAfee.Deal__r.CT_PE__Status__c == 'Ex-Portfolio' && objMAfee.Status_Stamp__c != 'Ex-Portfolio'){
                    maFlag = 0;
                }
                else if (objMAfee.Deal__r.CT_PE__Status__c == 'Portfolio' || objMAfee.Deal__r.CT_PE__Status__c == 'Completed'){
                    maFlag = 1;
                }
                else
                    maFlag = 0;
            }
            if (returnFlag > maFlag){
                maFlag = 1;
            }
        } catch(System.QueryException e){
        }
        return maFlag;
    }
    @AuraEnabled
    public static Boolean noMAFeesPaid(Id get_dealid){
        try{
            CT_PE__Project__c dealMA = [SELECT MA_Fee_Status__c FROM CT_PE__Project__c WHERE id = :get_dealid LIMIT 1];
            dealMA.MA_Fee_Status__c = 'No Fee Paid';
            update dealMA;
        } catch(System.QueryException e){
        }
        return true;
    }
}