<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Faculty</title>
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
                <h2>Edit Course</h2>
            </header>

            <section class="add-room-section">
                <%
                    // Database connection setup
                    String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                    String dbUser = "root";
                    String dbPass = "20Sept@2003";
                    Connection conn = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;
                    String courseName = request.getParameter("courseName");
                    String name = "";
                    int credits = 0;
                    
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

                        // Fetch course details
                        String sql = "SELECT * FROM courses WHERE name = ?";
                        pstmt = conn.prepareStatement(sql);
                        pstmt.setString(1, courseName);
                        rs = pstmt.executeQuery();
                        
                        if (rs.next()) {
                            name = rs.getString("name");
                            credits = rs.getInt("credits");
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    } finally {
                        if (rs != null) try { rs.close(); } catch (Exception e) { }
                        if (pstmt != null) try { pstmt.close(); } catch (Exception e) { }
                        if (conn != null) try { conn.close(); } catch (Exception e) { }
                    }
                %>

                <form action="editCourseServlet" method="post">
                    <input type="hidden" name="originalName" value="<%= courseName %>">
                    
                    <label for="name">Course Name:</label>
                    <input type="text" id="name" name="name" value="<%= name %>" required><br><br>

                    <label for="credits">Credits:</label>
                    <input type="number" id="credits" name="credits" value="<%= credits %>" required><br><br>

                    <button type="submit" class="generate-btn">Save Changes</button>
                </form>
            </section>
        </main>
    </div>
</body>
</html>

