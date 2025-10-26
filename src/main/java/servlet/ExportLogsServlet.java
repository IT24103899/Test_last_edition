package servlet;

import dao.ActivityLogDAO;
import model.ActivityLog;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.List;

public class ExportLogsServlet extends HttpServlet {
    private ActivityLogDAO activityDAO = new ActivityLogDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String format = request.getParameter("format");
        if ("csv".equals(format)) {
            exportCSV(response);
        } else if ("json".equals(format)) {
            exportJSON(response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid format");
        }
    }
    
    private void exportCSV(HttpServletResponse response) throws IOException {
        List<ActivityLog> logs = activityDAO.getRecentActivities(1000);
        
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"activity_logs.csv\"");
        
        PrintWriter writer = response.getWriter();
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        
        // CSV Header
        writer.println("Timestamp,Username,Activity,IP Address,Status");
        
        // CSV Data
        for (ActivityLog log : logs) {
            writer.printf("\"%s\",\"%s\",\"%s\",\"%s\",\"%s\"%n",
                dateFormat.format(log.getTimestamp()),
                log.getUsername(),
                log.getActivity().replace("\"", "\"\""),
                log.getIpAddress(),
                log.getStatus()
            );
        }
        
        writer.flush();
    }
    
    private void exportJSON(HttpServletResponse response) throws IOException {
        List<ActivityLog> logs = activityDAO.getRecentActivities(1000);
        
        response.setContentType("application/json");
        response.setHeader("Content-Disposition", "attachment; filename=\"activity_logs.json\"");
        
        PrintWriter writer = response.getWriter();
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
        
        writer.println("{");
        writer.println("  \"export_date\": \"" + dateFormat.format(new java.util.Date()) + "\",");
        writer.println("  \"total_records\": " + logs.size() + ",");
        writer.println("  \"activity_logs\": [");
        
        for (int i = 0; i < logs.size(); i++) {
            ActivityLog log = logs.get(i);
            writer.println("    {");
            writer.println("      \"timestamp\": \"" + dateFormat.format(log.getTimestamp()) + "\",");
            writer.println("      \"username\": \"" + log.getUsername() + "\",");
            writer.println("      \"activity\": \"" + log.getActivity().replace("\"", "\\\"") + "\",");
            writer.println("      \"ip_address\": \"" + log.getIpAddress() + "\",");
            writer.println("      \"status\": \"" + log.getStatus() + "\"");
            writer.print("    }");
            if (i < logs.size() - 1) writer.println(",");
            else writer.println();
        }
        
        writer.println("  ]");
        writer.println("}");
        writer.flush();
    }
}