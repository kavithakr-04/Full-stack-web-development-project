from django.shortcuts import render, redirect, get_object_or_404
from .models import (Booking, CustomerProfile, Movie, Showtime, SeatTier, Seat, TicketReservation, ReservationSeat)
from django.contrib.auth.models import Group, User
from functools import wraps
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.forms import UserCreationForm
from django.contrib.auth.decorators import login_required
from django.http import HttpResponse, JsonResponse
from .forms import MovieForm, ShowtimeForm, SeatTierForm, SeatForm
from django.db.models import Q
from django.contrib import messages
from django.db import IntegrityError
import os
from datetime import datetime


# ROLE CHECKING DECORATOR
def role_required(role):
    def decorator(view_func):
        @wraps(view_func)
        @login_required(login_url='login')
        def wrapper(request, *args, **kwargs):
            # Allow superusers on Admin pages only
            if role == 'Admin' and request.user.is_superuser:
                return view_func(request, *args, **kwargs)

            if request.user.groups.filter(name=role).exists():
                return view_func(request, *args, **kwargs)

            # If an Admin tries to open a User page, send them straight to manage_catalog
            if request.user.is_superuser or request.user.groups.filter(name='Admin').exists():
                return redirect('manage_catalog')

            return render(request, 'djangoapp/access_denied.html', status=403)
        return wrapper
    return decorator


@role_required('User')
def Page1(request):
    query = request.GET.get('q', '').strip()
    movies = Movie.objects.filter(is_active=True)

    if query:
        movies = movies.filter(title__icontains=query)

    showtimes = Showtime.objects.select_related('movie').filter(movie__in=movies)

    return render(request, 'djangoapp/Page1.html', {
        'movies': movies,
        'showtimes': showtimes,
        'query': query,
    })


@role_required('User')
def Page2(request):
    movies = Movie.objects.filter(is_active=True).prefetch_related('showtimes')
    return render(request, 'djangoapp/Page2.html', {
        'movies': movies,
    })


@role_required('User')
def Page3(request):
    movies = Movie.objects.filter(is_active=True)
    showtimes = Showtime.objects.select_related('movie').all()

    user_phone = ""
    if request.user.is_authenticated:
        profile = CustomerProfile.objects.filter(user=request.user).first()
        if profile and profile.phone and not profile.phone.startswith(("00000", "90000", "99999")):
            user_phone = profile.phone

    # COOKIE: Save preferred seat tier in browser when submitted
    if request.method == 'POST' and 'preferred_tier' in request.POST:
        preferred_tier = request.POST.get('preferred_tier', 'Gold')
        selected_movie = request.session.get('last_movie', '')
        bookings = Booking.objects.filter(movie=selected_movie) if selected_movie else Booking.objects.all()
        booked_seats = [s.strip() for b in bookings if b.seat for s in b.seat.split(',')]

        context = {
            'movies': movies,
            'showtimes': showtimes,
            'selected_movie': selected_movie,
            'booked_seats': booked_seats,
            'session_name': request.session.get('customer_name', request.user.username),
            'preferred_tier': preferred_tier,
            'user_phone': user_phone,
        }
        response = render(request, 'djangoapp/Page3.html', context)
        response.set_cookie('preferred_tier', preferred_tier, max_age=86400 * 7)
        return response

    # SESSION: Save or read last selected movie on server
    movie_param = request.GET.get('movie')
    if movie_param:
        request.session['last_movie'] = movie_param
    selected_movie = request.session.get('last_movie', '')

    session_name = request.session.get('customer_name', request.user.username)
    preferred_tier = request.COOKIES.get('preferred_tier', 'Gold')

    if selected_movie:
        bookings = Booking.objects.filter(movie=selected_movie)
    else:
        bookings = Booking.objects.all()

    booked_seats = []
    for b in bookings:
        if b.seat:
            booked_seats.extend([s.strip() for s in b.seat.split(',')])

    context = {
        'movies': movies,
        'showtimes': showtimes,
        'selected_movie': selected_movie,
        'booked_seats': booked_seats,
        'session_name': session_name,
        'preferred_tier': preferred_tier,
        'user_phone': user_phone,
    }
    return render(request, 'djangoapp/Page3.html', context)


@login_required(login_url='login')
def clear_preferences(request):
    request.session.pop('last_movie', None)
    request.session.pop('customer_name', None)
    response = redirect('Page3')
    response.delete_cookie('preferred_tier')
    return response



def find_matching_showtime(movie_title, showtime_str):
    if not movie_title or not showtime_str:
        return None

    movie_obj = (
        Movie.objects.filter(title__iexact=movie_title.strip()).first()
        or Movie.objects.filter(title__icontains=movie_title.strip()).first()
    )
    if not movie_obj:
        return None

    qs = Showtime.objects.filter(movie=movie_obj)
    raw = showtime_str.strip()

    for fmt in ("%H:%M:%S", "%H:%M", "%I:%M %p", "%I:%M%p"):
        try:
            parsed_time = datetime.strptime(raw, fmt).time()
            match = qs.filter(show_time=parsed_time).first()
            if match:
                return match
        except ValueError:
            continue

    return qs.filter(showtime_code__iexact=raw).first()



def get_booked_seats(request):
    selected_movie = request.GET.get('movie', '').strip()
    selected_date = request.GET.get('date', '').strip()
    selected_showtime = request.GET.get('showtime', '').strip()

    # Do not return booked seats until movie, date, and showtime are all provided
    if not (selected_movie and selected_date and selected_showtime):
        return JsonResponse({'booked_seats': []})

    bookings = Booking.objects.filter(
        movie=selected_movie,
        date=selected_date,
        showtime=selected_showtime,
    )

    matching_show = find_matching_showtime(selected_movie, selected_showtime)
    if matching_show and hasattr(Booking, 'screen_name'):
        bookings = bookings.filter(screen_name=matching_show.screen_name)

    booked_seats = []
    for b in bookings:
        if b.seat:
            for s in b.seat.split(','):
                seat_code = s.strip()
                if seat_code and seat_code not in booked_seats:
                    booked_seats.append(seat_code)

    return JsonResponse({'booked_seats': booked_seats})

# ADMIN ONLY: View bookings table
@role_required('Admin')
def show_bookings(request):
    book = Booking.objects.all()
    return render(request, 'djangoapp/show_bookings.html', {'book': book})


@role_required('Admin')
def readbooking(request):
    book = Booking.objects.all()
    return render(request, "djangoapp/show_bookings.html", {'book': book})


def payment(request):
    booking_id = request.session.get('last_booking_id')
    booking = Booking.objects.filter(id=booking_id).first() if booking_id else None
    total_amount = request.session.get('last_total_amount', 0)

    if request.method == "POST":
        payment_method = request.POST.get('payment_method', 'UPI')
        request.session['payment_method'] = payment_method
        if booking:
            return redirect('ticket_receipt', reservation_id=booking.id)
        return redirect('Page1')

    return render(request, 'djangoapp/payment.html', {
        'booking': booking,
        'total_amount': total_amount,
    })
@role_required('User')
def AddBooking(request):
    if request.method == "POST":
        customer_name = request.POST.get("customer-name", "").strip()
        email = request.POST.get("email", "").strip()
        phone = request.POST.get("phone", "").strip()
        movie = request.POST.get("movie", "").strip()
        date = request.POST.get("date", "").strip()
        showtime = request.POST.get("showtime", "").strip()
        tickets = request.POST.get("tickets", "").strip()
        seat = request.POST.get("seat", "").strip()
        special_requests = request.POST.get("requests", "").strip()
        terms = request.POST.get("terms") in ("accepted", "on", "true")
        id_card = request.FILES.get("id_card")

        movie_obj = (
            Movie.objects.filter(title__iexact=movie).first()
            or Movie.objects.filter(title__icontains=movie).first()
        ) if movie else None

        show_obj = find_matching_showtime(movie, showtime) or (
            Showtime.objects.filter(movie=movie_obj).first() if movie_obj else None
        )

        def build_error_context(error_message, seats_to_show=None):
            if seats_to_show is None:
                seats_to_show = []
                if movie and date and showtime:
                    existing = Booking.objects.filter(
                        movie=movie,
                        date=date,
                        showtime=showtime
                    )
                    if show_obj and hasattr(Booking, 'screen_name'):
                        existing = existing.filter(screen_name=show_obj.screen_name)
                    for b in existing:
                        if b.seat:
                            for s in b.seat.split(','):
                                code = s.strip()
                                if code and code not in seats_to_show:
                                    seats_to_show.append(code)

            return {
                'movies': Movie.objects.filter(is_active=True),
                'showtimes': Showtime.objects.select_related('movie').all(),
                'selected_movie': movie or request.session.get('last_movie', ''),
                'booked_seats': seats_to_show,
                'session_name': request.session.get('customer_name', request.user.username),
                'preferred_tier': request.COOKIES.get('preferred_tier', 'Gold'),
                'user_phone': phone or '',
                'error': error_message,
            }

        # Validate ID card (JPEG, JPG, PNG only, max 2 MB)
        if id_card:
            allowed_extensions = ['.jpg', '.jpeg', '.png']
            parts = id_card.name.lower().rsplit('.', 1)
            if len(parts) != 2 or '.' + parts[-1] not in allowed_extensions:
                return render(
                    request,
                    'djangoapp/Page3.html',
                    build_error_context('Only JPEG, JPG, and PNG files are allowed for the ID card.')
                )
            if id_card.size > 2 * 1024 * 1024:
                return render(
                    request,
                    'djangoapp/Page3.html',
                    build_error_context('ID card file size must not exceed 2 MB.')
                )

        # Check if any requested seat is already booked for this movie, date, and showtime (and screen)
        if movie and date and showtime and seat:
            requested_seats = [s.strip() for s in seat.split(',') if s.strip()]
            existing_bookings = Booking.objects.filter(
                movie=movie,
                date=date,
                showtime=showtime
            )
            if show_obj and hasattr(Booking, 'screen_name'):
                existing_bookings = existing_bookings.filter(screen_name=show_obj.screen_name)

            already_booked = []
            for b in existing_bookings:
                if b.seat:
                    already_booked.extend([s.strip() for s in b.seat.split(',') if s.strip()])

            conflicts = [s for s in requested_seats if s in already_booked]
            if conflicts:
                return render(
                    request,
                    'djangoapp/Page3.html',
                    build_error_context(
                        f"Seat(s) {', '.join(conflicts)} are already booked for {movie} on {date} at {showtime}.",
                        seats_to_show=already_booked
                    )
                )

        # 1. Save to original Booking table
        booking = Booking.objects.create(
            customer_name=customer_name,
            email=email,
            phone=phone,
            movie=movie,
            date=date,
            showtime=showtime,
            tickets=tickets,
            seat=seat,
            requests=special_requests,
            terms=terms,
            id_card=id_card
        )

        # 2. Save to normalized tables: CustomerProfile -> TicketReservation -> ReservationSeat
        profile, _ = CustomerProfile.objects.get_or_create(
            user=request.user,
            defaults={'phone': phone or '', 'role': 'CUSTOMER'}
        )

        total = 0
        if show_obj and seat:
            reservation = TicketReservation.objects.create(
                customer=profile,
                showtime=show_obj,
                total_amount=0,
                booking_status='CONFIRMED'
            )
            default_tier = SeatTier.objects.first()

            for raw_code in [s.strip() for s in seat.split(',') if s.strip()]:
                clean_code = raw_code.split('-')[-1].strip()
                row_lbl = ''.join([c for c in clean_code if c.isalpha()]).upper()
                num_str = ''.join([c for c in clean_code if c.isdigit()])

                if row_lbl and num_str:
                    seat_obj = Seat.objects.filter(row_label__iexact=row_lbl, seat_number=int(num_str)).first()
                    if not seat_obj and default_tier:
                        seat_obj = Seat.objects.create(
                            tier=default_tier,
                            row_label=row_lbl,
                            seat_number=int(num_str),
                            is_active=True
                        )
                    if seat_obj:
                        try:
                            ReservationSeat.objects.get_or_create(
                                reservation=reservation,
                                seat=seat_obj,
                                showtime=show_obj
                            )
                        except IntegrityError:
                            pass
                        total += seat_obj.tier.base_price

            reservation.total_amount = total
            reservation.save()

        request.session['email'] = email
        request.session['customer_name'] = customer_name
        request.session['last_movie'] = movie
        request.session['last_booking_id'] = booking.id
        request.session['last_total_amount'] = float(total)

        return redirect('payment')
    
# ADMIN ONLY: UPDATE OPERATION
@role_required('Admin')
def update_booking(request, id):
    book = get_object_or_404(Booking, id=id)

    if request.method == "POST":
        book.customer_name = request.POST.get("customer-name")
        book.email = request.POST.get("email")
        book.phone = request.POST.get("phone")
        book.movie = request.POST.get("movie")
        book.date = request.POST.get("date")
        book.showtime = request.POST.get("showtime")
        book.tickets = request.POST.get("tickets")
        book.seat = request.POST.get("seat")
        book.requests = request.POST.get("requests")
        book.terms = request.POST.get("terms") == "terms"

        book.save()
        return redirect('readbooking')

    return render(request, "djangoapp/update_booking.html", {'book': book})


# ADMIN ONLY: DELETE OPERATION
@role_required('Admin')
def delete_booking(request, id):
    book = get_object_or_404(Booking, id=id)

    if request.method == "POST":
        if book.id_card:
            book.id_card.delete(save=False)
        book.delete()

    return redirect('readbooking')


# SIGNUP
def signup(request):
    if request.method == "POST":
        form = UserCreationForm(request.POST)
        phone = request.POST.get('phone', f"90000{User.objects.count() + 10000}")

        if form.is_valid():
            user = form.save()
            user_group, _ = Group.objects.get_or_create(name='User')
            user.groups.add(user_group)

            CustomerProfile.objects.get_or_create(
                user=user,
                defaults={'phone': phone, 'role': 'CUSTOMER'}
            )
            return redirect('login')
    else:
        form = UserCreationForm()

    return render(request, 'djangoapp/signup.html', {'form': form})


# LOGIN
def user_login(request):
    if request.method == "POST":
        username = request.POST.get('username')
        password = request.POST.get('password')

        user = authenticate(request, username=username, password=password)

        if user is not None:
            login(request, user)

            if user.is_superuser or user.groups.filter(name='Admin').exists():
                return redirect('manage_catalog')

            elif user.groups.filter(name='User').exists():
                return redirect('user_dashboard')

            else:
                logout(request)
                return render(request, 'djangoapp/login.html',
                              {'error': 'You do not have an assigned role.'})
        else:
            return render(request, 'djangoapp/login.html',
                          {'error': 'Invalid username or password'})

    return render(request, 'djangoapp/login.html')


# ADMIN DASHBOARD
@role_required('Admin')
def admin_dashboard(request):
    return render(request, 'djangoapp/admin_dashboard.html')


# USER DASHBOARD (User Tables with CRUD)
# USER DASHBOARD (User Tables with CRUD)
@role_required('User')
def user_dashboard(request):
    profile, _ = CustomerProfile.objects.get_or_create(
        user=request.user,
        defaults={'phone': f"99999{request.user.id:05d}", 'role': 'CUSTOMER'}
    )
    if request.method == 'POST':
        action = request.POST.get('action')
        if action == 'update_profile':
            new_email = request.POST.get('email', '').strip()
            new_phone = request.POST.get('phone', '').strip()
            if new_email:
                request.user.email = new_email
                request.user.save()
            if new_phone:
                profile.phone = new_phone

            uploaded_image = request.FILES.get('profile_image')
            if uploaded_image:
                ext = os.path.splitext(uploaded_image.name)[1].lower()
                if ext not in ['.jpg', '.jpeg', '.png']:
                    messages.error(request, "Only JPG, JPEG, and PNG images are allowed.")
                    return redirect('user_dashboard')
                if uploaded_image.size > 2 * 1024 * 1024:
                    messages.error(request, "Profile image must be under 2 MB.")
                    return redirect('user_dashboard')

                # Delete old file from media/profile_images/ before saving new one
                if profile.profile_image:
                    old_path = profile.profile_image.path
                    profile.profile_image.delete(save=False)
                    if os.path.exists(old_path):
                        os.remove(old_path)

                profile.profile_image = uploaded_image

            profile.save()
            messages.success(request, "Profile updated successfully.")
            return redirect('user_dashboard')

        elif action == 'remove_image':
            if profile.profile_image:
                old_path = profile.profile_image.path
                profile.profile_image.delete(save=False)
                if os.path.exists(old_path):
                    os.remove(old_path)
                profile.profile_image = None
                profile.save()
                messages.success(request, "Profile image removed.")
            return redirect('user_dashboard')

        elif action == 'reset_profile':
            request.user.email = ''
            request.user.save()
            profile.phone = f"00000{request.user.id:05d}"
            profile.save()
            return redirect('user_dashboard')

    reservations = list(
        TicketReservation.objects.filter(customer=profile)
        .select_related('showtime__movie')
        .prefetch_related('reserved_seats__seat')
        .order_by('-id')
    )
    showtimes = Showtime.objects.select_related('movie').all()

    all_bookings = list(Booking.objects.order_by('-id'))
    user_bookings = [
        b for b in all_bookings
        if (
            (request.user.email and (b.email or '').strip().lower() == request.user.email.strip().lower())
            or (b.customer_name or '').strip().lower() == request.user.username.strip().lower()
            or (request.session.get('customer_name') and (b.customer_name or '').strip().lower() == request.session.get('customer_name', '').strip().lower())
            or (profile.phone and (b.phone or '').strip() == profile.phone.strip())
        )
    ]

    used_booking_ids = set()
    for res in reservations:
        res_movie = (res.showtime.movie.title if res.showtime and res.showtime.movie else '').strip().lower()
        res_seats = {
            f"{rs.seat.row_label}{rs.seat.seat_number}".strip().upper()
            for rs in res.reserved_seats.all()
            if rs.seat
        }

        matched_booking = None
        for pool in [user_bookings, all_bookings]:
            for b in pool:
                if b.id in used_booking_ids:
                    continue
                b_movie = (b.movie or '').strip().lower()
                b_seats = {s.strip().upper() for s in (b.seat or '').split(',') if s.strip()}
                if res_movie and b_movie == res_movie and res_seats and (res_seats & b_seats):
                    matched_booking = b
                    break
            if matched_booking:
                break

            if not matched_booking:
                for b in user_bookings:
                    if b.id in used_booking_ids:
                        continue
                    b_movie = (b.movie or '').strip().lower()
                    if res_movie and b_movie == res_movie:
                        matched_booking = b
                        break

            booked_dt = matched_booking.date if matched_booking else None
            if not booked_dt and res.showtime:
                booked_dt = res.showtime.show_date
            res.booked_show_date = booked_dt
            if matched_booking:
                used_booking_ids.add(matched_booking.id)

    booking_history = []
    for idx, b in enumerate(user_bookings):
        matching_show = Showtime.objects.filter(movie__title__icontains=(b.movie or '').strip()).first()
        res = reservations[idx] if idx < len(reservations) else None

        screen_no = (
            res.showtime.screen_name if (res and res.showtime and getattr(res.showtime, 'screen_name', None))
            else (matching_show.screen_name if (matching_show and getattr(matching_show, 'screen_name', None)) else "Screen 1")
        )

        booked_at = (
            getattr(b, 'created_at', None)
            or getattr(b, 'booked_at', None)
            or (getattr(res, 'created_at', None) or getattr(res, 'booked_at', None) if res else None)
            or b.date
        )
        booking_history.append({
            'id': b.id,
            'booking_code': b.booking_code,
            'movie_name': b.movie,
            'show_date': b.date,
            'show_time': b.showtime,
            'booked_at': booked_at,
            'screen_number': screen_no,
            'seats': b.seat,
        })

    display_phone = "" if (not profile.phone or profile.phone.startswith(("00000", "90000", "99999"))) else profile.phone

    return render(request, 'djangoapp/user_dashboard.html', {
        'profile': profile,
        'reservations': reservations,
        'showtimes': showtimes,
        'booking_history': booking_history,
        'display_phone': display_phone,
    })


# USER ONLY: UPDATE RESERVATION SHOWTIME
@role_required('User')
def user_update_reservation(request, res_id):
    profile = get_object_or_404(CustomerProfile, user=request.user)
    reservation = get_object_or_404(TicketReservation, id=res_id, customer=profile)

    if request.method == 'POST':
        new_showtime_id = request.POST.get('showtime_id')
        new_showtime = get_object_or_404(Showtime, id=new_showtime_id)
        reservation.showtime = new_showtime
        reservation.save()
        reservation.reserved_seats.update(showtime=new_showtime)
    return redirect('user_dashboard')


# USER ONLY: CANCEL (DELETE) RESERVATION
@role_required('User')
def user_cancel_reservation(request, res_id):
    profile = get_object_or_404(CustomerProfile, user=request.user)
    reservation = get_object_or_404(TicketReservation, id=res_id, customer=profile)

    if request.method == 'POST':
        reservation.delete()
    return redirect('user_dashboard')


# LOGOUT
def user_logout(request):
    logout(request)
    return redirect('Page1')


# ADMIN ONLY: Manage Normalized Catalog Tables (ModelForms + Related Tables Display)
@role_required('Admin')
def manage_catalog(request):
    tier_form = SeatTierForm(prefix='tier')
    seat_form = SeatForm(prefix='seat')
    movie_form = MovieForm(prefix='movie')
    showtime_form = ShowtimeForm(prefix='showtime')
    message = ''

    if request.method == 'POST':
        form_type = request.POST.get('form_type')
        if form_type == 'tier':
            tier_form = SeatTierForm(request.POST, prefix='tier')
            if tier_form.is_valid():
                tier_form.save()
                return redirect('manage_catalog')
        elif form_type == 'seat':
            seat_form = SeatForm(request.POST, prefix='seat')
            if seat_form.is_valid():
                seat_form.save()
                return redirect('manage_catalog')
        elif form_type == 'movie':
            movie_form = MovieForm(request.POST, request.FILES, prefix='movie')
            if movie_form.is_valid():
                title = movie_form.cleaned_data.get('title', '').strip()
                duration = movie_form.cleaned_data.get('duration_mins')

                if Movie.objects.filter(title__iexact=title, is_active=True).exists():
                    message = f'Error: The movie "{title}" already exists in the catalog.'
                elif duration is not None and (duration <= 0 or duration > 600):
                    message = 'Error: Duration must be between 1 and 600 minutes.'
                else:
                    movie_form.save()
                    return redirect('manage_catalog')
            else:
                message = "Error: Invalid movie details. Please check all required fields."

        elif form_type == 'showtime':
            showtime_form = ShowtimeForm(request.POST, prefix='showtime')
            if showtime_form.is_valid():
                showtime_form.save()
                return redirect('manage_catalog')
        elif form_type == 'seed_seats':
            tiers = list(SeatTier.objects.order_by('id'))
            if not tiers:
                message = "Error: No Seat Tiers exist yet! Add Gold, Diamond, and Platinum in Box 1 first."
            else:
                tier_map = [
                    (SeatTier.objects.filter(tier_name__icontains='gold').first() or tiers[0], ['A', 'B', 'C']),
                    (SeatTier.objects.filter(tier_name__icontains='diamond').first() or tiers[min(1, len(tiers)-1)], ['D', 'E', 'F']),
                    (SeatTier.objects.filter(tier_name__icontains='platinum').first() or tiers[min(2, len(tiers)-1)], ['G', 'H', 'I']),
                ]
                count = 0
                for tier_obj, rows in tier_map:
                    for r in rows:
                        for num in range(1, 15):
                            Seat.objects.update_or_create(
                                row_label=r,
                                seat_number=num,
                                defaults={'tier': tier_obj, 'is_active': True}
                            )
                            count += 1
                message = f"Success! Seeded {count} seats. Total seats in DB: {Seat.objects.count()}"
    reservations_qs = TicketReservation.objects.select_related(
        'customer__user', 'showtime__movie'
    ).prefetch_related('reserved_seats__seat').order_by('-id')

    all_bookings = list(Booking.objects.order_by('-id'))
    reservation_rows = []

    for res in reservations_qs:
        movie_title = res.showtime.movie.title if res.showtime and res.showtime.movie else ''

        matched_booking = next(
            (
                b for b in all_bookings
                if b.movie and movie_title and b.movie.strip().lower() == movie_title.strip().lower()
            ),
            None
        )

        show_date = (
            matched_booking.date
            if (matched_booking and matched_booking.date)
            else (res.showtime.show_date if res.showtime else None)
        )

        seat_codes = [
            f"{rs.seat.row_label}{rs.seat.seat_number}"
            for rs in res.reserved_seats.all()
            if rs.seat
        ]
        seats_display = " ".join(seat_codes) if seat_codes else (
            matched_booking.seat.replace(",", " ") if (matched_booking and matched_booking.seat) else "—"
        )

        customer_display = (
            matched_booking.customer_name
            if (matched_booking and matched_booking.customer_name)
            else (res.customer.user.username if res.customer and res.customer.user else "—")
        )

        reservation_rows.append({
            'reservation': res,
            'customer_name': customer_display,
            'show_date': show_date,
            'seats_display': seats_display,
        })
    context = {
        'tier_form': tier_form,
        'seat_form': seat_form,
        'movie_form': movie_form,
        'showtime_form': showtime_form,
        'tiers': SeatTier.objects.all(),
        'seats': Seat.objects.select_related('tier').order_by('row_label', 'seat_number'),
        'movies': Movie.objects.all(),
        'showtimes': Showtime.objects.select_related('movie').all(),
        'profiles': CustomerProfile.objects.select_related('user').all(),
        'reservations': TicketReservation.objects.select_related('customer__user', 'showtime__movie').all(),
        'message': message,
        'reservations':reservations_qs,
        'reservation_rows':reservation_rows,
    }
    return render(request, 'djangoapp/manage_catalog.html', context)


# ADMIN ONLY: UPDATE MOVIE
@role_required('Admin')
def edit_movie(request, movie_id):
    movie = get_object_or_404(Movie, id=movie_id)
    if request.method == 'POST':
        form = MovieForm(request.POST, request.FILES, instance=movie)
        if form.is_valid():
            form.save()
            return redirect('manage_catalog')
    else:
        form = MovieForm(instance=movie)
    return render(request, 'djangoapp/edit_movie.html', {'form': form, 'movie': movie})


# ADMIN ONLY: DELETE MOVIE
@role_required('Admin')
def delete_movie(request, movie_id):
    movie = get_object_or_404(Movie, id=movie_id)
    if request.method == 'POST':
        movie.delete()
    return redirect('manage_catalog')


def _get_screen_info(booking):
    matched_show = find_matching_showtime(booking.movie, booking.showtime)
    if not matched_show and booking.movie:
        matched_show = Showtime.objects.filter(
            movie__title__icontains=booking.movie.strip()
        ).first()

    screen_name = matched_show.screen_name if (matched_show and matched_show.screen_name) else "Screen 1 - IMAX"
    screen_number = screen_name.split(" - ")[0].strip() if " - " in screen_name else screen_name
    return screen_name, screen_number


def ticket_receipt(request, reservation_id):
    booking = get_object_or_404(Booking, id=reservation_id)
    movie_obj = Movie.objects.filter(title__icontains=(booking.movie or '').strip()).first()
    screen_name, screen_number = _get_screen_info(booking)

    # Get total amount from session or fallback to TicketReservation / ticket count
    total_amount = request.session.get('last_total_amount')
    if total_amount is None:
        latest_res = TicketReservation.objects.filter(customer__user=request.user).order_by('-id').first()
        total_amount = latest_res.total_amount if latest_res else (int(booking.tickets or 1) * 150)

    context = {
        'booking': booking,
        'movie_obj': movie_obj,
        'total_amount': total_amount,
        'screen_name': screen_name,
        'screen_number': screen_number,
    }
    return render(request, 'djangoapp/ticket.html', context)


def download_ticket(request, reservation_id):
    booking = get_object_or_404(Booking, id=reservation_id)
    screen_name, screen_number = _get_screen_info(booking)

    total_amount = request.session.get('last_total_amount')
    if total_amount is None:
        latest_res = TicketReservation.objects.filter(customer__user=request.user).order_by('-id').first()
        total_amount = latest_res.total_amount if latest_res else (int(booking.tickets or 1) * 150)

    ticket_text = (
        f"========================================\n"
        f"           CINEBOOK E-TICKET            \n"
        f"========================================\n"
        f"Booking ID   : {booking.booking_code or f'#{booking.id}'}\n"
        f"Customer     : {booking.customer_name}\n"
        f"Movie        : {booking.movie}\n"
        f"Screen Name  : {screen_name}\n"
        f"Screen No.   : {screen_number}\n"
        f"Date         : {booking.date}\n"
        f"Showtime     : {booking.showtime}\n"
        f"Seat(s)      : {booking.seat}\n"
        f"Total Paid   : Rs. {total_amount}\n"
        f"========================================\n"
        f"   Please present this ticket at entry  \n"
    )

    response = HttpResponse(ticket_text, content_type='text/plain')
    response['Content-Disposition'] = f'attachment; filename="CineBook_Ticket_{booking.booking_code or booking.id}.txt"'
    return response



