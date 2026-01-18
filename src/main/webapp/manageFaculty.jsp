<%@ page import="java.sql.Connection, java.sql.DriverManager, java.sql.ResultSet, java.sql.Statement" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Faculty</title>
    <link rel="stylesheet" href="css/manageStyles.css">
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp" class="active">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Manage Faculty</h2>
            </header>

            <!-- Add Faculty Section -->
            <section class="add-room-section">
                <h4>Add New Faculty</h4>
                <form action="ManageFacultyServlet" method="post">
                    <label for="name">Name:</label>
                    <input type="text" id="name" name="name" required><br><br>

                    <label for="email">Email:</label>
                    <input type="email" id="email" name="email" required><br><br>

                    <label for="department">Department:</label>
                    <select id="department" name="department" required>
                        <option value="">Select Department</option>
                        <%
                            // Fetch distinct departments from the database
                            Connection conn = null;
                            Statement stmt = null;
                            ResultSet rs = null;
                            try {
                                String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                                String dbUser = "root";
                                String dbPass = "20Sept@2003";

                                Class.forName("com.mysql.cj.jdbc.Driver");
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();

                                String query = "SELECT DISTINCT name FROM courses";
                                rs = stmt.executeQuery(query);
                                while (rs.next()) {
                                    String department = rs.getString("name");
                        %>
                        <option value="<%= department %>"><%= department %></option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rs != null) try { rs.close(); } catch (Exception e) {}
                                if (stmt != null) try { stmt.close(); } catch (Exception e) {}
                                if (conn != null) try { conn.close(); } catch (Exception e) {}
                            }
                        %>
                    </select><br><br>

                    <button type="submit" class="generate-btn">Add Faculty</button>
                </form>
            </section>

            <!-- Faculty List Section -->
            <section class="room-section">
                <h4>Faculty List</h4>

                <!-- Filter Section -->
                <div class="filter-section">
                    <form method="get" action="manageFaculty.jsp">
                        <label for="department-filter">Filter by Department:</label>
                        <select name="department" id="department-filter" onchange="this.form.submit()">
                            <option value="All">All</option>
                            <%
                                // Fetch distinct departments from the database
                                conn = null;
                                stmt = null;
                                rs = null;
                                try {
                                    String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                                    String dbUser = "root";
                                    String dbPass = "20Sept@2003";

                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                    conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                    stmt = conn.createStatement();

                                    String query = "SELECT DISTINCT department FROM faculty";
                                    rs = stmt.executeQuery(query);
                                    while (rs.next()) {
                                        String department = rs.getString("department");
                            %>
                            <option value="<%= department %>" <%= request.getParameter("department") != null && request.getParameter("department").equals(department) ? "selected" : "" %>>
                                <%= department %>
                            </option>
                            <%
                                    }
                                } catch (Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    if (rs != null) try { rs.close(); } catch (Exception e) {}
                                    if (stmt != null) try { stmt.close(); } catch (Exception e) {}
                                    if (conn != null) try { conn.close(); } catch (Exception e) {}
                                }
                            %>
                        </select>
                    </form>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Department</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            String selectedDepartment = request.getParameter("department");
                            selectedDepartment = (selectedDepartment == null || selectedDepartment.equals("All")) ? "All" : selectedDepartment;
                            
                            conn = null;
                            stmt = null;
                            rs = null;
                            try {
                                String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                                String dbUser = "root";
                                String dbPass = "20Sept@2003";

                                Class.forName("com.mysql.cj.jdbc.Driver");
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();

                                String query = "SELECT * FROM faculty";
                                if (!selectedDepartment.equals("All")) {
                                    query += " WHERE department = '" + selectedDepartment + "'";
                                }

                                rs = stmt.executeQuery(query);

                                while (rs.next()) {
                                    String facultyName = rs.getString("name");
                                    String email = rs.getString("email");
                                    String department = rs.getString("department");
                        %>
                        <tr>
                            <td><%= facultyName %></td>
                            <td><%= email %></td>
                            <td><%= department %></td>
                            <td>
                                <a href="editFaculty.jsp?name=<%= facultyName %>">Edit</a> |
                                <a href="deleteFacultyServlet?name=<%= facultyName %>" onclick="return confirm('Are you sure you want to delete this faculty member?')">Delete</a>
                            </td>
                        </tr>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rs != null) try { rs.close(); } catch (Exception e) {}
                                if (stmt != null) try { stmt.close(); } catch (Exception e) {}
                                if (conn != null) try { conn.close(); } catch (Exception e) {}
                            }
                        %>
                    </tbody>
                </table>
            </section>
        </main>
    </div>
</body>
</html>
