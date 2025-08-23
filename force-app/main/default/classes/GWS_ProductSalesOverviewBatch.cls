/*********************************************************************************************
* @description       : Batch class to update the FA_Product_Sales__c Values.
* 
* Test Class: GWS_ProductSalesOverviewBatchTest
* Date          by                               
* 08-07-2025   Ness Digital Engineering   -    PLUS-4444 - Update Bulk Product Sales Overview records based on Company, Advisor, Product
*/

public class GWS_ProductSalesOverviewBatch implements Database.Batchable<sObject>,Database.Stateful,Schedulable {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Company_Platform__c, Advisor__c, Product__c FROM FA_Product_Sales__c';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<FA_Product_Sales__c> productSalesList) {
        List<FA_Product_Sales__c> toUpdateList = new List<FA_Product_Sales__c>();
        Set<Id> companyIds = new Set<Id>();
        Set<Id> advisorIds = new Set<Id>();
        Set<Id> productIds = new Set<Id>();

        for (FA_Product_Sales__c rec : productSalesList) {
            companyIds.add(rec.Company_Platform__c);
            advisorIds.add(rec.Advisor__c);
            productIds.add(rec.Product__c);
        }

        // Create maps for each metric grouped by composite key
        Map<String, Decimal> salesMap = new Map<String, Decimal>();
        Map<String, Decimal> pipelineMap = new Map<String, Decimal>();
        Map<String, Decimal> unfundedMap = new Map<String, Decimal>();
        Map<String, Decimal> booksOutDollarMap = new Map<String, Decimal>();
        Map<String, Decimal> booksOutNumberMap = new Map<String, Decimal>();
        Map<String, Decimal> booksInDollarMap = new Map<String, Decimal>();
        Map<String, Decimal> booksInNumberMap = new Map<String, Decimal>();
        Map<String, Decimal> tradeYTDAmountMap = new Map<String, Decimal>();
        Map<String, Decimal> booksOutYTDDollarMap = new Map<String, Decimal>();
        Map<String, Decimal> booksOutYTDNumberMap = new Map<String, Decimal>();
        Map<String, Decimal> booksInYTDDollarMap = new Map<String, Decimal>();
        Map<String, Decimal> booksInYTDNumberMap = new Map<String, Decimal>();

        // Fetch and aggregate Trade__c data
        List<Trade__c> tradesList = [
            SELECT Advisor__c, Fund_Product__c, Company_Platform__c, Amount__c, YTD__c
            FROM Trade__c
            WHERE Company_Platform__c IN :companyIds
              AND Advisor__c IN :advisorIds
              AND Fund_Product__c IN :productIds
              AND Trade_Type__c IN ('Sale', 'Sale Cancellation', 'Sale Timer Cancel')
        ];
        for (Trade__c trade : tradesList) {
            System.debug('Amount===== '+trade.Amount__c);
            String key = trade.Company_Platform__c + '-' + trade.Advisor__c + '-' + trade.Fund_Product__c;
            Decimal existing = salesMap.containsKey(key) ? salesMap.get(key) : 0;
            salesMap.put(key, existing + (trade.Amount__c != null ? trade.Amount__c : 0));
            if(trade.YTD__c){
                Decimal existingSalesYTD = tradeYTDAmountMap.containsKey(key) ? tradeYTDAmountMap.get(key) : 0;
                tradeYTDAmountMap.put(key, existingSalesYTD + (trade.Amount__c != null ? trade.Amount__c : 0));
            }
        }
		System.debug('salesMap====='+salesMap);
        System.debug('tradeYTDAmountMap====='+tradeYTDAmountMap);
        // Fetch and aggregate Opportunity data
        List<Opportunity> oppList = [
            SELECT Amount, Establish_Unfunded_Amount__c, AccountId, Primary_Advisor__c, CT_PE__Fund__c
            FROM Opportunity
            WHERE AccountId IN :companyIds
              AND Primary_Advisor__c IN :advisorIds
              AND CT_PE__Fund__c IN :productIds
              AND IsClosed = FALSE
        ];
        for (Opportunity opp : oppList) {
            String key = opp.AccountId + '-' + opp.Primary_Advisor__c + '-' + opp.CT_PE__Fund__c;

            Decimal pipelineExisting = pipelineMap.containsKey(key) ? pipelineMap.get(key) : 0;
            pipelineMap.put(key, pipelineExisting + (opp.Amount != null ? opp.Amount : 0));

            Decimal unfundedExisting = unfundedMap.containsKey(key) ? unfundedMap.get(key) : 0;
            unfundedMap.put(key, unfundedExisting + (opp.Establish_Unfunded_Amount__c != null ? opp.Establish_Unfunded_Amount__c : 0));
        }

        // Fetch and aggregate Books_Out__c data
        List<Books_Out__c> booksList = [
            SELECT Advisor__c, Product__c, Company__c, Most_Recent__c,
                   Amount__c, Books_In_Running_Total__c, No_of_Books__c, No_of_Books_In__c, 
            	   Data_is_YTD__c, Net_Change_Amount__c, Net_Change__c, 
            	   Books_In_Net_Change_Amount__c, Books_In_Net_Change__c
            FROM Books_Out__c
            WHERE Company__c IN :companyIds
              AND Advisor__c IN :advisorIds
              AND Product__c IN :productIds
              AND Most_Recent__c = TRUE
        ];
        for (Books_Out__c book : booksList) {
            String key = book.Company__c + '-' + book.Advisor__c + '-' + book.Product__c;

            booksOutDollarMap.put(key, booksOutDollarMap.containsKey(key) ? booksOutDollarMap.get(key) + (book.Amount__c != null ? book.Amount__c : 0) : (book.Amount__c != null ? book.Amount__c : 0));
            booksOutNumberMap.put(key, booksOutNumberMap.containsKey(key) ? booksOutNumberMap.get(key) + (book.No_of_Books__c != null ? book.No_of_Books__c : 0) : (book.No_of_Books__c != null ? book.No_of_Books__c : 0));
            booksInDollarMap.put(key, booksInDollarMap.containsKey(key) ? booksInDollarMap.get(key) + (book.Books_In_Running_Total__c != null ? book.Books_In_Running_Total__c : 0) : (book.Books_In_Running_Total__c != null ? book.Books_In_Running_Total__c : 0));
            booksInNumberMap.put(key, booksInNumberMap.containsKey(key) ? booksInNumberMap.get(key) + (book.No_of_Books_In__c != null ? book.No_of_Books_In__c : 0) : (book.No_of_Books_In__c != null ? book.No_of_Books_In__c : 0));
            if(book.Data_is_YTD__c){
                booksOutYTDDollarMap.put(key, booksOutYTDDollarMap.containsKey(key) ? booksOutYTDDollarMap.get(key) + (book.Net_Change_Amount__c != null ? book.Net_Change_Amount__c : 0) : (book.Net_Change_Amount__c != null ? book.Net_Change_Amount__c : 0));
                booksOutYTDNumberMap.put(key, booksOutYTDNumberMap.containsKey(key) ? booksOutYTDNumberMap.get(key) + (book.Net_Change__c != null ? book.Net_Change__c : 0) : (book.Net_Change__c != null ? book.Net_Change__c : 0));
                booksInYTDDollarMap.put(key, booksInYTDDollarMap.containsKey(key) ? booksInYTDDollarMap.get(key) + (book.Books_In_Net_Change_Amount__c != null ? book.Books_In_Net_Change_Amount__c : 0) : (book.Books_In_Net_Change_Amount__c != null ? book.Books_In_Net_Change_Amount__c : 0));
                booksInYTDNumberMap.put(key, booksInYTDNumberMap.containsKey(key) ? booksInYTDNumberMap.get(key) + (book.Books_In_Net_Change__c != null ? book.Books_In_Net_Change__c : 0) : (book.Books_In_Net_Change__c != null ? book.Books_In_Net_Change__c : 0));
            }
        }

        // Update FA_Product_Sales__c records
        for (FA_Product_Sales__c rec : productSalesList) {
            String key = rec.Company_Platform__c + '-' + rec.Advisor__c + '-' + rec.Product__c;

            rec.Total_Sales__c = salesMap.containsKey(key) ? salesMap.get(key) : 0;
            rec.Pipeline__c = pipelineMap.containsKey(key) ? pipelineMap.get(key) : 0;
            rec.Total_Est_Unfunded_Amount__c = unfundedMap.containsKey(key) ? unfundedMap.get(key) : 0;
            rec.Total_Books_Out__c = booksOutDollarMap.containsKey(key) ? booksOutDollarMap.get(key) : 0;
            rec.Total_Books_Out_Number__c = booksOutNumberMap.containsKey(key) ? booksOutNumberMap.get(key) : 0;
            rec.Total_Books_In__c = booksInDollarMap.containsKey(key) ? booksInDollarMap.get(key) : 0;
            rec.Total_Books_In_Number__c = booksInNumberMap.containsKey(key) ? booksInNumberMap.get(key) : 0;
            rec.YTD_Sales__c = tradeYTDAmountMap.containsKey(key) ? tradeYTDAmountMap.get(key) : 0;
            rec.YTD_Books_Out_Dollar__c = booksOutYTDDollarMap.containsKey(key) ? booksOutYTDDollarMap.get(key) : 0;
            rec.YTD_Books_Out_Num__c = booksOutYTDNumberMap.containsKey(key) ? booksOutYTDNumberMap.get(key) : 0;
            rec.YTD_Books_In__c = booksInYTDDollarMap.containsKey(key) ? booksInYTDDollarMap.get(key) : 0;
            rec.YTD_Books_In_Number__c = booksInYTDNumberMap.containsKey(key) ? booksInYTDNumberMap.get(key) : 0;

            toUpdateList.add(rec);
        }

        if (!toUpdateList.isEmpty()) {
            try {
                update toUpdateList;
            } catch (DmlException e) {
                System.debug('Error occured while updating Product Sales Overview: ' + e.getMessage());
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
    }
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new GWS_ProductSalesOverviewBatch(), 200);
    }
}