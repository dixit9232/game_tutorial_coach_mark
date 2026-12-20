/// Implement this port with your preferred store. Version the id to replay updated lessons.
abstract class GameTutorialStorage {
  Future<bool> isCompleted(String tutorialId);
  Future<void> markCompleted(String tutorialId);
  Future<void> reset(String tutorialId);
}

/// Session-only store. Keep the instance alive between game screens.
class InMemoryGameTutorialStorage implements GameTutorialStorage {
  final Map<String, bool> _completed = <String, bool>{};

  @override
  Future<bool> isCompleted(String tutorialId) async =>
      _completed[tutorialId] ?? false;

  @override
  Future<void> markCompleted(String tutorialId) async {
    _completed[tutorialId] = true;
  }

  @override
  Future<void> reset(String tutorialId) async {
    _completed.remove(tutorialId);
  }
}
