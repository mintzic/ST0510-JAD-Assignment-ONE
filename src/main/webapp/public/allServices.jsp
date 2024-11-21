<%@ page import="java.util.List" %>
<%@ page import="com.example.Service" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>All Services - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-[#FFF5F5]">
<%@ include file="../common/navigation_public.jsp" %>

    <main class="container mx-auto px-4 py-20">
        <h1 class="text-4xl font-bold text-center mb-12">All Services</h1>

        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <%
                // Assuming `services` is a List<Service> passed from the servlet
                List<Service> services = (List<Service>) request.getAttribute("services");
                if (services != null) {
                    for (Service service : services) {
            %>
                        <div class="bg-white rounded-lg p-6 shadow-sm hover:shadow-md transition-shadow">
                            <div class="flex justify-between items-start mb-4">
                                <h3 class="text-2xl font-bold"><%= service.getName() %></h3>
                                <div class="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center">
                                    <svg class="w-6 h-6" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                                        <path d="M12 2L15 8L21 9L16.5 14L18 20L12 17L6 20L7.5 14L3 9L9 8L12 2Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                                    </svg>
                                </div>
                            </div>
                            <p class="text-gray-600 mb-4"><%= service.getDescription() %></p>
                            <div class="flex justify-between items-center">
                                <span class="text-lg font-semibold"><%= service.getPrice() %></span>
                                <button class="px-4 py-2 bg-[#FCD34D] rounded-full text-black hover:bg-[#F59E0B] transition-colors">
                                    Book Now
                                </button>
                            </div>
                        </div>
            <%
                    }
                } else {
            %>
                    <p class="text-center col-span-full">No services available at the moment.</p>
            <%
                }
            %>
        </div>
    </main>
</body>
</html>
