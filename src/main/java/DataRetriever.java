import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.*;

public class DataRetriever {

    public List<String> getSubjects(String department, int semester) {
        List<String> subjects = new ArrayList<>();
        String query = "SELECT subjectName FROM subjects WHERE department = ? AND semester = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, department);
            stmt.setInt(2, semester);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                subjects.add(rs.getString("subjectName"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return subjects;
    }

    public List<String> getPracticalNames(String department, int semester) {
        List<String> practicals = new ArrayList<>();
        String query = "SELECT practicalName FROM practicals WHERE department = ? AND semester = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, department);
            stmt.setInt(2, semester);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                practicals.add(rs.getString("practicalName"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return practicals;
    }

    public List<String> getRooms() {
        List<String> rooms = new ArrayList<>();
        String query = "SELECT name FROM rooms WHERE type = 'Room'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                rooms.add(rs.getString("name"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return rooms;
    }

    public List<String> getLabs() {
        List<String> labs = new ArrayList<>();
        String query = "SELECT name FROM rooms WHERE type = 'Lab'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                labs.add(rs.getString("name"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return labs;
    }

    public List<String> getFaculty() {
        List<String> faculty = new ArrayList<>();
        String query = "SELECT name FROM faculty";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                faculty.add(rs.getString("name"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return faculty;
    }

    public Map<String, Integer> getSubjectCredits() {
        Map<String, Integer> subjectCredits = new HashMap<>();
        String query = "SELECT subjectName, credits FROM subjects";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                subjectCredits.put(rs.getString("subjectName"), rs.getInt("credits"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return subjectCredits;
    }

    public Map<String, Integer> getRoomCapacities() {
        Map<String, Integer> roomCapacities = new HashMap<>();
        String query = "SELECT name, capacity FROM rooms";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                roomCapacities.put(rs.getString("name"), rs.getInt("capacity"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return roomCapacities;
    }

    public Map<String, String> getAssignedFaculty() {
        Map<String, String> assignedFaculty = new HashMap<>();
        String query = "SELECT subjectName, faculty FROM subjects";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                assignedFaculty.put(rs.getString("subjectName"), rs.getString("faculty"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return assignedFaculty;
    }

    public Map<String, String> getAssignedPracticalFaculty() {
        Map<String, String> assignedPracticalFaculty = new HashMap<>();
        String query = "SELECT practicalName, faculty FROM practicals";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                assignedPracticalFaculty.put(rs.getString("practicalName"), rs.getString("faculty"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return assignedPracticalFaculty;
    }

    public List<Map<String, String>> getTimetableForSemesters(String department, List<Integer> semesters) {
        List<Map<String, String>> timetable = new ArrayList<>();
        String query = "SELECT * FROM timetable WHERE department = ? AND semester IN (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, department);
            stmt.setInt(2, semesters.get(0));
            stmt.setInt(3, semesters.get(1));
            stmt.setInt(4, semesters.get(2));
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Map<String, String> entry = new HashMap<>();
                entry.put("day", rs.getString("day"));
                entry.put("time_slot", rs.getString("time_slot"));
                entry.put("subject_or_practical", rs.getString("subject_or_practical"));
                entry.put("faculty", rs.getString("faculty"));
                entry.put("room", rs.getString("room"));
                entry.put("semester", rs.getString("semester"));
                timetable.add(entry);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return timetable;
    }
    
    public Set<String> getOverlappingSemesters() {
        Set<String> overlappingSemesters = new HashSet<>();
        try (Connection conn = DBConnection.getConnection()) {
            String query = "SELECT DISTINCT semester FROM subjects WHERE semester IN (3, 5, 7) " +
                           "UNION " +
                           "SELECT DISTINCT semester FROM subjects WHERE semester IN (4, 6, 8)";
            PreparedStatement stmt = conn.prepareStatement(query);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                overlappingSemesters.add(rs.getString("semester"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return overlappingSemesters;
    }
}