package servlet;

import dao.ScheduleDAO;
import dao.BusDAO;
import model.Schedule;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Time;
import java.util.List;

public class ScheduleManagementServlet extends HttpServlet {
    private ScheduleDAO scheduleDAO = new ScheduleDAO();
    private BusDAO busDAO = new BusDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("ScheduleManagementServlet: doGet called");
        
        try {
            List<Schedule> schedules = scheduleDAO.getAllSchedules();
            List<Bus> buses = busDAO.getAllBuses();
            
            System.out.println("Schedules: " + (schedules != null ? schedules.size() : "null"));
            System.out.println("Buses: " + (buses != null ? buses.size() : "null"));
            
            request.setAttribute("schedules", schedules);
            request.setAttribute("buses", buses);
            request.getRequestDispatcher("/jsp/schedule-management.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.err.println("Error in ScheduleManagementServlet: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "Error loading schedules: " + e.getMessage());
            request.getRequestDispatcher("/jsp/schedule-management.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        try {
            switch (action) {
                case "add":
                    addSchedule(request, response);
                    break;
                case "update":
                    updateSchedule(request, response);
                    break;
                case "delete":
                    deleteSchedule(request, response);
                    break;
                default:
                    response.sendRedirect(request.getContextPath() + "/schedule-management");
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Operation failed: " + e.getMessage());
            doGet(request, response);
        }
    }

    private void addSchedule(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        
        String route = request.getParameter("route");
        String departureTimeStr = request.getParameter("departureTime");
        String arrivalTimeStr = request.getParameter("arrivalTime");
        String busId = request.getParameter("busId");
        String frequency = request.getParameter("frequency");

        Time departureTime = Time.valueOf(departureTimeStr + ":00");
        Time arrivalTime = Time.valueOf(arrivalTimeStr + ":00");

        // Check for conflicts
        if (scheduleDAO.hasConflict(busId, departureTime, arrivalTime, -1)) {
            request.setAttribute("error", "Schedule conflict detected! Bus " + busId + " is already scheduled during this time.");
            doGet(request, response);
            return;
        }

        Schedule schedule = new Schedule(route, departureTime, arrivalTime, busId, frequency);
        
        if (scheduleDAO.addSchedule(schedule)) {
            request.setAttribute("success", "Schedule added successfully!");
        } else {
            request.setAttribute("error", "Failed to add schedule.");
        }
        
        doGet(request, response);
    }

    private void updateSchedule(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        
        int id = Integer.parseInt(request.getParameter("id"));
        String route = request.getParameter("route");
        String departureTimeStr = request.getParameter("departureTime");
        String arrivalTimeStr = request.getParameter("arrivalTime");
        String busId = request.getParameter("busId");
        String frequency = request.getParameter("frequency");

        Time departureTime = Time.valueOf(departureTimeStr + ":00");
        Time arrivalTime = Time.valueOf(arrivalTimeStr + ":00");

        // Check for conflicts (excluding current schedule)
        if (scheduleDAO.hasConflict(busId, departureTime, arrivalTime, id)) {
            request.setAttribute("error", "Schedule conflict detected! Bus " + busId + " is already scheduled during this time.");
            doGet(request, response);
            return;
        }

        Schedule schedule = new Schedule(route, departureTime, arrivalTime, busId, frequency);
        schedule.setId(id);
        
        if (scheduleDAO.updateSchedule(schedule)) {
            request.setAttribute("success", "Schedule updated successfully!");
        } else {
            request.setAttribute("error", "Failed to update schedule.");
        }
        
        doGet(request, response);
    }

    private void deleteSchedule(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        
        int id = Integer.parseInt(request.getParameter("id"));
        
        if (scheduleDAO.deleteSchedule(id)) {
            request.setAttribute("success", "Schedule deleted successfully!");
        } else {
            request.setAttribute("error", "Failed to delete schedule.");
        }
        
        doGet(request, response);
    }
}