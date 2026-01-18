<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Rooms & Labs</title>
    <link rel="stylesheet" href="css/manageStyles.css">
   
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp" class="active">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Manage Rooms & Labs</h2>
            </header>

            <!-- Add New Room/Lab Section -->
            <section class="add-room-section">
                <h4>Add New Room/Lab</h4>
                <form action="manageRoomServlet" method="post">
                    <label for="name">Name:</label>
                    <input type="text" id="name" name="name" required><br><br>

                    <label for="type">Type:</label>
                    <select id="type" name="type" required>
                        <option value="Room">Room</option>
                        <option value="Lab">Lab</option>
                    </select><br><br>

                    <label for="capacity">Capacity:</label>
                    <input type="number" id="capacity" name="capacity" required><br><br>
                    
                    <label for="department">Department:</label>
                    <select id="department" name="department" required>
                        <option value="">Select Department</option>
                        <%
                            // Connect to the database to fetch departments
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/collegetimetable", "root", "20Sept@2003");
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT name FROM courses");

                                // Loop through the result and add options to the dropdown
                                while (rs.next()) {
                                    String departmentName = rs.getString("name");
                        %>
                                    <option value="<%= departmentName %>"><%= departmentName %></option>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                e.printStackTrace();
                        %>
                                <option value="">Error loading departments</option>
                        <%
                            }
                        %>
                    </select><br><br>

                    <button type="submit" class="generate-btn">Add Room/Lab</button>
                </form>
            </section>

           
             <!-- Rooms & Labs List Section -->
            <section class="rooms-section">
                <h4 style="font-size: 20px; color: #2C3E50;">Rooms & Labs List</h4>

                <!-- Sorting Form -->
                <form action="manageRooms.jsp" method="get">
                    <label for="sortType">Type:</label>
                    <select id="sortType" name="sortType">
                        <option value="">All</option>
                        <option value="Room" <%= ("Room".equals(request.getParameter("sortType")) ? "selected" : "") %>>Room</option>
                        <option value="Lab" <%= ("Lab".equals(request.getParameter("sortType")) ? "selected" : "") %>>Lab</option>
                    </select>

                    <label for="sortDepartment">Department:</label>
                    <select id="sortDepartment" name="sortDepartment">
                        <option value="">All</option>
                        <%
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/collegetimetable", "root", "20Sept@2003");
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT DISTINCT name FROM courses");

                                while (rs.next()) {
                                    String departmentName = rs.getString("name");
                        %>
                                    <option value="<%= departmentName %>" <%= (departmentName.equals(request.getParameter("sortDepartment")) ? "selected" : "") %>><%= departmentName %></option>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                e.printStackTrace();
                        %>
                                <option value="">Error loading departments</option>
                        <%
                            }
                        %>
                    </select>

                    <button type="submit" class="generate-btn">Sort</button>
                </form>

                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Type</th>
                            <th>Capacity</th>
                            <th>Department</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            String sortType = request.getParameter("sortType");
                            String sortDepartment = request.getParameter("sortDepartment");
                            String query = "SELECT * FROM rooms";

                            boolean hasWhereClause = false;

                            if (sortType != null && !sortType.isEmpty()) {
                                query += " WHERE type = '" + sortType + "'";
                                hasWhereClause = true;
                            }

                            if (sortDepartment != null && !sortDepartment.isEmpty()) {
                                query += (hasWhereClause ? " AND" : " WHERE") + " department = '" + sortDepartment + "'";
                            }

                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/collegetimetable", "root", "20Sept@2003");
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery(query);

                                while (rs.next()) {
                                    String roomName = rs.getString("name");
                                    String roomType = rs.getString("type");
                                    int roomCapacity = rs.getInt("capacity");
                                    String department = rs.getString("department");
                        %>
                        <tr>
                            <td><%= roomName %></td>
                            <td><%= roomType %></td>
                            <td><%= roomCapacity %></td>
                            <td><%= department %></td>
                            <td>
                                <a href="editRoom.jsp?name=<%= roomName %>">Edit</a> |
                                <a href="deleteRoomServlet?name=<%= roomName %>">Delete</a>
                            </td>
                        </tr>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                        %>
                    </tbody>
                </table>
            </section>

        </main>
    </div>
</body>
</html>
