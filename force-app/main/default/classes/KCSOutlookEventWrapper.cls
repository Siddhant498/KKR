public class KCSOutlookEventWrapper {
    public List<Attendee> requiredAttendees {get; set;}
    public List<Attendee> optionalAttendees {get; set;}

    public class Attendee {
        public String email {get; set;}
    }

}