import 'package:drift/drift.dart';

import '../utilities/ids.dart';

/// The ID from a companion, or a new one when it is absent or empty.
String idOrNew(Value<String> id) =>
    id.present && id.value.isNotEmpty ? id.value : newId();
