public class KCSMockInterfaceOverride extends KCSMockInterface{
    final List<SObject> objectList;

    public KCSMockInterfaceOverride(List<SObject> mockRecords){
        this.objectList = mockRecords;
    }

    public override List<SObject> passThrough(List<SObject> records){
        return objectList;
    }
}