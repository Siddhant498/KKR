public with sharing class BatchApex_SObjectDML_Job implements Database.Batchable<SObject>, Database.Stateful {
    private String dmlType;
    private List<SObject> lstSObject;
    private FinishCall objFinishCall;

    public BatchApex_SObjectDML_Job(String dmlType, List<SObject> lstSObject, FinishCall objFinishCall) {
        this.dmlType = dmlType;
        this.lstSObject = lstSObject;
        this.objFinishCall = objFinishCall;
    }

    public Iterable<SObject> start(Database.BatchableContext context) {
        return lstSObject;
    }

    public void execute(Database.BatchableContext context, List<SObject> scope) {
        if (dmlType == 'insert' || dmlType == 'update' || dmlType == 'upsert') {
            upsert scope;
        } else if (dmlType == 'delete') {
            delete scope;
        }
    }

    public void finish(Database.BatchableContext context) {
        if (objFinishCall != null) {
            objFinishCall.call();
        }
    }

    public class FinishCall {
        public Callable callableClass;
        public String methodName;
        public Map<String, Object> params;

        public FinishCall(String className, String methodName, Map<String, Object> params) {
            this.callableClass = (Callable) Type.forName(className).newInstance();
            this.methodName = methodName;
            this.params = params;
        }

        public void call() {
            callableClass.call(methodName, params);
        }
    }
}