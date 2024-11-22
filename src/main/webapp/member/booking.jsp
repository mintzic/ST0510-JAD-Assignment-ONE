<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.BookingModel" %>
<%@ page import="models.ServiceModel" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Service - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/flatpickr/4.6.13/flatpickr.min.css">
    <style>
        .plan-card {
            @apply bg-white rounded-lg p-6 cursor-pointer transition-all;
        }
        .plan-card:hover {
            @apply shadow-lg;
        }
        .plan-card.selected {
            @apply ring-2 ring-green-500;
        }
        .frequency-btn {
            @apply bg-white rounded-lg py-4 px-8 text-xl font-medium transition-all hover:shadow-lg;
        }
        .frequency-btn.selected {
            @apply ring-2 ring-green-500;
        }
        /* Custom modal styles */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
            z-index: 1000;
        }
        .modal-content {
            background-color: white;
            width: 90%;
            max-width: 400px;
            margin: 50px auto;
            padding: 20px;
            border-radius: 8px;
        }
    </style>
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <%
        // Get service details from request
        String serviceId = request.getParameter("serviceId");
        ServiceModel service = null;
        if (serviceId != null) {
            service = ServiceModel.getServiceById(Integer.parseInt(serviceId));
        }
        
        if (service == null) {
            response.sendRedirect("services.jsp");
            return;
        }
    %>

    <main class="container mx-auto px-4 py-7">
        <!-- Service Details Header -->
        <div class="bg-white rounded-lg p-6 mb-8">
            <h1 class="text-3xl font-bold mb-4"><%=service.getName()%></h1>
            <p class="text-gray-600 mb-4"><%=service.getDescription()%></p>
            <p class="text-xl font-bold text-green-500">$<%=service.getRate()%>/hr</p>
        </div>
        <h1 class="text-3xl font-bold mb-8">Select your cleaning plan</h1>

        <!-- Plan Selection -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-12">
            <!-- Subscription Plan -->
            <div class="plan-card" onclick="selectPlan('subscription')">
                <h2 class="text-2xl font-bold mb-4">Subscription</h2>
                <p class="text-gray-600">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididun...</p>
            </div>

            <!-- One-off Plan -->
            <div class="plan-card" onclick="selectPlan('oneoff')">
                <h2 class="text-2xl font-bold mb-4">One-off</h2>
                <p class="text-gray-600">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididun...</p>
            </div>

            <!-- Booking Summary -->
            <div class="bg-white rounded-lg p-6">
                <h2 class="text-2xl font-bold mb-4">Booking Summary</h2>
                <div class="space-y-4">
                    <div>
                        <p class="font-medium">Cleaning Plan</p>
                        <p id="summary-plan" class="text-gray-600">-</p>
                    </div>
                    <div>
                        <p class="font-medium">Cleaning Frequency</p>
                        <p id="summary-frequency" class="text-gray-600">-</p>
                    </div>
                    <div>
                        <p class="font-medium">Property Type</p>
                        <p id="summary-property" class="text-gray-600">-</p>
                    </div>
                    <div>
                        <p class="font-medium">Hours per Session</p>
                        <p id="summary-hours" class="text-gray-600">-</p>
                    </div>
                    <div class="pt-4 border-t">
                        <p class="text-xl font-bold text-green-500">Total</p>
                        <p id="summary-total" class="text-2xl font-bold text-green-500">$0.00</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Frequency Selection -->
        <h2 class="text-3xl font-bold mb-6">How often do you need a cleaner?</h2>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-8 mb-12">
            <button class="frequency-btn" onclick="selectFrequency('weekly')">Weekly</button>
            <button class="frequency-btn" onclick="selectFrequency('biweekly')">Bi-weekly</button>
        </div>

        <!-- Date, Property Type, and Hours Selection -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-12">
            <!-- Date Selection -->
            <div>
                <h2 class="text-3xl font-bold mb-6">Starting date and time</h2>
                <button class="w-full bg-white rounded-lg py-4 px-6 text-left" onclick="openDatePicker()">
                    Select date and time
                </button>
            </div>

            <!-- Property Type -->
            <div>
                <h2 class="text-3xl font-bold mb-6">Type of property</h2>
                <select class="w-full bg-white rounded-lg py-4 px-6" onchange="updateSummary()">
                    <option value="">Select your property</option>
                    <option value="house">House</option>
                    <option value="apartment">Apartment</option>
                    <option value="office">Office</option>
                </select>
            </div>

            <!-- Cleaning Hours -->
            <div>
                <h2 class="text-3xl font-bold mb-6">Cleaning hours</h2>
                <select class="w-full bg-white rounded-lg py-4 px-6" onchange="updateSummary()">
                    <option value="">Select your cleaning hour(s)</option>
                    <option value="2">2 hours</option>
                    <option value="3">3 hours</option>
                    <option value="4">4 hours</option>
                </select>
            </div>
        </div>

        <!-- Book Now Button -->
 <div class="text-center space-x-4">
            <button class="px-8 py-3 bg-gray-200 text-gray-800 font-bold rounded-full hover:bg-gray-300 transition-colors"
                    onclick="addToCart()">
                Add to Cart
            </button>
            <button class="px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors"
                    onclick="bookNow()">
                Book Now
            </button>
        </div>
    </main>

    <!-- Date Picker Modal -->
    <div id="dateModal" class="modal">
        <div class="modal-content">
            <h2 class="text-2xl font-bold mb-4">Starting date and time</h2>
            <input type="text" id="datePicker" class="w-full mb-4" placeholder="Select date">
            <div class="flex gap-4 mb-4">
                <select id="timeHour" class="flex-1 p-2 rounded">
                    <option value="10">10</option>
                    <option value="11">11</option>
                    <option value="12">12</option>
                    <!-- Add more hours -->
                </select>
                <span class="flex items-center">:</span>
                <select id="timeMinute" class="flex-1 p-2 rounded">
                    <option value="00">00</option>
                    <option value="30">30</option>
                </select>
                <select id="timePeriod" class="flex-1 p-2 rounded">
                    <option value="AM">AM</option>
                    <option value="PM">PM</option>
                </select>
            </div>
            <button onclick="selectDateTime()" 
                    class="w-full py-2 bg-yellow-400 text-black font-bold rounded hover:bg-yellow-500">
                Select
            </button>
        </div>
    </div>

    <!-- Add datepicker JS -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/flatpickr/4.6.13/flatpickr.min.js"></script>
    <script>
        let selectedPlan = '';
        let selectedFrequency = '';
        let selectedDate = '';
        let selectedTime = '';

        // Initialize date picker
        const fp = flatpickr("#datePicker", {
            enableTime: false,
            dateFormat: "Y-m-d",
            minDate: "today",
        });

        // Plan selection
        function selectPlan(plan) {
            selectedPlan = plan;
            document.querySelectorAll('.plan-card').forEach(card => {
                card.classList.remove('selected');
            });
            event.currentTarget.classList.add('selected');
            updateSummary();
        }

        // Frequency selection
        function selectFrequency(frequency) {
            selectedFrequency = frequency;
            document.querySelectorAll('.frequency-btn').forEach(btn => {
                btn.classList.remove('selected');
            });
            event.currentTarget.classList.add('selected');
            updateSummary();
        }

        // Date picker modal
        function openDatePicker() {
            document.getElementById('dateModal').style.display = 'block';
        }

        function selectDateTime() {
            const date = document.getElementById('datePicker').value;
            const hour = document.getElementById('timeHour').value;
            const minute = document.getElementById('timeMinute').value;
            const period = document.getElementById('timePeriod').value;

            selectedDate = date;
            selectedTime = `${hour}:${minute} ${period}`;
            
            document.getElementById('dateModal').style.display = 'none';
            updateSummary();
        }

        // Update summary
        function updateSummary() {
            document.getElementById('summary-plan').textContent = selectedPlan || '-';
            document.getElementById('summary-frequency').textContent = selectedFrequency || '-';
            document.getElementById('summary-property').textContent = 
                document.querySelector('select').value || '-';
            document.getElementById('summary-hours').textContent = 
                `${selectedDate} ${selectedTime}` || '-';
            
            // Calculate total (add your pricing logic here)
            document.getElementById('summary-total').textContent = '$99.00';
        }

        // Submit booking
        function submitBooking() {
            // Add your booking submission logic here
            alert('Booking submitted!');
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('dateModal');
            if (event.target == modal) {
                modal.style.display = 'none';
            }
        }
        
        function addToCart() {
            if (!validateForm()) return;
            
            const form = document.createElement('form');
            form.method = 'POST';
            form.action = 'shoppingCart.jsp';
            
            // Add all booking details as hidden fields
            appendHiddenField(form, 'serviceId', '<%=serviceId%>');
            appendHiddenField(form, 'plan', selectedPlan);
            appendHiddenField(form, 'frequency', selectedFrequency);
            appendHiddenField(form, 'date', selectedDate);
            appendHiddenField(form, 'time', selectedTime);
            // [Add other necessary fields]
            
            document.body.appendChild(form);
            form.submit();
        }

        function bookNow() {
            if (!validateForm()) return;
            
            const form = document.createElement('form');
            form.method = 'POST';
            form.action = 'bookingConfirmation.jsp';
            
            // Add all booking details as hidden fields
            appendHiddenField(form, 'serviceId', '<%=serviceId%>');
            appendHiddenField(form, 'plan', selectedPlan);
            appendHiddenField(form, 'frequency', selectedFrequency);
            appendHiddenField(form, 'date', selectedDate);
            appendHiddenField(form, 'time', selectedTime);
            // [Add other necessary fields]
            
            document.body.appendChild(form);
            form.submit();
        }

        function appendHiddenField(form, name, value) {
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = name;
            input.value = value;
            form.appendChild(input);
        }

        function validateForm() {
            // Add your validation logic here
            if (!selectedPlan || !selectedFrequency || !selectedDate || !selectedTime) {
                alert('Please fill in all required fields');
                return false;
            }
            return true;
        }
    </script>
</body>
</html>