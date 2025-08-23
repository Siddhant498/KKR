@RestResource (urlmapping = '/api/REST_MunichRE_REE/*')
global with sharing class REST_MunichRE_REE {
    @HttpPatch
    global static String saveMunichREReport(String dealid, String munichre_report_availability_dt ){
        RestRequest req = RestContext.request;
        String convertdate1 = munichre_report_availability_dt.left(19);
        Datetime formatdate = (Datetime)(convertdate1.contains('T')?(Datetime)JSON.deserialize('"' + convertdate1 + '"' ,Datetime.class) : DateTime.valueof(convertdate1));
        String response = '';
        Deal_Aux__c dealauxtoupdate = [SELECT id, Munich_RE_Report_Availability__c FROM Deal_Aux__c WHERE Deal__c = :dealid LIMIT 1];
        try {
            dealauxtoupdate.Munich_RE_Report_Availability__c = formatdate;
            update dealauxtoupdate;
            response = 'Successfully updated with date ===> ' + formatdate;
        } catch (Exception e){
            response = e.getMessage();
        }
        return response;
    }
}