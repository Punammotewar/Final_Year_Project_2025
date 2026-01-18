<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<html>
<head>
    <title>Edit Timetable</title>
    <style>
        body {
            font-family: 'Roboto', sans-serif;
            background-color: #f8f9fa;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }

        .timetable-container {
            background-color: #fff;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0  4px 12px rgba(0, 0, 0, 0.1);
            width: 90%;
            max-width: 1000px;
            text-align: center;
        }

        h2 {
            margin-bottom: 20px;
            color: #343a40;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 20px;
        }

        th, td {
            border: 1px solid #dee2e6;
            padding: 10px;
            text-align: center;
        }

        th {
            background-color: #e9ecef;
            color: #495057;
        }

        .button {
            background-color: #007bff;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            margin: 5px;
            transition: background-color 0.3s ease;
        }

        .button:hover {
            background-color: #0056b3;
        }

        .button i {
            margin-right: 5px;
        }

        .error {
            color: red;
            font-size: 14px;
        }

        .button-container {
            display: flex;
            justify-content: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        select {
            width: 100%;
            padding: 8px;
            border: 1px solid #dee2e6;
            border-radius: 5px;
        }
    </style>
    <script>
        function updateFaculty(selectElement, rowIndex, colIndex) {
            const subjectOrPractical = selectElement.value;
            const facultyField = document.getElementById(`faculty_${rowIndex}_${colIndex}`);
            const roomField = document.getElementById(`room_${rowIndex}_${colIndex}`);
            // Update faculty and room fields based on selected subject/practical
            if (subjectOrPractical === "Free") {
                facultyField.innerHTML = "<option value='Free' selected>Free</option>";
                roomField.innerHTML = "<option value='Free' selected>Free</option>";
                // Add all faculty options
                const facultyOptions = <%= request.getAttribute("faculty") %>;
                facultyOptions.forEach(option => {
                    facultyField.innerHTML += `<option value='${option}'>${option}</option>`;
                });
                // Add all room options
                const roomOptions = <%= request.getAttribute("rooms") %>;
                roomOptions.forEach(option => {
                    roomField.innerHTML += `<option value='${option}'>${option}</option>`;
                });
                const labOptions = <%= request.getAttribute("labs") %>;
                labOptions.forEach(option => {
                    roomField.innerHTML += `<option value='${option}'>${option}</option>`;
                });
            } else {
                facultyField.innerHTML = ""; // Reset options
                roomField.innerHTML = ""; // Reset options
                // Add default and previous options
                facultyField.innerHTML += "<option value='None'>None</option>";
                roomField.innerHTML += "<option value='None'>None</option>";
                // Add all faculty options
                const facultyOptions = <%= request.getAttribute("faculty") %>;
                facultyOptions.forEach(option => {
                    facultyField.innerHTML += `<option value='${option}'>${option}</option>`;
                });
                // Add all room options
                const roomOptions = <%= request.getAttribute("rooms") %>;
                roomOptions.forEach(option => {
                    roomField.innerHTML += `<option value='${option}'>${option}</option>`;
                });
                const labOptions = <%= request.getAttribute("labs") %>;
                labOptions.forEach(option => {
                    roomField.innerHTML += `<option value='${option}'>${option}</option>`;
                });
            }
        }
    </script>
</head>
<body>
    <div class="timetable-container">
        <h2>Edit Timetable</h2>
        <form action="UpdateTimetableServlet" method="POST">
            <input type="hidden" name="department" value="<%= request.getAttribute("department") %>">
            <input type="hidden" name="semester" value="<%= request.getAttribute("semester") %>">
            <table>
                <thead>
                    <tr>
                        <th>Day / Slot</th>
                        <% 
                        String[] timeSlots = (String[]) request.getAttribute("timeSlots");
                        if (timeSlots != null) {
                            for (String timeSlot : timeSlots) { 
                        %>
                            <th><%= timeSlot %></th>
                        <% 
                            }
                        } 
                        %>
                    </tr>
                </thead>
                <tbody>
                    <%
                        String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
                        String[][] timetable = (String[][]) request.getAttribute("timetable");
                        List<String> subjects = (List<String>) request.getAttribute("subjects");
                        List<String> practicals = (List<String>) request.getAttribute("practicals");
                        List<String> rooms = (List<String>) request.getAttribute("rooms");
                        List<String> labs = (List<String>) request.getAttribute("labs");
                        List<String> faculty = (List<String>) request.getAttribute("faculty");

                        for (int i = 0; i < timetable.length; i++) {
                            out.println("<tr>");
                            out.println("<td>" + days[i] + "</td>");
                            for (int j = 0; j < timetable[i].length; j++) {
                                if (timeSlots[j].contains("Break")) {
                                    out.println("<td>Break</td>");
                                } else {
                                    String[] parts = timetable[i][j].split(" by | in ");
                                    String subjectOrPractical = parts.length > 0 ? parts[0] : "Free";
                                    String teacher = parts.length > 1 ? parts[1] : "None";
                                    String roomOrLab = parts.length > 2 ? parts[2] : "None";

                                    out.println("<td>");
                                    // Dropdown for subjects/practicals with current value at the top
                                    out.println("<select name='timetable[" + i + "][" + j + "]' onchange='updateFaculty(this, " + i + ", " + j + ")'>");
                                    out.println("<option value='" + subjectOrPractical + "' selected>" + subjectOrPractical + "</option>");
                                    out.println("<option value='Free'>Free</option>");
                                    for (String subject : subjects) {
                                        if (!subject.equals(subjectOrPractical)) {
                                            out.println("<option value='" + subject + "'>" + subject + "</option>");
                                        }
                                    }
                                    for (String practical : practicals) {
                                        if (!practical.equals(subjectOrPractical)) {
                                            out.println("<option value='" + practical + "'>" + practical + "</option>");
                                        }
                                    }
                                    out.println("</select> by ");
                                    // Dropdown for teachers
                                    out.println("<select id='faculty_" + i + "_" + j + "' name='faculty[" + i + "][" + j + "]'>");
                                    if (subjectOrPractical.equals("Free")) {
                                        out.println("<option value='Free' selected>Free</option>");
                                        for (String teacherOption : faculty) {
                                            out.println("<option value='" + teacherOption + "'>" + teacherOption + "</option>");
                                        }
                                    } else {
                                        out.println("<option value='" + teacher + "' selected>" + teacher + "</option>");
                                        out.println("<option value='None'>None</option>");
                                        for (String teacherOption : faculty) {
                                            if (!teacherOption.equals(teacher)) {
                                                out.println("<option value='" + teacherOption + "'>" + teacherOption + "</option>");
                                            }
                                        }
                                    }
                                    out.println("</select> in ");
                                    // Dropdown for rooms/labs with current value at the top
                                    out.println("<select id='room_" + i + "_" + j + "' name='room[" + i + "][" + j + "]'>");
                                    if (subjectOrPractical.equals("Free")) {
                                        out.println("<option value='Free' selected>Free</option>");
                                        for (String room : rooms) {
                                            out.println("<option value='" + room + "'>" + room + "</option>");
                                        }
                                        for (String lab : labs) {
                                            out.println("<option value='" + lab + "'>" + lab + "</option>");
                                        }
                                    } else {
                                        out.println("<option value='" + roomOrLab + "' selected>" + roomOrLab + "</option>");
                                        out.println("<option value='None'>None</option>");
                                        for (String room : rooms) {
                                            if (!room.equals(roomOrLab)) {
                                                out.println("<option value='" + room + "'>" + room + "</option>");
                                            }
                                        }
                                        for (String lab : labs) {
                                            if (!lab.equals(roomOrLab)) {
                                                out.println("<option value='" + lab + "'>" + lab + "</option>");
                                            }
                                        }
                                    }
                                    out.println("</select>");
                                    out.println("</td>");
                                }
                            }
                            out.println("</tr>");
                        }
                    %>
                </tbody>
            </table>
            <div class="button-container">
                <button type="submit" class="button">
                    <i class="fas fa-save"></i> Save Changes
                </button>
            </div>
        </form>
    </div>
</body>
</html>