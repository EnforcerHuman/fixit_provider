import 'package:intl/intl.dart';

final NumberFormat _rupeeFormat = NumberFormat.decimalPattern('en_IN');

/// Rupees the way a pro reads them: grouped, and no decimals that carry no
/// information (7,050 rather than 7050.0).
String rupees(num amount) => '₹${_rupeeFormat.format(amount.round())}';
