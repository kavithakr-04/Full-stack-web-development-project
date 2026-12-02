from django.db import models
from django.contrib.auth.models import User


class Booking(models.Model):
    customer_name = models.CharField(max_length=100)
    email = models.EmailField()
    phone = models.CharField(max_length=15)

    movie = models.CharField(max_length=100)
    date = models.DateField()
    showtime = models.CharField(max_length=20)
    tickets = models.IntegerField()
    seat = models.CharField(max_length=100)

    requests = models.TextField(blank=True)
    terms = models.BooleanField(default=False)
    id_card = models.FileField(upload_to='id_cards/', null=True, blank=True)
    booked_at = models.DateTimeField(auto_now_add=True, null=True, blank=True)
    booking_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.booking_code:
            self.booking_code = f"BK_{500 + self.id}"
            super().save(update_fields=['booking_code'])

    def __str__(self):
        return self.customer_name


# TABLE 1: CustomerProfile (Extends Django's User with app-specific details & roles)
class CustomerProfile(models.Model):
    ROLE_CHOICES = [
        ('CUSTOMER', 'Customer'),
        ('ADMIN', 'Admin'),
    ]

    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='profile')
    phone = models.CharField(max_length=15, unique=True)
    id_proof = models.FileField(upload_to='id_proofs/', blank=True, null=True)
    role = models.CharField(max_length=10, choices=ROLE_CHOICES, default='CUSTOMER')
    profile_code = models.CharField(max_length=20, unique=True, blank=True, null=True)
    profile_image = models.ImageField(upload_to='profile_images/', blank=True, null=True)

    class Meta:
        constraints = [
            models.CheckConstraint(
                condition=models.Q(role__in=['CUSTOMER', 'ADMIN']),
                name='valid_customer_role'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.profile_code:
            self.profile_code = f"PRF_{300 + self.id}"
            super().save(update_fields=['profile_code'])

    def __str__(self):
        return f"{self.user.username} ({self.role})"


# TABLE 2: Movie (Stores movie catalog metadata and poster paths)
class Movie(models.Model):
    title = models.CharField(max_length=150, unique=True)
    genre = models.CharField(max_length=50)
    duration_mins = models.PositiveIntegerField()
    language = models.CharField(max_length=30, default='English')
    poster = models.ImageField(upload_to='movie_posters/', blank=True, null=True)
    poster_path = models.CharField(max_length=255, blank=True, null=True)
    is_active = models.BooleanField(default=True)
    movie_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    class Meta:
        constraints = [
            models.CheckConstraint(
                condition=models.Q(duration_mins__gt=0),
                name='valid_movie_duration'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.movie_code:
            self.movie_code = f"MOV_{100 + self.id}"
            super().save(update_fields=['movie_code'])

    def __str__(self):
        return f"{self.title} ({self.language})"


# TABLE 3: Showtime (Schedules a Movie on a Screen at a daily Show Time)
class Showtime(models.Model):
    SCREEN_CHOICES = [
        ('Screen 1 - IMAX', 'Screen 1 - IMAX'),
        ('Screen 2 - Dolby Atmos', 'Screen 2 - Dolby Atmos'),
        ('Screen 3 - Classic', 'Screen 3 - Classic'),
    ]

    movie = models.ForeignKey(Movie, on_delete=models.CASCADE, related_name='showtimes')
    screen_name = models.CharField(max_length=50, choices=SCREEN_CHOICES, default='Screen 1 - IMAX')
    show_date = models.DateField(null=True, blank=True)
    show_time = models.TimeField()
    showtime_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=['movie', 'screen_name', 'show_time'],
                name='unique_screen_show_slot'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.showtime_code:
            self.showtime_code = f"SHW_{200 + self.id}"
            super().save(update_fields=['showtime_code'])

    def __str__(self):
        return f"{self.movie.title} | {self.screen_name} ({self.show_time.strftime('%I:%M %p')})"


# TABLE 4: SeatTier (Defines Gold, Diamond, and Platinum seating tiers and prices)
class SeatTier(models.Model):
    tier_name = models.CharField(max_length=30, unique=True)
    base_price = models.DecimalField(max_digits=7, decimal_places=2)
    description = models.CharField(max_length=100, blank=True, default='Standard seating')
    tier_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    class Meta:
        constraints = [
            models.CheckConstraint(
                condition=models.Q(base_price__gt=0),
                name='valid_tier_base_price'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.tier_code:
            self.tier_code = f"TR_{600 + self.id}"
            super().save(update_fields=['tier_code'])

    def __str__(self):
        return f"{self.tier_name} (₹{self.base_price})"


# TABLE 5: Seat (Individual seats in the auditorium linked to a SeatTier)
class Seat(models.Model):
    tier = models.ForeignKey(SeatTier, on_delete=models.CASCADE, related_name='seats')
    row_label = models.CharField(max_length=5)
    seat_number = models.PositiveIntegerField()
    is_active = models.BooleanField(default=True)
    seat_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=['row_label', 'seat_number'],
                name='unique_seat_position'
            ),
            models.CheckConstraint(
                condition=models.Q(seat_number__gt=0),
                name='valid_seat_number'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.seat_code:
            self.seat_code = f"ST_{700 + self.id}"
            super().save(update_fields=['seat_code'])

    def __str__(self):
        return f"{self.row_label}{self.seat_number} ({self.tier.tier_name})"
# TABLE 6: TicketReservation (Master reservation record linking CustomerProfile and Showtime)
class TicketReservation(models.Model):
    STATUS_CHOICES = [
        ('CONFIRMED', 'Confirmed'),
        ('CANCELLED', 'Cancelled'),
    ]

    customer = models.ForeignKey(CustomerProfile, on_delete=models.CASCADE, related_name='bookings')
    showtime = models.ForeignKey(Showtime, on_delete=models.CASCADE, related_name='bookings')
    total_amount = models.DecimalField(max_digits=8, decimal_places=2, default=0.00)
    booking_status = models.CharField(max_length=15, choices=STATUS_CHOICES, default='CONFIRMED')
    booked_at = models.DateTimeField(auto_now_add=True)
    reservation_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    class Meta:
        constraints = [
            models.CheckConstraint(
                condition=models.Q(total_amount__gte=0),
                name='valid_booking_amount'
            ),
            models.CheckConstraint(
                condition=models.Q(booking_status__in=['CONFIRMED', 'CANCELLED']),
                name='valid_booking_status'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.reservation_code:
            self.reservation_code = f"RES_{400 + self.id}"
            super().save(update_fields=['reservation_code'])

    def __str__(self):
        return f"Booking #{self.id} - {self.customer.user.username} ({self.showtime.movie.title})"


# TABLE 7: ReservationSeat (Junction Table resolving M:N between TicketReservation and Seat)
class ReservationSeat(models.Model):
    reservation = models.ForeignKey(TicketReservation, on_delete=models.CASCADE, related_name='reserved_seats')
    seat = models.ForeignKey(Seat, on_delete=models.CASCADE, related_name='seat_bookings')
    showtime = models.ForeignKey(Showtime, on_delete=models.CASCADE, related_name='booked_seats')
    reservation_seat_code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=['showtime', 'seat'],
                name='prevent_double_booking_per_show'
            )
        ]

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if not self.reservation_seat_code:
            self.reservation_seat_code = f"RS_{800 + self.id}"
            super().save(update_fields=['reservation_seat_code'])

    def __str__(self):
        return f"{self.showtime} - Seat {self.seat.row_label}{self.seat.seat_number}"