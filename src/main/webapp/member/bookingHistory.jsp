<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking History - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <main class="container mx-auto px-4 py-20">
        <div class="max-w-4xl mx-auto">
            <div class="flex justify-between items-center mb-8">
                <h1 class="text-3xl font-bold">Booking History</h1>
                <div>
                    <select class="px-4 py-2 rounded-lg border border-gray-300">
                        <option>All Services</option>
                        <option>House Cleaning</option>
                        <option>Office Cleaning</option>
                        <option>Carpet Cleaning</option>
                    </select>
                </div>
            </div>

            <!-- Bookings List -->
            <div class="space-y-6">
                <!-- Active Booking -->
                <div class="bg-white rounded-lg p-6 shadow-sm">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <span class="text-green-500 font-medium">Active</span>
                            <h3 class="text-xl font-bold">House Cleaning</h3>
                        </div>
                        <span class="px-4 py-1 bg-yellow-100 text-yellow-800 rounded-full text-sm">
                            Weekly
                        </span>
                    </div>
                    <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
                        <div>
                            <p class="text-gray-600">Next Service</p>
                            <p class="font-medium">Dec 25, 2024</p>
                        </div>
                        <div>
                            <p class="text-gray-600">Time</p>
                            <p class="font-medium">10:00 AM</p>
                        </div>
                        <div>
                            <p class="text-gray-600">Duration</p>
                            <p class="font-medium">3 hours</p>
                        </div>
                    </div>
                    <div class="flex gap-4">
                        <button class="text-blue-500 hover:text-blue-700">Reschedule</button>
                        <button class="text-red-500 hover:text-red-700">Cancel</button>
                    </div>
                </div>

                <!-- Past Bookings -->
                <% 
                    // Simulated booking data - replace with actual data from database
                    String[] dates = {"Dec 18, 2024", "Dec 11, 2024", "Dec 4, 2024"};
                    for(String date : dates) {
                %>
                <div class="bg-white rounded-lg p-6 shadow-sm">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <span class="text-gray-500 font-medium">Completed</span>
                            <h3 class="text-xl font-bold">House Cleaning</h3>
                        </div>
                        <span class="px-4 py-1 bg-gray-100 text-gray-800 rounded-full text-sm">
                            Weekly
                        </span>
                    </div>
                    <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
                        <div>
                            <p class="text-gray-600">Service Date</p>
                            <p class="font-medium"><%=date%></p>
                        </div>
                        <div>
                            <p class="text-gray-600">Time</p>
                            <p class="font-medium">10:00 AM</p>
                        </div>
                        <div>
                            <p class="text-gray-600">Duration</p>
                            <p class="font-medium">3 hours</p>
                        </div>
                    </div>
                    <div class="flex gap-4">
                        <button class="text-blue-500 hover:text-blue-700">View Details</button>
                        <button class="text-green-500 hover:text-green-700">Book Again</button>
                    </div>
                </div>
                <% } %>
            </div>

            <!-- Pagination -->
            <div class="flex justify-center mt-8 gap-2">
                <button class="px-4 py-2 rounded-lg border border-gray-300 hover:bg-gray-50">Previous</button>
                <button class="px-4 py-2 rounded-lg bg-blue-500 text-white">1</button>
                <button class="px-4 py-2 rounded-lg border border-gray-300 hover:bg-gray-50">2</button>
                <button class="px-4 py-2 rounded-lg border border-gray-300 hover:bg-gray-50">3</button>
                <button class="px-4 py-2 rounded-lg border border-gray-300 hover:bg-gray-50">Next</button>
            </div>
        </div>
    </main>
    <script>
        // Add any necessary JavaScript functionality here
    </script>
</body>
</html>