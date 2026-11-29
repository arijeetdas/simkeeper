import 'package:drift/drift.dart';

import '../utilities/local_date.dart';

/// Stores [LocalDate] as `YYYY-MM-DD` text: time-zone free and sortable.
/// Also used for JSON so backups contain readable dates.
class LocalDateConverter extends TypeConverter<LocalDate, String>
    with JsonTypeConverter<LocalDate, String> {
  const LocalDateConverter();

  @override
  LocalDate fromSql(String fromDb) => LocalDate.parse(fromDb);

  @override
  String toSql(LocalDate value) => value.toIso();
}
