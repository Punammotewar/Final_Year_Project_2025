import java.util.*;

public class ResourceTracker {
    private static ResourceTracker instance;
    private Map<String, Set<String>> teacherAssignments; // key: "day-slot", value: set of teacher IDs
    private Map<String, Set<String>> roomAssignments;   // key: "day-slot", value: set of room IDs
    
    private ResourceTracker() {
        teacherAssignments = new HashMap<>();
        roomAssignments = new HashMap<>();
    }
    
    public static synchronized ResourceTracker getInstance() {
        if (instance == null) {
            instance = new ResourceTracker();
        }
        return instance;
    }
    
    public boolean isTeacherAvailable(String teacherId, int day, int slot) {
        String key = day + "-" + slot;
        return !teacherAssignments.getOrDefault(key, new HashSet<>()).contains(teacherId);
    }
    
    public boolean isRoomAvailable(String roomId, int day, int slot) {
        String key = day + "-" + slot;
        return !roomAssignments.getOrDefault(key, new HashSet<>()).contains(roomId);
    }
    
    public void reserveTeacher(String teacherId, int day, int slot) {
        String key = day + "-" + slot;
        teacherAssignments.computeIfAbsent(key, k -> new HashSet<>()).add(teacherId);
    }
    
    public void reserveRoom(String roomId, int day, int slot) {
        String key = day + "-" + slot;
        roomAssignments.computeIfAbsent(key, k -> new HashSet<>()).add(roomId);
    }
    
    public void clearAll() {
        teacherAssignments.clear();
        roomAssignments.clear();
    }
}