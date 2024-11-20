<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/header.jsp" %>

    <main class="container mx-auto px-4 py-20">
        <div class="max-w-3xl mx-auto">
            <!-- Profile Header -->
            <div class="flex justify-between items-start mb-12">
                <div class="flex items-center gap-6">
                    <div class="relative">
                        <img src="/assets/images/profile-default.jpg" 
                             alt="Profile" 
                             class="w-32 h-32 rounded-full object-cover">
                    </div>
                    <div>
                        <h1 class="text-2xl font-bold mb-2">Alexa Rawles</h1>
                        <p class="text-gray-600">alexarawles@gmail.com</p>
                    </div>
                </div>
                <button onclick="enableEdit()" 
                        class="px-6 py-2 bg-blue-500 text-white rounded-full hover:bg-blue-600 transition-colors">
                    Edit
                </button>
            </div>

            <!-- Profile Form -->
            <form id="profileForm" class="space-y-8" onsubmit="updateProfile(event)">
                <!-- Name Fields -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-gray-700 mb-2">First Name</label>
                        <input type="text" name="firstName" value="Alexa"
                               class="w-full px-4 py-3 rounded-lg bg-white" disabled>
                    </div>
                    <div>
                        <label class="block text-gray-700 mb-2">Last Name</label>
                        <input type="text" name="lastName" value="Rawles"
                               class="w-full px-4 py-3 rounded-lg bg-white" disabled>
                    </div>
                </div>

                <!-- Contact Info -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-gray-700 mb-2">Contact Number</label>
                        <input type="tel" name="contact" value="+65 9123 4567"
                               class="w-full px-4 py-3 rounded-lg bg-white" disabled>
                    </div>
                    <div>
                        <label class="block text-gray-700 mb-2">Address</label>
                        <input type="text" name="address" value="123 Main Street"
                               class="w-full px-4 py-3 rounded-lg bg-white" disabled>
                    </div>
                </div>

                <!-- Postal Code -->
                <div>
                    <label class="block text-gray-700 mb-2">Postal Code</label>
                    <input type="text" name="postalCode" value="123456"
                           class="w-full px-4 py-3 rounded-lg bg-white" disabled>
                </div>

                <!-- Email -->
                <div class="space-y-2">
                    <label class="block text-gray-700">My email Address</label>
                    <div class="flex items-center gap-4 bg-gray-50 p-4 rounded-lg">
                        <div class="w-10 h-10 bg-blue-100 rounded-full flex items-center justify-center">
                            <svg class="w-6 h-6 text-blue-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                      d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />
                            </svg>
                        </div>
                        <div>
                            <p class="font-medium">alexarawles@gmail.com</p>
                            <p class="text-sm text-gray-500">1 month ago</p>
                        </div>
                    </div>
                </div>

                <!-- Booking History Link -->
                <div>
                    <a href="booking-history.jsp" 
                       class="inline-block text-blue-500 hover:text-blue-700 font-medium">
                        Check Booking History
                    </a>
                </div>

                <!-- Update Button (Hidden by default) -->
                <div id="updateBtn" class="text-center hidden">
                    <button type="submit" 
                            class="px-8 py-3 bg-green-500 text-white rounded-full hover:bg-green-600 transition-colors">
                        Update Profile
                    </button>
                </div>
            </form>
        </div>
    </main>

    <%@ include file="../common/footer.jsp" %>

    <script>
        function enableEdit() {
            // Enable all form inputs
            const inputs = document.querySelectorAll('#profileForm input');
            inputs.forEach(input => {
                input.disabled = false;
                input.classList.add('border', 'border-gray-300');
            });

            // Show update button
            document.getElementById('updateBtn').classList.remove('hidden');
        }

        function updateProfile(event) {
            event.preventDefault();
            
            // Here you would typically send the form data to your server
            // For now, we'll just show a success message
            alert('Profile updated successfully!');

            // Disable inputs and hide update button
            const inputs = document.querySelectorAll('#profileForm input');
            inputs.forEach(input => {
                input.disabled = true;
                input.classList.remove('border', 'border-gray-300');
            });
            document.getElementById('updateBtn').classList.add('hidden');
        }
    </script>
</body>
</html>