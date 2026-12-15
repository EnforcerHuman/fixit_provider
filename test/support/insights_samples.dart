import 'package:fixit_provider/features/booking/data/model/adress_model.dart';
import 'package:fixit_provider/features/booking/data/model/booking_model.dart';

/// Bookings shaped like the live collection: strings everywhere, and
/// `totalPayment` sometimes empty.
BookingModel buildBooking({
  required String id,
  String status = 'Completed',
  String serviceName = 'Gardener',
  String serviceLocation = 'Kakkanad',
  String bookingDateTime = '2026-12-05',
  String totalPayment = '1200',
  String userId = 'user-1',
  String userName = 'Anita',
}) {
  return BookingModel(
    id: id,
    serviceProviderId: 'provider-1',
    serviceProviderName: 'Melbin',
    userId: userId,
    userName: userName,
    userContact: '9800000000',
    serviceId: 'service-1',
    serviceName: serviceName,
    bookingDateTime: bookingDateTime,
    createdAt: '2026-11-30T10:00:00.000',
    status: status,
    workDetails: 'Work',
    imageLink: '',
    paymentStatus: 'pending',
    paymentMethod: 'cash',
    providerContact: '9800000001',
    serviceLocation: serviceLocation,
    statusUpdatedAt: DateTime(2026, 12, 1),
    address: AddressModel(
      houseNumber: '1',
      streetNumber: '2',
      completeAddress: 'Kakkanad, Kochi',
    ),
    hourlyPayment: '200',
    totalPayment: totalPayment,
    orders: const <String>[],
  );
}

/// Six completed jobs: Thu 1, Fri 2, Sat 3, ₹7,050 earned, two customers,
/// Gardener 4 / Cleaning 1 / HVAC 1. The figures the approved render shows.
List<BookingModel> fullBookings() {
  return <BookingModel>[
    buildBooking(
      id: 'b1',
      bookingDateTime: '2026-12-03',
      totalPayment: '1050',
      serviceName: 'Gardener',
      userId: 'user-1',
    ),
    buildBooking(
      id: 'b2',
      bookingDateTime: '2026-12-04',
      serviceName: 'Cleaning',
      serviceLocation: 'Edappally',
      userId: 'user-2',
      userName: 'Rahul',
    ),
    buildBooking(
      id: 'b3',
      bookingDateTime: '2026-12-05',
      serviceName: 'HVAC Services',
      serviceLocation: 'Kochi',
      userId: 'user-2',
      userName: 'Rahul',
    ),
    buildBooking(
      id: 'b4',
      bookingDateTime: '2026-12-11',
      serviceName: 'Gardener',
      userId: 'user-1',
    ),
    buildBooking(
      id: 'b5',
      bookingDateTime: '2026-12-12',
      serviceName: 'Gardener',
      userId: 'user-1',
    ),
    buildBooking(
      id: 'b6',
      bookingDateTime: '2026-11-28',
      serviceName: 'Gardener',
      userId: 'user-1',
    ),
  ];
}

/// The same six jobs, with one amount never written.
List<BookingModel> fullBookingsWithMissingAmount() {
  final List<BookingModel> bookings = fullBookings();
  bookings[4] = buildBooking(
    id: 'b5',
    bookingDateTime: '2026-12-12',
    serviceName: 'Gardener',
    userId: 'user-1',
    totalPayment: '',
  );
  return bookings;
}

/// Three completed jobs, the early state the render shows.
List<BookingModel> earlyBookings() {
  return <BookingModel>[
    buildBooking(
      id: 'e1',
      serviceName: 'Gardener',
      serviceLocation: 'Kakkanad',
      totalPayment: '400',
      bookingDateTime: '2026-12-05',
    ),
    buildBooking(
      id: 'e2',
      serviceName: 'Gardener',
      serviceLocation: 'Kakkanad',
      totalPayment: '400',
      bookingDateTime: '2026-12-12',
    ),
    buildBooking(
      id: 'e3',
      serviceName: 'Cleaning',
      serviceLocation: 'Edappally',
      totalPayment: '800',
      bookingDateTime: '2026-12-13',
      userId: 'user-2',
    ),
  ];
}
