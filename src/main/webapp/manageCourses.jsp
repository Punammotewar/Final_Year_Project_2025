<%@ page import="java.sql.Connection, java.sql.DriverManager, java.sql.ResultSet, java.sql.Statement" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Courses</title>
    <link rel="stylesheet" href="css/manageStyles.css">


</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp" class="active">Courses</a></li>
                <li><a href="manageFaculty.jsp">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Manage Courses</h2>
            </header>

            <!-- Add New Course Section -->
            <section class="add-room-section">
                <h4>Add New Course</h4>
                <form action="addCourseServlet" method="post">
                    <label for="name">Name:</label>
                    <input type="text" id="name" name="name" required><br><br>

                    <label for="credits">Credits:</label>
                    <input type="number" id="credits" name="credits" required><br><br>

                    <button type="submit" class="generate-btn">Add Course</button>
                </form>
            </section>

            <!-- Courses List Section -->
            <section class="room-section">
                <h4 style="font-size: 20px; color: #2C3E50;">Courses List</h4>
                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Credits</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            // Database connection setup
                            String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                            String dbUser = "root";
                            String dbPass = "20Sept@2003";
                            Connection conn = null;
                            Statement stmt = null;
                            ResultSet rs = null;
                            
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();
                                
                                // Fetch course data
                                rs = stmt.executeQuery("SELECT * FROM courses");
                                
                                while (rs.next()) {
                                    String courseName = rs.getString("name");
                                    int credits = rs.getInt("credits");
                        %>
                        <tr>
                            <td><%= courseName %></td>
                            <td><%= credits %></td>
                            <td>
                                <a href="editCourse.jsp?courseName=<%= courseName %>">Edit</a> |
                                <a href="deleteCourseServlet?courseName=<%= courseName %>" onclick="return confirm('Are you sure you want to delete this course?')">Delete</a>
                            </td>
                        </tr>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rs != null) try { rs.close(); } catch (Exception e) { }
                                if (stmt != null) try { stmt.close(); } catch (Exception e) { }
                                if (conn != null) try { conn.close(); } catch (Exception e) { }
                            }
                        %>
                    </tbody>
                </table>
            </section>
        </main>
    </div>
</body>
</html>

