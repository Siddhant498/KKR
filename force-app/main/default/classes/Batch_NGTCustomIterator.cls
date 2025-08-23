public with sharing class Batch_NGTCustomIterator implements Iterator<Object> {

    private List<Object> extAccounts;
    private Integer currentIndex;

    public Batch_NGTCustomIterator(List<Object> extAccounts) {
        this.extAccounts = extAccounts;
        this.currentIndex = 0;
    }

    public Boolean hasNext(){
        return currentIndex < extAccounts.size();
    }

    public Object next(){
        Object extRecord;
        if(hasNext()){
            extRecord = extAccounts[currentIndex++];
        }else{
            System.debug('Iterator has no more elements.');
        }
        return extRecord;
    }
}