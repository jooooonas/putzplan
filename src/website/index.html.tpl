<!DOCTYPE html>
<html lang="de">

<head>
    <meta charset="UTF-8" />
    <link rel="icon" type="image/svg+xml"
        href='data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><text x="50%" y="50%" font-size="80" dominant-baseline="middle" text-anchor="middle">🧹</text></svg>'>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Putzplan</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet" />
    <!-- <link rel="stylesheet" href="styles.css" /> -->
    <style>
        nav .hamburger {
            display: none;
            font-size: 28px;
            color: white;
            cursor: pointer;
        }


        /* Navigation Links */
        nav {
            background-color: #2d3748;
            height: 60px;
            margin-bottom: 2rem;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            /* center everything by default */
            position: relative;
            padding: 0 1rem;
        }

        /* Navigation Links */
        .nav-links {
            display: flex;
            justify-content: center;
        }

        nav a {
            color: white;
            /* White text */
            text-decoration: none;
            margin: 0 20px;
            font-size: 1rem;
            font-weight: 600;
            transition: color 0.3s ease, background-color 0.3s ease;
            padding: 0.5rem 1rem;
            border-radius: 8px;
        }

        nav a:hover {
            color: #f3f4f6;
            /* Lighter grey text on hover */
            background-color: #4a5568;
            /* Slightly lighter grey on hover */
        }

        nav a:active {
            color: #d1d5db;
            /* Lighter grey text when clicked */
            background-color: #2b2f3d;
            /* Even darker grey when active */
        }

        nav a.visiting {
            background-color: #4a5568;
            /* Slightly darker background for active link */
            color: #f3f4f6;
            /* Lighter text color */
            border-radius: 8px;
            /* Optional: Add rounded corners to the active link */
        }

        section {
            padding: 10px 15px;
            margin-top: 1rem;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        body {
            font-family: "Inter", sans-serif;
            background-color: #f9fafb;
            margin: 0;
            padding: 2rem;
            color: #333;
        }

        h1 {
            text-align: center;
            margin-bottom: 2rem;
            color: #111827;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background-color: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            table-layout: fixed;
        }

        th,
        td {
            padding: 1rem;
            text-align: center;
            border-bottom: 1px solid #e5e7eb;
        }

        th {
            background-color: #f3f4f6;
            font-weight: 600;
            color: #374151;
        }

        tr:last-child td {
            border-bottom: none;
        }

        .cleaned {
            background-color: #8fbc8f !important;
            color: white;
        }

        .success {
            color: #28a745
        }

        button {
            background-color: #3b82f6;
            color: white;
            border: none;
            border-radius: 8px;
            padding: 0.5rem 1rem;
            cursor: pointer;
            font-weight: 600;
            transition: background-color 0.2s ease;
            font-size: 0.875rem;
        }

        button:hover {
            background-color: #2563eb;
        }

        button:active {
            background-color: #1d4ed8;
        }

        .urgent {
            background-image: repeating-linear-gradient(45deg,
                    #f87171,
                    /* light red stripe */
                    #f87171 10px,
                    #fef2f2 10px,
                    #fef2f2 20px);
            /* color: #991b1b; */
            /* deep red text */
            font-weight: bold;
        }

        .expired {
            background-color: #e5e7eb;
            /* light grey */
            color: #6b7280;
            /* medium grey text */
            font-style: italic;
            /* opacity: 0.7; */
        }

        .emojis {
            position: absolute;
            bottom: -100px;
            font-size: 40px;
            animation: float 5s ease-in infinite;
            z-index: 10000;
            /* Each emoji also has a high z-index */
        }

        .mobile-title {
            display: none;
            color: white;
            font-weight: 600;
            font-size: 1rem;
            margin-left: 1rem;
            flex-grow: 1;
        }

        @keyframes float {
            0% {
                transform: translateY(0);
            }

            100% {
                transform: translateY(-100vh);
            }

            from {
                opacity: 0;
            }

            to {
                opacity: 1;
            }
        }

        @media (max-width: 600px) {
            body {
                padding: 1rem;
            }

            h1 {
                font-size: 1.5rem;
            }

            .table-container {
                overflow-x: auto;
                -webkit-overflow-scrolling: touch;
            }

            table {
                width: 100%;
                font-size: 0.875rem;
            }

            th {
                justify-content: center;
                align-items: center;
            }

            td {
                justify-content: center;
                align-items: center;
            }

            button {
                padding: 0.5rem 0.5rem;
                font-size: 0.875rem;
            }

            #celebration {
                position: absolute;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                overflow: hidden;
            }

            nav {
                background-color: #2d3748;
                height: 60px;
                margin-bottom: 2rem;
                border-radius: 8px;
                display: flex;
                align-items: center;
                justify-content: left;
                /* Center nav-links */
                position: relative;
                padding: 0 1rem;
            }

            nav .hamburger {
                display: block;
                font-size: 28px;
                color: white;
                cursor: pointer;
                position: absolute;
                left: 1rem;
            }



            .nav-links {
                display: none;
                /* Hide the navigation links by default */
                flex-direction: column;
                align-items: center;
                width: 100%;
                background-color: #2d3748;
                /* Match background to navbar */
                padding: 1rem 0;
                position: absolute;
                top: 60px;
                /* Position links below the navbar */
                left: 0;
                border-radius: 8px;
            }

            .nav-links.active {
                display: flex;
                /* Show links when the hamburger is clicked */
            }

            nav a {
                margin: 0.5rem 0;
                /* Reduced margin between links */
                font-size: 1.2rem;
                /* Slightly larger font for easier tap */
                padding: 0.8rem 1rem;
                /* More padding for easier tap targets */
                text-align: left;
                /* Align the links to the left */
            }

            .mobile-title {
                display: block;
                position: absolute;
                /* Take it out of normal flow */
                left: 50%;
                /* Position in the center */
                transform: translateX(-50%);
                /* Adjust to perfectly center it */
            }

        }
    </style>
</head>

<body>
    <!-- Navigation Menu -->
    <nav>
        <!-- Hamburger Icon -->
        <div class="hamburger" onclick="toggleMenu()">
            &#9776;
        </div>
        <div class="mobile-title" id="mobile-title"></div>
        <!-- Navigation Links -->
        <div class="nav-links">
            <a id="nav-putzplan" href="#" onclick="showSection('putzplan')">Putzplan</a>
            <a id="nav-statistics" href="#" onclick="showSection('statistics')">Statistics</a>
            <a id="nav-rules" href="#" onclick="showSection('rules')">Rules</a>
            <a id="nav-halloffame" href="#" onclick="showSection('halloffame')">Hall of Fame</a>

        </div>
    </nav>

    <!-- Sections -->
    <section id="putzplan">

        <!-- <h1>Putzplan</h1> -->
        <div class="table-container" id="div-table-container">
            <table>
                <thead>
                    <tr>
                        <th>Datum</th>
                        <th>Boden</th>
                        <th>Küche</th>
                        <th>Bäder</th>
                    </tr>
                </thead>
                <tbody id="putzplan-body">
                </tbody>
            </table>
        </div>
    </section>

    <section id="statistics">
        <p>
            <strong>WG-Putzstatistik:</strong><br><br>
            Hier siehst du, wie oft jede Person ihren Putzdienst fristgerecht erledigt hat und wie oft gegen die Regeln
            verstoßen wurde (z. B. zu spät geputzt oder nicht eingetragen).<br><br>
        </p>
        <table>
            <thead>
                <tr>
                    <th>Name</th>
                    <th>✅</th>
                    <th>❌</th>
                </tr>
            </thead>
            <tbody id="statistics-body">
            </tbody>
        </table>
    </section>

    <section id="rules">
        <p>
            <strong>Putzregeln der WG:</strong><br><br>
            Der reguläre Putztag ist Sonntag. Bis Dienstag um Mitternacht darf man sich allerdings verspäten, ohne
            Konsequenzen.<br><br>
            Wer seinen Dienst nicht erledigt oder vergisst, sich rechtzeitig einzutragen, muss entweder einen Kasten
            Bier spendieren oder ein gemeinsames WG-Essen zubereiten.<br><br>
            Es gibt drei Putzdienste:<br>
        <ul>
            <li><strong>Boden:</strong> Alle Böden in Flur, Küche und Bädern müssen gründlich gesaugt und gewischt
                werden.</li>
            <li><strong>Küche:</strong> Alle Oberflächen in der Küche inklusive Esstisch reinigen und Unordnung
                beseitigen.</li>
            <li><strong>Bäder:</strong> Waschbecken, Badewanne, Toilette und Spiegel reinigen.</li>
        </ul>
        </p>

    </section>

    <section id="halloffame">
        <p>Hier glänzen die echten Helden des Alltags: Wer regelmäßig putzt, landet auf dieser glorreichen Liste – Ruhm,
            Ehre und neidische Blicke inklusive.</p>
    </section>


    <script>
        const sectionToHeaderMapping = { "putzplan": "Putzplan", "statistics": "Statistics", "rules": "Our rules", "halloffame": "Hall of Fame 🏆" }
        // we send requests back to the cloudfront distribution which hosts our static website and will route these requests to our backend (lambdas)
        const url = `https://$${window.location.hostname}/api`
        // also extract the signed URL parameters for further calls to cloudfront
        const params = new URLSearchParams(window.location.search);
        const queryParams = {};
        params.forEach((value, key) => {
            queryParams[key] = value;
        });
        const today = new Date()
        today.setHours(0, 0, 0, 0);
        const tolerancedDelay = 3
        const msInDay = 24 * 60 * 60 * 1000;

        function getNextSundays(countNext, countPrev, minDate = null) {
            const sundays = [];

            // Clone today for manipulation
            let date = new Date(today);

            if (minDate) {
                minDate.setHours(0, 0, 0, 0);
            }

            // Step back to previous Sunday (or today if Sunday)
            const dayOfWeek = date.getDay(); // 0 = Sunday
            const previousSundayOffset = dayOfWeek === 0 ? -7 : -dayOfWeek;

            // Add the two previous Sundays
            for (let i = countPrev - 1; i >= 0; i--) {
                const pastSunday = new Date(date);
                pastSunday.setDate(pastSunday.getDate() + previousSundayOffset - (7 * i));
                if (!minDate || pastSunday >= minDate) {
                    sundays.push(pastSunday);
                }
            }

            // Start from today (if Sunday) or next Sunday
            date.setDate(date.getDate() + ((7 - dayOfWeek) % 7));

            // Add upcoming Sundays
            for (let i = 0; i < countNext; i++) {
                sundays.push(new Date(date));
                date.setDate(date.getDate() + 7);
            }

            return sundays;
        }

        function formatDate(date) {
            return `$${date.getFullYear()}-$${(date.getMonth() + 1).toString().padStart(2, "0")}-$${date.getDate().toString().padStart(2, "0")}`;
        }

        function getCurrentDutyDate() {
            const daysUntilTuesday = (9 - today.getDay()) % 7;
            const currentDutyDate = new Date(today)
            currentDutyDate.setDate(currentDutyDate.getDate() + daysUntilTuesday - 2)
            currentDutyDate.setHours(0, 0, 0, 0)
            return currentDutyDate
        }

        function isBetweenPreviousAndNextTuesday(dateToCheck) {
            // Calculate previous Tuesday
            const prevTuesday = new Date(today);
            const daysSinceTuesday = (today.getDay() + 5) % 7 // E.g. Wed (3) → 1 day since Tuesday
            if (daysSinceTuesday == 0) {
                prevTuesday.setDate(today.getDate() - 7)
            } else {
                prevTuesday.setDate(today.getDate() - daysSinceTuesday);
            }
            prevTuesday.setHours(23, 59, 59, 999);

            // Calculate next Tuesday (inclusive)
            const nextTuesday = new Date(today);
            const daysUntilTuesday = (9 - today.getDay()) % 7;
            nextTuesday.setDate(today.getDate() + daysUntilTuesday);
            nextTuesday.setHours(23, 59, 59, 999); // Include entire day

            return dateToCheck > prevTuesday && dateToCheck <= nextTuesday;
        }

        function getAssignmentForDate(date, startDateString, cleaners, rooms) {
            startDate = new Date(startDateString)
            startDate.setHours(0, 0, 0, 0);
            count_weeks = (date - startDate) / (msInDay * 7)
            rotation_id = count_weeks % cleaners.length
            rotated_cleaners = cleaners.slice(rotation_id).concat(cleaners.slice(0, rotation_id))
            assignment = rotated_cleaners.slice(0, rooms.length)
            return assignment
        }

        function createRow(names, rooms, startDate, date, rowIndex, cleanedRooms) {
            const row = document.createElement("tr");
            const formattedDate = `$${date.getDate()}.$${date.getMonth() + 1}.`;
            const dateCell = document.createElement("td");
            dateCell.textContent = formattedDate;
            row.appendChild(dateCell);
            const assignment = getAssignmentForDate(date, startDate, names, rooms)

            const accurateToday = new Date()
            if (date < today && date.getTime() + tolerancedDelay * msInDay >= accurateToday) {
                row.classList.add("urgent")
            } else if (date < today) {
                row.classList.add("expired")
            }

            for (let i = 0; i < 3; i++) {
                const name = assignment[i]
                const room = rooms[i];
                const cell = document.createElement("td");
                if (isBetweenPreviousAndNextTuesday(date)) {
                    // create buttons to mark rooms as cleaned
                    const btn = document.createElement("button");
                    btn.textContent = name;
                    btn.id = `btn-row$${rowIndex}-room$${room}`;



                    // Check if this room is in the cleanedRooms array
                    const cleanedRoom = cleanedRooms.find(cleaned => cleaned["room_name"] === room);
                    if (cleanedRoom) {
                        // Add the "cleaned" class before appending the button
                        btn.classList.add("cleaned");
                    }

                    btn.onclick = () => {
                        const entry = { "room_name": room, "duty_date": formatDate(date), "cleaned_by": name }
                        if (btn.classList.contains("cleaned")) {
                            delete_entry(entry, () => btn.classList.toggle("cleaned"))
                        } else {
                            showEmojis("✅", "😀")
                            add_entry(entry, () => {
                                btn.classList.toggle("cleaned")
                                showEmojis("✅", "😀")
                            })
                        }
                    };
                    cell.appendChild(btn);
                } else {
                    cell.textContent = name;
                    cell.id = `date$${formatDate(date)}-room$${room}-cleaner$${name}`
                }
                row.appendChild(cell);
            }

            return row;
        }

        async function showStatistics(cleaners, hits, misses) {
            const statisticBody = document.getElementById("statistics-body");
            cleaners.forEach((cleaner, i) => {
                const row = document.createElement("tr");
                const name = document.createElement("td");
                name.textContent = cleaner
                const hitsCell = document.createElement("td");
                hitsCell.textContent = hits[cleaner]
                const missesCell = document.createElement("td");
                missesCell.textContent = misses[cleaner]

                row.appendChild(name)
                row.appendChild(hitsCell)
                row.appendChild(missesCell)
                statisticBody.appendChild(row)
            })
        }

        async function markCleaned(cleaner_list) {
            cleaner_list.forEach((entry) => {
                cell = document.getElementById(`date$${entry["duty_date"]}-room$${entry["room_name"]}-cleaner$${entry["cleaned_by"]}`)
                if (cell != undefined)
                    cell.classList.add("success")
            })
        }

        async function generateTable() {
            const metadata = await get_metadata()
            const startOfCleaningEra = new Date(metadata["startOfPutzplanDate"])
            startOfCleaningEra.setHours(0, 0, 0, 0)
            const nextSunday = getCurrentDutyDate()
            const cleanedRooms = await get_entries(formatDate(nextSunday));

            const tbody = document.getElementById("putzplan-body");
            const sundays = getNextSundays(10, 2, startOfCleaningEra);

            sundays.forEach((date, i) => {
                const row = createRow(metadata["cleaners"], metadata["rooms"], metadata["startOfPutzplanDate"], date, i, cleanedRooms);
                tbody.appendChild(row);
                if (date < today)
                    get_entries_callback(formatDate(date), markCleaned)
            });

            showStatistics(metadata["cleaners"], metadata["hits"], metadata["misses"])
        }

        generateTable();

        async function get_entry(roomName, date) {
            const read_url = new URL(url + "/entries")
            read_url.search = new URLSearchParams({
                Policy: queryParams["Policy"],
                Signature: queryParams["Signature"],
                "Key-Pair-Id": queryParams["Key-Pair-Id"],
                room_name: roomName,
                duty_date: date,
            })
            response = await fetch(read_url)
            result = await response.json()
            console.log("GET entry Response:", data);
            return data;
        }

        async function get_entries(date) {
            const read_url = new URL(url + "/entries")
            read_url.searchParams.append("duty_date", date)
            read_url.search = new URLSearchParams({
                Policy: queryParams["Policy"],
                Signature: queryParams["Signature"],
                "Key-Pair-Id": queryParams["Key-Pair-Id"],
                duty_date: date,
            })
            response = await fetch(read_url)
            data = await response.json()
            console.log("GET entries Response:", data);
            return data;
        }

        async function get_entries_callback(date, callback) {
            const read_url = new URL(url + "/entries")
            read_url.search = new URLSearchParams({
                Policy: queryParams["Policy"],
                Signature: queryParams["Signature"],
                "Key-Pair-Id": queryParams["Key-Pair-Id"],
                duty_date: date,
            })
            response = await fetch(read_url)
            response = fetch(read_url)
                .then((response) => response.json())
                .then((data) => callback(data))
        }

        async function get_metadata() {
            const read_url = new URL(url + "/metadata")
            read_url.search = new URLSearchParams({
                Policy: queryParams["Policy"],
                Signature: queryParams["Signature"],
                "Key-Pair-Id": queryParams["Key-Pair-Id"],
            })
            response = await fetch(read_url)
            data = await response.json()
            console.log("GET metadata Response:", data);
            return data;
        }

        function delete_entry(data, onSuccess) {
            const deleteUrl = new URL(url + "/delete_entry");
            deleteUrl.search = new URLSearchParams(queryParams).toString();
            fetch(deleteUrl, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify(data)
            })
                .then(response => onSuccess())
                .catch(error => console.error("Error on delete:", error));
        }

        function add_entry(data, onSuccess) {
            const addUrl = new URL(url + "/add_entry");
            addUrl.search = new URLSearchParams(queryParams).toString();
            fetch(addUrl, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify(data)
            })
                .then(response => onSuccess())
                .catch(error => console.error("Error on add:", error));
        }

        // Show some emojis
        function showEmojis(emoji1, emoji2) {
            // Remove any previous celebration
            const oldCelebration = document.getElementById("celebration");
            if (oldCelebration) oldCelebration.remove();

            // Create balloon container
            const celebrationContainer = document.createElement("div");
            celebrationContainer.id = "celebration";
            celebrationContainer.style.position = "fixed";
            celebrationContainer.style.top = "0";
            celebrationContainer.style.left = "0";
            celebrationContainer.style.width = "100%";
            celebrationContainer.style.height = "100%";
            celebrationContainer.style.overflow = "hidden";
            celebrationContainer.style.pointerEvents = "none";
            celebrationContainer.style.zIndex = 9999; // Ensure it's on top

            for (let i = 0; i < 20; i++) {
                const emojiContainer = document.createElement("div");
                emojiContainer.className = "emojis";
                emojiContainer.textContent = Math.random() > 0.5 ? emoji1 : emoji2
                emojiContainer.style.left = `$${Math.random() * 100}%`;
                emojiContainer.style.animationDelay = `$${Math.random() * 2}s`;
                celebrationContainer.appendChild(emojiContainer);
            }

            document.body.appendChild(celebrationContainer);

            // Remove after 6.5 seconds
            setTimeout(() => {
                celebrationContainer.remove();
            }, 6500);
        }

        // Toggle the visibility of the menu on mobile
        function toggleMenu() {
            const navLinks = document.querySelector(".nav-links");
            navLinks.classList.toggle("active");
        }

        // Function to show the clicked section and hide others
        function showSection(sectionId) {
            // First, hide all sections
            let sections = document.querySelectorAll("section");
            sections.forEach(function (section) {
                section.style.display = "none";
            });

            // Then, show the clicked section
            let sectionToShow = document.getElementById(sectionId);
            sectionToShow.style.display = "block";

            // Hide the nav bar if small screen
            const navLinks = document.querySelector(".nav-links");
            navLinks.classList.remove("active");

            // Update mobile title
            const mobileTitle = document.getElementById("mobile-title");
            if (mobileTitle) {
                const header = sectionToHeaderMapping[sectionId];
                mobileTitle.textContent = header ? header : "";
            }

            // Highlight the active section in the navbar
            const navActiveLinks = document.querySelectorAll("nav a");
            navActiveLinks.forEach(function (link) {
                link.classList.remove("visiting"); // Remove active class from all links
            });

            // Add active class to the clicked link
            const activeLink = document.getElementById(`nav-$${sectionId}`);
            if (activeLink) {
                activeLink.classList.add("visiting");
            }
        }

        // Show the home section by default
        window.onload = function () {
            showSection("putzplan");
        }


        // Close menu when clicking outside of it
        document.addEventListener("click", function (event) {
            const nav = document.querySelector("nav");
            const navLinks = document.querySelector(".nav-links");
            const hamburger = document.querySelector(".hamburger");

            // Only close if menu is open and the click is outside nav
            if (navLinks.classList.contains("active") && !nav.contains(event.target)) {
                navLinks.classList.remove("active");
            }
        });

    </script>
</body>

</html>