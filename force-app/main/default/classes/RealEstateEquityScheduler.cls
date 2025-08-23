public class RealEstateEquityScheduler implements Schedulable {
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new RealEstateEquityBatch());
    }
}