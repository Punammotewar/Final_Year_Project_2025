<%@ page import="java.sql.Connection, java.sql.DriverManager, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.Statement" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Practical</title>
    <link rel="stylesheet" href="css/manageStyles.css">

</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp" class="active">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Edit Practical</h2>
            </header>

            <section class="add-room-section">
                <%
                    // Database connection setup
                    String dbUrl = "jdbc:mysql://localhost:3306/CollegeTimetable";
                    String dbUser = "root";
                    String dbPass = "20Sept@2003";
                    Connection conn = null;
                    Statement stmt = null;
                    ResultSet rs = null;

                    // Initialize connection to the database
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                    // Initialize variables to store practical details
                    String practicalCode = request.getParameter("practicalCode");
                    String practicalName = "";
                    String department = "";
                    int semester = 0;
                    String faculty = "";

                    try {
                        if (conn != null) {
                            // Query to fetch practical details based on practical code
                            String sql = "SELECT * FROM practicals WHERE practicalCode = ?";
                            PreparedStatement pstmt = conn.prepareStatement(sql);
                            pstmt.setString(1, practicalCode);
                            rs = pstmt.executeQuery();

                            // Set practical details from the database if found
                            if (rs.next()) {
                                practicalName = rs.getString("practicalName");
                                department = rs.getString("department");
                                semester = rs.getInt("semester");
                                faculty = rs.getString("faculty");
                            }
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    } finally {
                        try {
                            if (rs != null) rs.close();
                            if (conn != null) conn.close();
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }

                    // Establish connection for department options (if needed)
                    Connection connDept = null;
                    Statement stmtDept = null;
                    ResultSet rsDept = null;
                    try {
                        connDept = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                        stmtDept = connDept.createStatement();
                        rsDept = stmtDept.executeQuery("SELECT DISTINCT name FROM courses");

                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                    // Establish connection for faculty options
                    Connection connFaculty = null;
                    Statement stmtFaculty = null;
                    ResultSet rsFaculty = null;
                    try {
                        connFaculty = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                        stmtFaculty = connFaculty.createStatement();
                        rsFaculty = stmtFaculty.executeQuery("SELECT DISTINCT name FROM faculty");

                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                %>

                <form action="editPracticalServlet" method="post">
                    <input type="hidden" name="originalPracticalCode" value="<%= practicalCode %>">
                    <label for="practicalCode">Practical Code:</label>
                    <input type="text" id="practicalCode" name="practicalCode" value="<%= practicalCode %>" required><br><br>

                    <label for="practicalName">Practical Name:</label>
                    <input type="text" id="practicalName" name="practicalName" value="<%= practicalName %>" required><br><br>

                    <label for="semester">Semester:</label>
                    <select id="semester" name="semester" required>
                        <option value="">Select Semester</option>
                        <% for (int i = 1; i <= 8; i++) { %>
                        <option value="<%= i %>" <%= (i == semester ? "selected" : "") %>><%= i %></option>
                        <% } %>
                    </select><br><br>

                    <label for="faculty">Faculty:</label>
                    <select id="faculty" name="faculty" required>
                        <option value="">Select Faculty</option>
                        <%
                            try {
                                while (rsFaculty.next()) {
                        %>
                        <option value="<%= rsFaculty.getString("name") %>" <%= (rsFaculty.getString("name").equals(faculty) ? "selected" : "") %>><%= rsFaculty.getString("name") %></option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rsFaculty != null) try { rsFaculty.close(); } catch (Exception e) { }
                                if (stmtFaculty != null) try { stmtFaculty.close(); } catch (Exception e) { }
                                if (connFaculty != null) try { connFaculty.close(); } catch (Exception e) { }
                            }
                        %>
                    </select><br><br>

                    <label for="department">Department:</label>
                    <select id="department" name="department" required>
                        <option value="">Select Department</option>
                        <%
                            try {
                                while (rsDept.next()) {
                        %>
                        <option value="<%= rsDept.getString("name") %>" <%= (rsDept.getString("name").equals(department) ? "selected" : "") %>><%= rsDept.getString("name") %></option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rsDept != null) try { rsDept.close(); } catch (Exception e) { }
                                if (stmtDept != null) try { stmtDept.close(); } catch (Exception e) { }
                                if (connDept != null) try { connDept.close(); } catch (Exception e) { }
                            }
                        %>
                    </select><br><br>

                    <button type="submit" class="generate-btn">Save Changes</button>
                </form>
            </section>
        </main>
    </div>
</body>
</html>
