@isTest 
public class KKRLoggerTest {
    static testMethod void logTest(){
        List<Id> idList = new List<Id>();
        Set<Id> idSet = new Set<Id>();
        //  idList.add('123');
        
        KKRLogger.Level l= KKRLogger.Level.WARN;
        Exception exception1 = new System.MathException();
        exception1.setMessage('my message');     
        
        Database.SaveResult sr = (Database.SaveResult)
            JSON.deserialize('{"success":false,"id":"0013000000abcde"}', Database.SaveResult.class);
        List<Database.SaveResult> saveList = new List<Database.SaveResult>();
        saveList.add(sr);
        
         Database.UpsertResult up = (Database.UpsertResult)
            JSON.deserialize('{"success":false,"id":"0013000000abcde"}', Database.UpsertResult.class);
        List<Database.UpsertResult> upsertList = new List<Database.UpsertResult>();
        upsertList.add(up);
        
        
        /*     List<Database.upsertResult> results =  UpsertAccount.upsertAcc();
for(Database.upsertResult result:results ){
system.assert(result.issuccess());
}  */
        
        
        
        
        Test.startTest();
        
        KKRLogger kol = new KKRLogger();
        kol.Log('className', l,'Transaction', 'appName', 'comments','');
        kol.log('className', l, 'objectName',JSON.serialize(idList),'Transaction', 'RCP','comments', 200, 'status','');
        kol.log('className', l, 'objectName',JSON.serialize(idList),'Transaction', 'RCP','comments', 200, 'status','responseJSON','');

        kol.Log('className', l, 'inJSON','Transaction','appName','comments','');
        kol.Log('className', l, 'message', 'inJSON','Transaction','appName','comments',200,'');
        kol.Log('className','objectName',l,'Transaction','appName', 'comments','');
        kol.Log('className', l, 'objectName', idList,'Transaction', 'appName','comments','');
        kol.Log('className', l, 'objectName', idSet, 'Transaction', 'appName', 'comments','');
        kol.Log('className', exception1 ,'Transaction','appName', 'comments','');
        kol.Log('className', exception1, 'inJSON','Transaction','appName','comments','');
        kol.Log('className', 'objectName', exception1,'Transaction', 'appName', 'comments','');
        kol.Log('className', 'objectName', exception1, 'inJSON','Transaction','appName', 'comments','');
        kol.log('className', 'objectName', saveList,'Transaction','appName','comments','');
        kol.log('className', 'objectName', upsertList,'Transaction','appName','comments','');
        kol.log('className', 'objectName','0013000000abcde', saveList,new List<Database.DeleteResult>(),'Transaction','RCP','comments','');
        
         KKRLogger.logWrapperList.add(new KKRLogger.LogWrapper('className', l, 'objectName', exception1, 'Transaction', 'appName', 'comments', 'componentType', '0013000000abcde', 'requestJson', 'responseJson', 500));
        KKRLogger.processLogWrapperList();
        
        Test.stopTest();
        
    }
    
    
    
}