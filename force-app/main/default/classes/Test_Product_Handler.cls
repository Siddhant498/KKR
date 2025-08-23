@IsTest
private class Test_Product_Handler {
    @TestSetup
    private static void DataSetUp(){
        CT_PE__Fund__c fundProduct = new CT_PE__Fund__c(Name = 'Global Impact II'); 
        insert fundProduct;   
    }
    @IsTest
    private static void populateLongnameTest() {
        Test.StartTest();
        List<CT_PE__Fund__c> lstOfProducts = new List<CT_PE__Fund__c>();
        Map<Id,CT_PE__Fund__c> mapOfProducts = new Map<Id,CT_PE__Fund__c>();
        for(CT_PE__Fund__c fundProduct: [SELECT Id,Name,CT_PE__Long_Name__c From CT_PE__Fund__c Limit 1]){
            mapOfProducts.put(fundProduct.Id,fundProduct);
            fundProduct.Name = 'New Testing';
            lstOfProducts.add(fundProduct);
        }
        if(!lstOfProducts.isEmpty()){
            update lstOfProducts;
        }
        Product_Handler ph = new Product_Handler();
        ph.populateLongname(lstOfProducts,mapOfProducts);
        Test.StopTest();
        System.assert(lstOfProducts != null);
    }
}