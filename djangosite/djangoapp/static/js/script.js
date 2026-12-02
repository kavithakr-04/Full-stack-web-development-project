document.addEventListener('DOMContentLoaded', function () {
    const form = document.querySelector('.booking-form');

    if (form) {
        form.addEventListener('submit', function (event) {
            // 1. READ VALUES ENTERED IN INPUT FIELDS
            const name = document.getElementById('customer-name').value.trim();
            const email = document.getElementById('email').value.trim();
            const phone = document.getElementById('phone').value.trim();
            const movie = document.getElementById('movie').value;
            const date = document.getElementById('date').value;
            const showtime = document.getElementById('showtime').value;
            const ticketCount = parseInt(document.getElementById('tickets').value);
            const seatValue = document.getElementById('seat').value.trim();
            const termsChecked = document.getElementById('terms').checked;

            // 2. VALIDATE USER INPUT
            if (name === "") {
                alert("Error: Please enter your Full Name.");
                event.preventDefault();
                return;
            }

            if (email === "" || !email.includes("@")) {
                alert("Error: Please enter a valid Email Address.");
                event.preventDefault();
                return;
            }

            if (phone.length < 10) {
                alert("Error: Please enter a valid 10-digit Phone Number.");
                event.preventDefault();
                return;
            }

            if (movie === "" || date === "" || showtime === "") {
                alert("Error: Please select a Movie, Date, and Showtime.");
                event.preventDefault();
                return;
            }

            if (!seatValue || isNaN(ticketCount) || ticketCount < 1 || ticketCount > 10) {
                alert("Error: Please select between 1 and 10 seats from the grid.");
                event.preventDefault();
                return;
            }

            if (!termsChecked) {
                alert("Error: You must confirm that the details entered are correct.");
                event.preventDefault();
                return;
            }

            // 3. CALCULATE TOTAL PRICE BY TIER (Gold: 150, Diamond: 220, Platinum: 300)
            const seatsArray = seatValue.split(',').map(s => s.trim());
            let totalPrice = 0;

            seatsArray.forEach(seat => {
                const row = seat.charAt(0).toUpperCase();
                if (['A', 'B', 'C'].includes(row)) {
                    totalPrice += 150; // Gold
                } else if (['D', 'E', 'F'].includes(row)) {
                    totalPrice += 220; // Diamond
                } else if (['G', 'H', 'I'].includes(row)) {
                    totalPrice += 300; // Platinum
                }
            });

            // 4. ASK FOR CONFIRMATION BEFORE SUBMITTING TO DJANGO
            const confirmationMessage =
                `--- Booking Summary ---\n` +
                `Name: ${name}\n` +
                `Movie: ${movie}\n` +
                `Showtime: ${date} at ${showtime}\n` +
                `Seats: ${seatValue} (${ticketCount} tickets)\n` +
                `Total Price: Rs. ${totalPrice}\n\n` +
                `Click OK to proceed to payment!`;

            if (!confirm(confirmationMessage)) {
                // Only stop submission if user clicks Cancel
                event.preventDefault();
            }
            // If user clicks OK, the form submits normally to Django's AddBooking view!
        });
    }
});