public class RIO_fileUploadAPI {
   
    /*public static void updateErrorinFileUploadObj(Map<Id, String> failedUploads) {
        List<Intake_form_files__c> intakeFilesList = new List<Intake_form_files__c>();
        try {
            for(Intake_form_files__c intakeFile : [SELECT Id, Error__c,Inquiry__c,Document_Id__c 
                                                    FROM Intake_form_files__c Where Id in: failedUploads.keySet()]) {
                intakeFile.Error__c = failedUploads.get(intakeFile.Id);
                intakeFilesList.add(intakeFile);
            }
            if(!intakeFilesList.isEmpty()) {
                Database.update(intakeFilesList, false);
            }
        } catch(Exception ex) {
            RIO_fileUploadAPI.LogWrapper logWrpr = new RIO_fileUploadAPI.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.ERROR, 'Intake form file', ex, 'Error_Log', 'RIO', 'Method Name-updateErrorinFileUploadObj','Apex Controller', intakeFormId, null, null,null);
            RIO_fileUploadAPI.logWrapperList.add(logWrpr);  
        }
    }*/

    public static Map<Id, String> updateURLinFileUploadObj(Map<String, Object> urlUploads) {
        List<Intake_form_files__c> intakeFilesList = new List<Intake_form_files__c>();
        Set<Id> intakeIds = new Set<Id>();
        Map<Id, String> intakeIdDocIdMap = new Map<Id, String>();
        try {
            System.debug('testurlUpload=====>'+urlUploads.keySet());
            
            for(Intake_form_files__c intakeFile : [SELECT Id, File_URL__c, File_URL_Error__c, S3_File_Name__c, Document_Id__c
                                                   FROM Intake_form_files__c Where S3_File_Name__c in: urlUploads.keySet()]) {
                                                       
                                                       System.debug('@@@@URLUpload'+urlUploads.get(intakeFile.S3_File_Name__c).toString());                                      
                                                       intakeFile.File_URL__c = urlUploads.get(intakeFile.S3_File_Name__c).toString();
                                                       intakeFilesList.add(intakeFile);
                                                       intakeIds.add(intakeFile.Id);
                                                       //docIds.add(intakeFile.Document_Id__c);
                                                       intakeIdDocIdMap.put(intakeFile.Id, intakeFile.Document_Id__c);
                                                   }
            if(!intakeFilesList.isEmpty()) {
                update intakeFilesList;
            }
        } catch(Exception ex) {
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.ERROR, 'Intake form file', ex, 'Error_Log', 'RIO', 'Method Name-updateURLinFileUploadObj','Apex Controller', null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
        }
        
        return intakeIdDocIdMap;
    }

    /*public static void deleteFilesonIntakeRecords(Map<Id, Id> intakeFilesMap) {
        
        List<ContentDocumentLink> docLinkList = [SELECT Id, LinkedEntityId 
                                                    FROM ContentDocumentLink 
                                                    WHERE LinkedEntityId in: intakeFilesMap.keySet()];
        try {
            if(!docLinkList.isEmpty()) {
            delete docLinkList;
        }
        List<ContentDocument> cdList = new List<ContentDocument>();
        if(!(intakeFilesMap.values()).isEmpty()) {
            cdList = [SELECT Id FROM ContentDocument WHERE Id in: intakeFilesMap.values()];
        }
        List<Database.DeleteResult> drList = Database.delete(cdList, false);
        } catch (Exception ex) {
            RIO_fileUploadAPI.LogWrapper logWrpr = new RIO_fileUploadAPI.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.ERROR, null, ex, 'Error_Log', 'RIO', 'Method Name-deleteFilesonIntakeRecords','Apex Controller', null, null, null,null);
            RIO_fileUploadAPI.logWrapperList.add(logWrpr);
        }        
        
    }*/
    
   public static Map<String, Object> getDownloadURL(List<String> filenames) {
        
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = null;
        Map<String, Object> resm = null;
        try {
            String accessToken = RIO_AWSFileUploadAPI.getaccesstoken();
            if (accessToken != null && accessToken.length() > 0) {
                RIO_AWSFileUploadAPI.loadCustomsettingMDT('GetSignedURLforDownloadSingleFile');
                Map<String, List<String>> params = new Map<String, List<String>>();
                params.put('files', filenames);
                System.debug(JSON.serialize(params));
                String endPoint = RIO_AWSFileUploadAPI.customSettingMDT.Service_URL__c;
                if (endPoint != null && endPoint != '') {
                    req.setEndpoint(endPoint);
                    req.setMethod('POST');
                    req.setHeader('Authorization', 'Bearer ' + accessToken);
                    req.setBody(JSON.serialize(params));
                    System.debug('req: ' + req);
                    System.debug('req.getBody(): ' + req.getBody());
                    res = h.send(req);
                    System.debug('res' + res.toString());
                    if (res != null && res.getBody() != null) {
                        resm = (Map<String, Object>) Json.deserializeUntyped(res.getBody().toString());
                        System.debug(res.getBody().toString());
                    }
                    if (res != null && res.getStatusCode() == 200) {
                        KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getDownloadURL', 'Apex Controller',null, 'Request body: ' + req.getBody().toString() + ' Request header: ' + req.toString(), 'Response : ' + (resm != null ? resm.toString() : 'null'), res.getStatusCode());
                        KKRLogger.logWrapperList.add(logWrpr);
                        return resm;
                    } else {
                        KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getDownloadURL', 'Apex Controller',null, 'Request body: ' + req.getBody().toString() + ' Request header: ' + req.toString(), 'Response : ' + (resm != null ? resm.toString() : 'null'), (res != null ? res.getStatusCode() : -1));
                        KKRLogger.logWrapperList.add(logWrpr);
                    }
                }
            }
        } catch (Exception ex) {
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.ERROR, 'Intake form file', ex, 'Error_Log', 'RIO', 'Method Name-getDownloadURL', 'Apex Controller',null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
        }
        return new Map<String, Object>();
    }
    
     public static string startZipCreationJob(List<String> file) {
        Http h = new Http();
        HttpRequest req;
        HttpResponse res;
        Map<String, object> resm;
        try{  
            Map<String, List<String>> params = new Map<String, List<String>>();
            params.put('files', file);
            system.debug(JSON.serialize(params));
            RIO_AWSFileUploadAPI.loadCustomsettingMDT('GetJOBIDforMultiplefiles');
            String endPoint = RIO_AWSFileUploadAPI.customSettingMDT.Service_URL__c;
            //String endPoint = 'https://o0mmq0ft61.execute-api.us-east-1.amazonaws.com/prod/poc/download-as-zip';
            req = new HttpRequest();
            req.setEndpoint(endPoint);
            req.setMethod('POST');
            String accessToken=RIO_AWSFileUploadAPI.getaccesstoken();
            if(accessToken != null && accessToken.length() > 0){
                System.debug('accessToken=====>'+accessToken);
                req.setHeader('Authorization', 'Bearer ' + accessToken);
                req.setBody(JSON.serialize(params));
                system.debug('req: ' + req);
                system.debug('req.getBody(): ' + req.getBody());
                res = h.send(req);
                system.debug('res'+res.toString());
                system.debug(res.getBody().tostring());
                if(res.getStatusCode() == 200){
                    KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.INFO,  'Intake form file', null, 'API', 'RIO', 'Method Name-startZipCreationJob','Apex Controller', null,'Request body: '+req.getBody().tostring()+' Request header: '+req.toString(), 'Response : '+res.getBody().tostring(),res.getStatusCode());
                    KKRLogger.logWrapperList.add(logWrpr);
                    return res.getBody().tostring();
                    
                } else{
                    KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-startZipCreationJob','Apex Controller',null, 'Request body: '+req.getBody().tostring()+' Request header: '+req.toString(), 'Response : '+res.getBody().tostring(), res.getStatusCode());
                    KKRLogger.logWrapperList.add(logWrpr);
                }
            }
        } catch (Exception ex) {
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.ERROR, 'Intake form file', ex, 'Error_Log', 'RIO', 'Method Name-startZipCreationJob','Apex Controller',null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
        }
        return null;
        
    }
    
    public static string getDownloadFileZip(list<string> fileNames,string jobId){
        Http h = new Http();
        HttpRequest req;
        HttpResponse res;
        Map<String, Object> resm;
        try{
            Map<String, List<String>> params = new Map<String, List<String>>();
            Map<String, String> param = new Map<String, String>();
           	RIO_AWSFileUploadAPI.loadCustomsettingMDT('GetJOBIDforMultiplefiles');
            String endPoint = RIO_AWSFileUploadAPI.customSettingMDT.Service_URL__c;
            string accT = RIO_AWSFileUploadAPI.getaccesstoken();
            system.debug('@@@HymaaccT '+accT);
            if(accT != null && accT.length() > 0){
                if(jobId != ''){
                    param.put('jobId', jobId);
                }
                else{
                    params.put('files', filenames);
                }
                
                system.debug(JSON.serialize(params));
                req = new HttpRequest();
                req.setEndpoint(endPoint);//https://o0mmq0ft61.execute-api.us-east-1.amazonaws.com/prod/poc/download-as-zip');
                req.setMethod('POST');
                req.setHeader('Authorization', 'Bearer ' + accT);
                if(jobId != ''){
                    req.setBody(JSON.serialize(param));
                }
                else{
                    req.setBody(JSON.serialize(params));
                }
                
                system.debug('req: ' + req);
                system.debug('req.getBody(): ' + req.getBody());
                res = h.send(req);
                system.debug('res'+res.toString());
                system.debug(res.getBody().tostring());
                if(res.getStatusCode() == 200){
                    string resData = res.getBody().tostring();
                    if(resData.containsIgnoreCase('status') && !resData.containsIgnoreCase('pending')){
                        KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.INFO,  'Intake form file', null, 'API', 'RIO', 'Method Name-getDownloadFileZip','Apex Controller', null,'Request body: '+req.getBody().tostring()+' Request header: '+req.toString(),'Response : '+res.getBody().tostring(),res.getStatusCode());
                        KKRLogger.logWrapperList.add(logWrpr);
                    }   
                    return resData;
                    
                } else{
                    KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getDownloadFileZip','Apex Controller',null, 'Request body: '+req.getBody().tostring()+' Request header: '+req.toString(), 'Response : '+res.getBody().tostring(), res.getStatusCode());
                    KKRLogger.logWrapperList.add(logWrpr);
                }
            }
            
        } catch (Exception ex) {
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_fileUploadAPI', KKRLogger.Level.ERROR, 'Intake form file', ex, 'Error_Log', 'RIO', 'Method Name-getDownloadFileZip','Apex Controller',null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
        }
        return null;
        
    }

}