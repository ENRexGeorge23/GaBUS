/// Temporary app-scope bloc registry for the migration scaffold.
///
/// Replace `Object` with concrete `BlocProvider` registrations after
/// `flutter_bloc` is added and the first migrated features are wired.
List<Object> getBlocProviders() {
  return const <Object>[];
}
