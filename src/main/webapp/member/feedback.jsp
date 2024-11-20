<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Feedback - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <style>
        .rating-star {
            @apply w-8 h-8 cursor-pointer text-gray-300;
        }
        .rating-star.active {
            @apply text-yellow-400;
        }
    </style>
</head>
<body class="bg-gray-50">
<%@ include file="../common/navigation_public.jsp" %>

    <%@ include file="../common/header.jsp" %>

    <main class="container mx-auto px-4 py-7">
        <div class="max-w-4xl mx-auto">
            <!-- Recent Bookings to Review -->
            <section class="mb-12">
                <h2 class="text-2xl font-bold mb-6">Recent Services to Review</h2>
                <div class="grid grid-cols-1 gap-6">
                    <% 
                        // Simulated booking data - replace with actual data from database
                        String[] services = {"House Cleaning", "Office Cleaning"};
                        String[] dates = {"Dec 18, 2024", "Dec 11, 2024"};
                        for(int i = 0; i < services.length; i++) {
                    %>
                    <div class="bg-white rounded-lg p-6 shadow-sm">
                        <div class="flex justify-between items-start mb-4">
                            <div>
                                <h3 class="text-xl font-bold"><%=services[i]%></h3>
                                <p class="text-gray-600">Service Date: <%=dates[i]%></p>
                            </div>
                            <button onclick="openFeedbackForm(<%=i%>)" 
                                    class="px-6 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                                Leave Feedback
                            </button>
                        </div>
                    </div>
                    <% } %>
                </div>
            </section>

            <!-- Past Reviews -->
            <section>
                <h2 class="text-2xl font-bold mb-6">Your Past Reviews</h2>
                <div class="grid grid-cols-1 gap-6">
                    <div class="bg-white rounded-lg p-6 shadow-sm">
                        <div class="flex justify-between items-start mb-4">
                            <div>
                                <h3 class="text-xl font-bold">House Cleaning</h3>
                                <p class="text-gray-600">Service Date: Dec 4, 2024</p>
                            </div>
                            <div class="flex gap-1">
                                <% for(int i = 0; i < 5; i++) { %>
                                <svg class="w-5 h-5 text-yellow-400" fill="currentColor" viewBox="0 0 20 20">
                                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                                </svg>
                                <% } %>
                            </div>
                        </div>
                        <p class="text-gray-700 mb-4">Great service! The cleaner was very professional and thorough.</p>
                        <div class="flex gap-4 text-sm text-gray-500">
                            <span>Cleanliness: 5/5</span>
                            <span>Punctuality: 5/5</span>
                            <span>Value: 4/5</span>
                        </div>
                    </div>
                </div>
            </section>
        </div>
    </main>

    <!-- Feedback Form Modal -->
    <div id="feedbackModal" class="fixed inset-0 bg-black bg-opacity-50 hidden" style="z-index: 1000;">
        <div class="max-w-2xl mx-auto my-20 p-6 bg-white rounded-lg">
            <div class="flex justify-between items-start mb-6">
                <h2 class="text-2xl font-bold">Leave Feedback</h2>
                <button onclick="closeFeedbackModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                    </svg>
                </button>
            </div>

            <form id="feedbackForm" onsubmit="submitFeedback(event)" class="space-y-6">
                <!-- Overall Rating -->
                <div>
                    <label class="block text-gray-700 mb-2">Overall Rating</label>
                    <div class="flex gap-2" id="overallRating">
                        <% for(int i = 1; i <= 5; i++) { %>
                        <svg class="rating-star" data-rating="<%=i%>" fill="currentColor" viewBox="0 0 20 20" onclick="setRating(this)">
                            <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                        </svg>
                        <% } %>
                    </div>
                </div>

                <!-- Category Ratings -->
                <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                    <div>
                        <label class="block text-gray-700 mb-2">Cleanliness</label>
                        <select class="w-full p-2 border rounded-lg">
                            <% for(int i = 1; i <= 5; i++) { %>
                            <option value="<%=i%>"><%=i%>/5</option>
                            <% } %>
                        </select>
                    </div>
                    <div>
                        <label class="block text-gray-700 mb-2">Punctuality</label>
                        <select class="w-full p-2 border rounded-lg">
                            <% for(int i = 1; i <= 5; i++) { %>
                            <option value="<%=i%>"><%=i%>/5</option>
                            <% } %>
                        </select>
                    </div>
                    <div>
                        <label class="block text-gray-700 mb-2">Value</label>
                        <select class="w-full p-2 border rounded-lg">
                            <% for(int i = 1; i <= 5; i++) { %>
                            <option value="<%=i%>"><%=i%>/5</option>
                            <% } %>
                        </select>
                    </div>
                </div>

                <!-- Feedback Type -->
                <div>
                    <label class="block text-gray-700 mb-2">Feedback Type</label>
                    <select class="w-full p-2 border rounded-lg">
                        <option value="compliment">Compliment</option>
                        <option value="suggestion">Suggestion</option>
                        <option value="complaint">Complaint</option>
                    </select>
                </div>

                <!-- Comments -->
                <div>
                    <label class="block text-gray-700 mb-2">Comments</label>
                    <textarea rows="4" 
                              class="w-full p-3 border rounded-lg resize-none"
                              placeholder="Share your experience..."></textarea>
                </div>

                <!-- Submit Button -->
                <div class="flex justify-end">
                    <button type="submit" 
                            class="px-6 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                        Submit Feedback
                    </button>
                </div>
            </form>
        </div>
    </div>

    <%@ include file="../common/footer.jsp" %>

    <script>
        // Rating functionality
        function setRating(star) {
            const rating = parseInt(star.getAttribute('data-rating'));
            const stars = document.querySelectorAll('.rating-star');
            stars.forEach((s, index) => {
                s.classList.toggle('active', index < rating);
            });
        }

        // Modal functionality
        function openFeedbackForm(serviceId) {
            document.getElementById('feedbackModal').classList.remove('hidden');
        }

        function closeFeedbackModal() {
            document.getElementById('feedbackModal').classList.add('hidden');
        }

        function submitFeedback(event) {
            event.preventDefault();
            // Here you would typically send the feedback data to your server
            alert('Thank you for your feedback!');
            closeFeedbackModal();
        }

        // Close modal when clicking outside
        document.getElementById('feedbackModal').addEventListener('click', function(event) {
            if (event.target === this) {
                closeFeedbackModal();
            }
        });
    </script>
</body>
</html>