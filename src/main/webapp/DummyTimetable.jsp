<!DOCTYPE html>
<html>
<head>
    <title>College Timetable</title>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Generated Timetable</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            text-align: center;
            background-color: #f8f9fa;
        }
        table {
            width: 90%;
            margin: 20px auto;
            border-collapse: collapse;
            background: white;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 10px;
            text-align: center;
        }
        th {
            background-color: #e9ecef;
            font-weight: bold;
        }
        .break {
            background-color: #f1f3f5;
            font-weight: bold;
        }
        .recess {
            background-color: #f1f3f5;
            font-weight: bold;
        }
        .merged {
            background-color: #d1ecf1;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <h2>College Timetable</h2>
    <table>
        <tr>
            <th>Day</th>
            <th>11:00 AM - 12:00 PM</th>
            <th>12:00 PM - 01:00 PM</th>
            <th>01:00 PM - 01:15 PM (Break)</th>
            <th>01:15 PM - 02:15 PM</th>
            <th>02:15 PM - 03:15 PM</th>
            <th>03:15 PM - 03:45 PM (Recess)</th>
            <th>03:45 PM - 04:45 PM</th>
            <th>04:45 PM - 05:45 PM</th>
        </tr>
        <% String[][] timetable = {
            {"Mon", "<td class='merged' colspan='2'>Project & Seminar</td>", "", "BREAK", "DLT (NMK) B1", "PE&M (MAD) B1", "RECESS", "<td class='merged' colspan='2'>DLT LAB (D) (NMK)", ""},
            {"Tue", "<td class='merged' colspan='2'>Project & Seminar</td>","", "BREAK", "DLT (NMK) B3", "OOAD (JMP) B3", "RECESS", "<td class='merged' colspan='2'>DLT LAB (A) (NMK)", ""},
            {"Wed", "<td class='merged' colspan='2'>Project & Seminar</td>","", "BREAK", "DLT (NMK) B1", "PE&M (MAD) B1", "RECESS", "<td class='merged' colspan='2'>DLT LAB (B) (NMK)", ""},
            {"Thu", "<td class='merged' colspan='2'>Project & Seminar</td>","", "BREAK", "OOAD (JMP) B3", "PE&M (MAD) B1", "RECESS", "<td class='merged' colspan='2'>ML&AI (F) (RAZ)", ""},
            {"Fri", "<td class='merged' colspan='2'>S&SS (G) LAB (VSM)", "", "BREAK", "<td class='merged' colspan='2'>Project & Seminar</td>", "","RECESS", "-", "-"},
            {"Sat", "<td class='merged' colspan='2'>ML&AI (E) LAB / DLT LAB (C) (RAZ) / (NMK)", "", "BREAK", "<td class='merged' colspan='2'>S&SS (H) LAB (VSM)", "", "-", "-", "-"}
        };
        for (String[] row : timetable) {
            out.println("<tr>");
            for (int i = 0; i < row.length; i++) {
                if (row[i].contains("colspan='2'")) {
                    out.println(row[i]);
                    i++;
                } else if (row[i].equals("BREAK")) {
                    out.println("<td class='break'>" + row[i] + "</td>");
                } else if (row[i].equals("RECESS")) {
                    out.println("<td class='recess'>" + row[i] + "</td>");
                } else {
                    out.println("<td>" + row[i] + "</td>");
                }
            }
            out.println("</tr>");
        }
        %>
    </table>
</body>
</html>