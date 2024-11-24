<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>About Us - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <main class="container mx-auto px-4 py-12">
        <!-- Hero Section -->
        <section class="text-center mb-20">
            <h1 class="text-4xl font-bold mb-6">We Are JanitorPro</h1>
            <p class="text-gray-600 max-w-3xl mx-auto">
                Your trusted partner in maintaining clean, healthy, and comfortable spaces. 
                We bring professional cleaning expertise right to your doorstep.
            </p>
        </section>

        <!-- Stats Section -->
        <section class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-20">
            <div class="bg-white p-8 rounded-lg text-center shadow-sm">
                <h3 class="text-3xl font-bold text-yellow-500 mb-2">10+</h3>
                <p class="text-gray-600">Years of Experience</p>
            </div>
            <div class="bg-white p-8 rounded-lg text-center shadow-sm">
                <h3 class="text-3xl font-bold text-yellow-500 mb-2">5000+</h3>
                <p class="text-gray-600">Happy Customers</p>
            </div>
            <div class="bg-white p-8 rounded-lg text-center shadow-sm">
                <h3 class="text-3xl font-bold text-yellow-500 mb-2">50+</h3>
                <p class="text-gray-600">Professional Cleaners</p>
            </div>
        </section>

        <!-- Our Story Section -->
        <section class="mb-20">
            <h2 class="text-3xl font-bold text-center mb-8">Our Story</h2>
            <div class="bg-white rounded-lg p-8 shadow-sm max-w-3xl mx-auto">
                <p class="text-gray-600 mb-6">
                    Founded in 2014, JanitorPro began with a simple mission: to provide 
                    professional cleaning services that exceed expectations. What started 
                    as a small team of dedicated cleaners has grown into a full-service 
                    cleaning company serving thousands of satisfied customers.
                </p>
                <p class="text-gray-600">
                    We understand that every space is unique, and every client has different 
                    needs. That's why we've developed a range of customizable cleaning 
                    services that can be tailored to your specific requirements.
                </p>
            </div>
        </section>

        <!-- Our Values Section -->
        <section class="mb-20">
            <h2 class="text-3xl font-bold text-center mb-8">Our Values</h2>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                <div class="bg-white p-8 rounded-lg shadow-sm text-center">
                    <h3 class="text-xl font-bold mb-4">Quality Assurance</h3>
                    <p class="text-gray-600">We maintain the highest standards in cleaning and customer service</p>
                </div>
                <div class="bg-white p-8 rounded-lg shadow-sm text-center">
                    <h3 class="text-xl font-bold mb-4">Reliability</h3>
                    <p class="text-gray-600">Punctual, consistent, and dependable service every time</p>
                </div>
                <div class="bg-white p-8 rounded-lg shadow-sm text-center">
                    <h3 class="text-xl font-bold mb-4">Customer Satisfaction</h3>
                    <p class="text-gray-600">Your happiness is our top priority</p>
                </div>
            </div>
        </section>

        <!-- Team Section -->
        <section class="mb-20">
            <h2 class="text-3xl font-bold text-center mb-8">Our Leadership Team</h2>
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
                <div class="bg-white rounded-lg p-6 text-center shadow-sm">
                    <h3 class="text-xl font-bold mb-1">Swan Yee Htet</h3>
                    <p class="text-yellow-500 mb-2">CEO & Founder</p>
                    <p class="text-gray-600 text-sm">10+ years in cleaning industry</p>
                </div>
                <div class="bg-white rounded-lg p-6 text-center shadow-sm">
                    <h3 class="text-xl font-bold mb-1">Min Thit Khine</h3>
                    <p class="text-yellow-500 mb-2">Operations Manager</p>
                    <p class="text-gray-600 text-sm">8+ years experience</p>
                </div>
                <div class="bg-white rounded-lg p-6 text-center shadow-sm">
                    <h3 class="text-xl font-bold mb-1">Pham Hanni</h3>
                    <p class="text-yellow-500 mb-2">Customer Service Head</p>
                    <p class="text-gray-600 text-sm">5+ years experience</p>
                </div>
                <div class="bg-white rounded-lg p-6 text-center shadow-sm">
                    <h3 class="text-xl font-bold mb-1">Hwang Yeji</h3>
                    <p class="text-yellow-500 mb-2">Quality Assurance</p>
                    <p class="text-gray-600 text-sm">7+ years experience</p>
                </div>
            </div>
        </section>

        <!-- Call to Action -->
        <section class="text-center">
            <h2 class="text-3xl font-bold mb-6">Ready to Experience Our Service?</h2>
            <a href="<%=request.getContextPath()%>/public/services.jsp" 
               class="inline-block px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500">
                Book Now
            </a>
        </section>
    </main>
</body>
</html>