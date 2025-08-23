public class KCSObjectManager {
    static KCSMockInterface mockInstance = new KCSMockInterface();
    public static List<sObject> records(List<sObject> records){
        return mockInstance.passThrough(records);   
    }
    
    @TestVisible static void setMock(KCSMockInterface mock){
        mockInstance = mock;
    }
}