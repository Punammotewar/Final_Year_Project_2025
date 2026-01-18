import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import java.lang.reflect.Type;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;

public class Timetable {
    private Pair[][] slots;
    private static final int DAYS = 5; // Monday to Friday
    private static final int SLOTS_PER_DAY = 8;
    public static final String[] TIME_SLOTS = {
        "11:00 AM - 12:00 PM",
        "12:00 PM - 1:00 PM",
        "1:00 PM - 1:15 PM (Break)",
        "1:15 PM - 2:15 PM",
        "2:15 PM - 3:15 PM",
        "3:15 PM - 3:45 PM (Break)",
        "3:45 PM - 4:45 PM",
        "4:45 PM - 5:45 PM"
    };
    private Map<String, Integer> subjectCredits;
    private Map<String, Integer> roomCapacities;
    private Map<String, String> assignedFaculty;
    private Map<String, String> assignedPracticalFaculty;
    private Map<String, String> subjectTypes;
    private static final int[] COMPULSORY_PRACTICAL_SLOTS = {0, 3, 6};

    private static class Pair {
        String value;
        Pair(String value) {
            this.value = value;
        }
    }

    public Timetable(List<String> subjects, List<String> practicals, Map<String, Integer> subjectSlots,
            Map<String, Integer> practicalSlots, Map<String, List<String>> practicalBatches,
            Map<String, String> subjectTypes, Map<String, String> practicalTypes,
            List<String> rooms, List<String> labs, Map<String, Integer> subjectCredits,
            Map<String, Integer> roomCapacities, Map<String, String> assignedFaculty,
            Map<String, String> assignedPracticalFaculty, String department,
            String sessionType, int year, int semester, String[][] previousTimetable1,
            String[][] previousTimetable2) throws SQLException {
        this.subjectCredits = subjectCredits;
        this.roomCapacities = roomCapacities;
        this.assignedFaculty = assignedFaculty;
        this.assignedPracticalFaculty = assignedPracticalFaculty;
        this.subjectTypes = subjectTypes;
        slots = new Pair[DAYS][SLOTS_PER_DAY];
        initializeTimetable(subjects, practicals, subjectSlots, practicalSlots, practicalBatches, 
                          subjectTypes, practicalTypes, rooms, labs, department, 
                          sessionType, year, semester, previousTimetable1, previousTimetable2);
        addBreakSlots();
    }

    private void initializeTimetable(List<String> subjects, List<String> practicals,
            Map<String, Integer> subjectSlots, Map<String, Integer> practicalSlots,
            Map<String, List<String>> practicalBatches, Map<String, String> subjectTypes,
            Map<String, String> practicalTypes, List<String> rooms, List<String> labs,
            String department, String sessionType, int year, int semester, 
            String[][] previousTimetable1, String[][] previousTimetable2) throws SQLException {
        Random random = new Random();
        Set<String>[] dailySubjects = new HashSet[DAYS];
        for (int i = 0; i < DAYS; i++) {
            dailySubjects[i] = new HashSet<>();
        }

        List<String> workingSubjects = new ArrayList<>(subjects);
        List<String> workingPracticals = new ArrayList<>(practicals);
        int maxAttempts = 100;
        int attempts = 0;

        // Track batch assignments per practical
        Map<String, Integer> batchAssignmentCounters = new HashMap<>();
        for (String practical : practicals) {
            batchAssignmentCounters.put(practical, 0);
        }

        // Assign practical sessions with proper batch rotation
        while (!workingPracticals.isEmpty() && attempts < maxAttempts) {
            attempts++;
            String practical = workingPracticals.remove(0);
            int assignedSlots = 0;
            int numSlots = practicalSlots.getOrDefault(practical, 0);
            List<String> batches = practicalBatches.get(practical);
            int batchCounter = batchAssignmentCounters.getOrDefault(practical, 0);

            for (int day = 0; day < DAYS; day++) {
                for (int slotIndex = 0; slotIndex < COMPULSORY_PRACTICAL_SLOTS.length; slotIndex++) {
                    if (assignedSlots >= numSlots) break;

                    int slot = COMPULSORY_PRACTICAL_SLOTS[slotIndex];
                    int nextSlot = slot + 1;
                    boolean nextSlotAvailable = nextSlot < SLOTS_PER_DAY && 
                                            !TIME_SLOTS[nextSlot].contains("Break") && 
                                            (slots[day][nextSlot] == null || slots[day][nextSlot].value.equals("Free"));
                    
                    if (slots[day][slot] == null && !dailySubjects[day].contains(practical) && nextSlotAvailable) {
                        String teacher = assignedPracticalFaculty.get(practical);
                        String lab = labs.get(random.nextInt(labs.size()));
                        
                        // Get the current batch (cycling through the list)
                        String batch = batches.get(batchCounter % batches.size());
                        // Replace "All" with "A" for display
                        String displayBatch = batch.equals("All") ? "A" : batch;
                        
                        String practicalInfo = String.format("%s by %s in %s (Batch: %s)", 
                            practical, teacher, lab, displayBatch);
                        
                        if (isValidSlot(day, slot, practical, teacher, lab, previousTimetable1, previousTimetable2)) {
                            slots[day][slot] = new Pair(practicalInfo);
                            dailySubjects[day].add(practical);
                            assignedSlots++;
                            batchCounter++;
                            slots[day][nextSlot] = new Pair("Free");
                            System.out.println("Assigned: " + practicalInfo);
                        }
                    }
                }
            }

            batchAssignmentCounters.put(practical, batchCounter);
            
            if (assignedSlots < numSlots) {
                workingPracticals.add(practical);
            }
        }

        Map<String, List<String>> professionalElectiveGroups = new HashMap<>();
        for (String subject : workingSubjects) {
            if ("Professional Elective".equals(subjectTypes.get(subject))) {
                String record = subjectTypes.get(subject);
                professionalElectiveGroups.computeIfAbsent(record, k -> new ArrayList<>()).add(subject);
            }
        }

        for (Map.Entry<String, List<String>> entry : professionalElectiveGroups.entrySet()) {
            String record = entry.getKey();
            List<String> electives = entry.getValue();
            int numSlots = subjectSlots.getOrDefault(record, 0);
            int assignedSlots = 0;

            while (assignedSlots < numSlots && !electives.isEmpty()) {
                for (int day = 0; day < DAYS; day++) {
                    if (assignedSlots >= numSlots) break;

                    boolean assigned = false;
                    while (!assigned && !electives.isEmpty()) {
                        int slot = getRandomSubjectSlot(random);
                        if (slots[day][slot] == null && !TIME_SLOTS[slot].contains("Break")) {
                            StringBuilder combinedElectives = new StringBuilder();
                            String teacher = null;
                            String room = null;
                            for (String elective : electives) {
                                teacher = assignedFaculty.get(elective);
                                room = rooms.get(random.nextInt(rooms.size()));
                                if (combinedElectives.length() > 0) {
                                    combinedElectives.append(" / ");
                                }
                                combinedElectives.append(elective).append(" by ").append(teacher).append(" in ").append(room);
                            }
                            if (isValidSlot(day, slot, combinedElectives.toString(), teacher, room, previousTimetable1, previousTimetable2)) {
                                slots[day][slot] = new Pair(combinedElectives.toString());
                                dailySubjects[day].addAll(electives);
                                assignedSlots++;
                                assigned = true;
                                workingSubjects.removeAll(electives);
                            }
                        }
                    }
                }
            }
        }

        attempts = 0;
        while (!workingSubjects.isEmpty() && attempts < maxAttempts) {
            attempts++;
            String subject = workingSubjects.remove(0);
            if (!"Professional Elective".equals(subjectTypes.get(subject))) {
                int numSlots = subjectSlots.getOrDefault(subject, 0);
                int assignedSlots = 0;

                while (assignedSlots < numSlots) {
                    for (int day = 0; day < DAYS; day++) {
                        if (assignedSlots >= numSlots) break;

                        boolean assigned = false;
                        while (!assigned) {
                            int slot = getRandomSubjectSlot(random);
                            if (slots[day][slot] == null && !TIME_SLOTS[slot].contains("Break") && !dailySubjects[day].contains(subject)) {
                                String teacher = assignedFaculty.get(subject);
                                String room = rooms.get(random.nextInt(rooms.size()));
                                if (isValidSlot(day, slot, subject, teacher, room, previousTimetable1, previousTimetable2)) {
                                    slots[day][slot] = new Pair(subject + " by " + teacher + " in " + room);
                                    dailySubjects[day].add(subject);
                                    assignedSlots++;
                                    assigned = true;
                                }
                            }
                        }
                    }
                }
                
                if (assignedSlots < numSlots) {
                    workingSubjects.add(subject);
                }
            }
        }

        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                if (slots[i][j] == null) {
                    slots[i][j] = new Pair("Free");
                }
            }
        }
    }

    public void assignOpenElectiveSlots() {
        int openElectiveSlot = 6; // 3:45 PM - 4:45 PM
        for (int day = 1; day < 4; day++) { // Tuesday (1), Wednesday (2), Thursday (3)
            slots[day][openElectiveSlot] = new Pair("Open Elective");
        }
    }

    public void addBreakSlots() {
        for (int i = 0; i < DAYS; i++) {
            slots[i][2] = new Pair("Break"); // 1:00 PM - 1:15 PM
            slots[i][5] = new Pair("Break"); // 3:15 PM - 3:45 PM
        }
    }

    private boolean isValidSlot(int day, int slot, String subject, String teacher, String room,
                                String[][] previousTimetable1, String[][] previousTimetable2) {
        String baseSubject = subject.split(" by ")[0].split(" for batch ")[0];
        
        if (previousTimetable1 != null && previousTimetable1[day][slot] != null) {
            String[] parts = previousTimetable1[day][slot].split(" by | in ");
            if (parts.length >= 3) {
                String prevSubject = parts[0].split(" for batch ")[0];
                String prevTeacher = parts[1];
                String prevRoom = parts[2].split("\\)")[0];
                if (baseSubject.equals(prevSubject) || (teacher != null && teacher.equals(prevTeacher)) || 
                    (room != null && room.equals(prevRoom))) {
                    return false;
                }
            }
        }
        if (previousTimetable2 != null && previousTimetable2[day][slot] != null) {
            String[] parts = previousTimetable2[day][slot].split(" by | in ");
            if (parts.length >= 3) {
                String prevSubject = parts[0].split(" for batch ")[0];
                String prevTeacher = parts[1];
                String prevRoom = parts[2].split("\\)")[0];
                if (baseSubject.equals(prevSubject) || (teacher != null && teacher.equals(prevTeacher)) || 
                    (room != null && room.equals(prevRoom))) {
                    return false;
                }
            }
        }
        return true;
    }

    public static Timetable crossover(Timetable parent1, Timetable parent2, List<String> subjects, List<String> practicals, 
            Map<String, Integer> subjectSlots, Map<String, Integer> practicalSlots, 
            Map<String, List<String>> practicalBatches, Map<String, String> subjectTypes, 
            Map<String, String> practicalTypes, List<String> rooms, List<String> labs, 
            Map<String, Integer> subjectCredits, Map<String, Integer> roomCapacities, 
            Map<String, String> assignedFaculty, Map<String, String> assignedPracticalFaculty, 
            String department, String sessionType, int year, int semester, 
            String[][] previousTimetable1, String[][] previousTimetable2) throws SQLException {
        Timetable child = new Timetable(subjects, practicals, subjectSlots, practicalSlots, practicalBatches, 
                subjectTypes, practicalTypes, rooms, labs, subjectCredits, roomCapacities, 
                assignedFaculty, assignedPracticalFaculty, department, sessionType, year, 
                semester, previousTimetable1, previousTimetable2);
        
        Random random = new Random();
        Set<String>[] dailySubjects = new HashSet[DAYS];
        for (int i = 0; i < DAYS; i++) {
            dailySubjects[i] = new HashSet<>();
        }

        List<String> workingSubjects = new ArrayList<>(subjects);
        List<String> workingPracticals = new ArrayList<>(practicals);

        Map<String, List<String>> professionalElectiveGroups = new HashMap<>();
        for (String subject : workingSubjects) {
            if ("Professional Elective".equals(subjectTypes.get(subject))) {
                String record = subjectTypes.get(subject);
                professionalElectiveGroups.computeIfAbsent(record, k -> new ArrayList<>()).add(subject);
            }
        }

        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                Pair subjectOrPractical = random.nextBoolean() ? parent1.slots[i][j] : parent2.slots[i][j];
                if (subjectOrPractical != null) {
                    String[] parts = subjectOrPractical.value.split(" by | in ");
                    if (parts.length > 0 && !dailySubjects[i].contains(parts[0])) {
                        if (professionalElectiveGroups.containsKey(subjectTypes.get(parts[0]))) {
                            List<String> electives = professionalElectiveGroups.get(subjectTypes.get(parts[0]));
                            StringBuilder combinedElectives = new StringBuilder();
                            String teacher = null;
                            String room = null;
                            for (String elective : electives) {
                                teacher = assignedFaculty.get(elective);
                                room = rooms.get(random.nextInt(rooms.size()));
                                if (combinedElectives.length() > 0) {
                                    combinedElectives.append(" / ");
                                }
                                combinedElectives.append(elective).append(" by ").append(teacher).append(" in ").append(room);
                            }
                            child.slots[i][j] = new Pair(combinedElectives.toString());
                            dailySubjects[i].addAll(electives);
                            workingSubjects.removeAll(electives);
                        } else {
                            child.slots[i][j] = subjectOrPractical;
                            dailySubjects[i].add(parts[0]);
                            workingSubjects.remove(parts[0]);
                        }
                    }
                }
            }
        }

        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                if (child.slots[i][j] != null && practicals.contains(child.slots[i][j].value.split(" by ")[0])) {
                    int nextSlot = j + 1;
                    if (nextSlot < SLOTS_PER_DAY && !TIME_SLOTS[nextSlot].contains("Break")) {
                        child.slots[i][nextSlot] = new Pair("Free");
                    }
                }
            }
        }

        return child;
    }

    public void mutate(List<String> subjects, List<String> practicals, List<String> rooms, List<String> labs, 
            Map<String, String> subjectTypes) {
        Random random = new Random();
        
        List<String> workingSubjects = new ArrayList<>(subjects);
        List<String> workingPracticals = new ArrayList<>(practicals);

        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                if (random.nextDouble() < 0.01) {
                    if (slots[i][j] != null && practicals.contains(slots[i][j].value.split(" by ")[0])) {
                        int newDay = random.nextInt(DAYS);
                        int newSlot = COMPULSORY_PRACTICAL_SLOTS[random.nextInt(COMPULSORY_PRACTICAL_SLOTS.length)];
                        int nextNewSlot = newSlot + 1;
                        
                        if (newSlot < SLOTS_PER_DAY-1 && 
                            !TIME_SLOTS[nextNewSlot].contains("Break") && 
                            (slots[newDay][nextNewSlot] == null || slots[newDay][nextNewSlot].value.equals("Free"))) {
                            
                            int oldNextSlot = j + 1;
                            if (oldNextSlot < SLOTS_PER_DAY && 
                                slots[i][oldNextSlot] != null && 
                                slots[i][oldNextSlot].value.equals("Free")) {
                                slots[i][oldNextSlot] = new Pair("Free");
                            }
                            
                            slots[newDay][newSlot] = slots[i][j];
                            slots[i][j] = new Pair("Free");
                            slots[newDay][nextNewSlot] = new Pair("Free");
                        }
                    }
                    else if (slots[i][j] != null && slots[i][j].value.contains(" / ")) {
                        String[] parts = slots[i][j].value.split(" / ");
                        String record = subjectTypes.get(parts[0].split(" by ")[0]);

                        int newDay = random.nextInt(DAYS);
                        int newSlot = getRandomSubjectSlot(random);
                        if (slots[newDay][newSlot] == null && !TIME_SLOTS[newSlot].contains("Break")) {
                            slots[newDay][newSlot] = new Pair(slots[i][j].value);
                            slots[i][j] = new Pair("Free");
                        }
                    } else {
                        if (!workingSubjects.isEmpty() || !workingPracticals.isEmpty()) {
                            String subjectOrPractical;
                            if (random.nextBoolean() && !workingPracticals.isEmpty()) {
                                subjectOrPractical = workingPracticals.remove(0);
                            } else if (!workingSubjects.isEmpty()) {
                                subjectOrPractical = workingSubjects.remove(0);
                            } else {
                                continue;
                            }
                            
                            String teacher = assignedPracticalFaculty.getOrDefault(subjectOrPractical, 
                                    assignedFaculty.get(subjectOrPractical));
                            String room;
                            if (practicals.contains(subjectOrPractical)) {
                                boolean isCompulsorySlot = false;
                                for (int slot : COMPULSORY_PRACTICAL_SLOTS) {
                                    if (j == slot) {
                                        isCompulsorySlot = true;
                                        break;
                                    }
                                }
                                if (!isCompulsorySlot) continue;
                                room = labs.get(random.nextInt(labs.size()));
                            } else {
                                room = rooms.get(random.nextInt(rooms.size()));
                            }
                            slots[i][j] = new Pair(subjectOrPractical + " by " + teacher + " in " + room);
                        }
                    }
                }
            }
        }
    }

    public int getFitness() {
        int fitness = 0;
        Set<String> teacherSlots = new HashSet<>();
        Set<String> roomSlots = new HashSet<>();
        Map<String, Integer> subjectDistribution = new HashMap<>();

        Map<String, Set<String>> professionalElectiveGroups = new HashMap<>();
        for (Map.Entry<String, String> entry : subjectTypes.entrySet()) {
            String subject = entry.getKey();
            String type = entry.getValue();
            if ("Professional Elective".equals(type)) {
                String record = subjectTypes.get(subject);
                professionalElectiveGroups.computeIfAbsent(record, k -> new HashSet<>()).add(subject);
            }
        }

        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                if (slots[i][j] == null || TIME_SLOTS[j].contains("Break") || slots[i][j].value.equals("Free")) {
                    continue;
                }

                String[] parts = slots[i][j].value.split(" by | in ");
                String subjectOrPractical = parts[0].split(" for batch ")[0];
                String teacher = parts[1];
                String room = parts[2].split(" for batch ")[0].split("\\)")[0];
                String slot = i + "-" + j;

                if (professionalElectiveGroups.containsKey(subjectTypes.get(subjectOrPractical))) {
                    Set<String> electives = professionalElectiveGroups.get(subjectTypes.get(subjectOrPractical));
                    if (!slots[i][j].value.contains(" / ")) {
                        fitness -= 20;
                    } else {
                        fitness += 10;
                    }
                }

                if (!teacherSlots.add(teacher + "-" + slot)) {
                    fitness -= 10;
                } else {
                    fitness += 5;
                }

                int roomCapacity = getMapValue(roomCapacities, room);
                int subjectOrPracticalCredit = getMapValue(subjectCredits, subjectOrPractical);
                if (roomCapacity < subjectOrPracticalCredit) {
                    fitness -= 5;
                } else {
                    fitness += 2;
                }

                if (!roomSlots.add(room + "-" + slot)) {
                    fitness -= 10;
                } else {
                    fitness += 5;
                }

                if (j > 0 && slots[i][j - 1] != null && slots[i][j - 1].value.startsWith(subjectOrPractical)) {
                    fitness -= 5;
                }

                subjectDistribution.put(subjectOrPractical, 
                    subjectDistribution.getOrDefault(subjectOrPractical, 0) + 1);
            }
        }

        for (Map.Entry<String, Integer> entry : subjectDistribution.entrySet()) {
            int frequency = entry.getValue();
            if (frequency > DAYS) {
                fitness -= (frequency - DAYS) * 2;
            } else {
                fitness += frequency;
            }
        }

        return fitness;
    }

    private int getRandomSubjectSlot(Random random) {
        int[] subjectSlots = {0, 1, 3, 4, 6, 7};
        return subjectSlots[random.nextInt(subjectSlots.length)];
    }

    private int getMapValue(Map<String, Integer> map, String key) {
        Integer value = map.get(key);
        return (value != null) ? value : 0;
    }

    public String[][] getSlots() {
        String[][] stringSlots = new String[DAYS][SLOTS_PER_DAY];
        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                stringSlots[i][j] = slots[i][j].value;
            }
        }
        return stringSlots;
    }

    public String getSlot(int day, int slot) {
        return slots[day][slot].value;
    }

    public void printTimetable() {
        System.out.println("Timetable:");
        for (int i = 0; i < DAYS; i++) {
            System.out.println("Day " + (i + 1) + ":");
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                System.out.print(TIME_SLOTS[j] + " - ");
                if (TIME_SLOTS[j].contains("Break")) {
                    System.out.println("Break");
                } else if (slots[i][j] != null) {
                    // Replace "All" with "A" in the output
                    String displayValue = slots[i][j].value.replace("(Batch: All)", "(Batch: A)");
                    System.out.println(displayValue);
                } else {
                    System.out.println("Free");
                }
            }
            System.out.println();
        }
    }

    public String toJson() {
        Gson gson = new Gson();
        return gson.toJson(this.getSlots());
    }

    public static Timetable fromJson(String json) {
        Gson gson = new Gson();
        Type timetableType = new TypeToken<String[][]>() {}.getType();
        String[][] slots = gson.fromJson(json, timetableType);
        Timetable timetable = new Timetable();
        timetable.setSlots(slots);
        return timetable;
    }

    private Timetable() {
        this.slots = new Pair[DAYS][SLOTS_PER_DAY];
    }

    public void setSlots(String[][] slots) {
        for (int i = 0; i < DAYS; i++) {
            for (int j = 0; j < SLOTS_PER_DAY; j++) {
                this.slots[i][j] = new Pair(slots[i][j]);
            }
        }
    }
}