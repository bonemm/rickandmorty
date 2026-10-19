import 'package:rick_and_morty/data/repositories/characters_repository.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';
import 'package:rick_and_morty/utils/result.dart';

typedef PageRequest = ({int page, String name});

/// Репозиторий, ответы которого задаёт тест (в том числе через `Completer` — чтобы управлять порядком).
class FakeCharactersRepository implements CharactersRepository {
  FakeCharactersRepository(this.onGetPage);

  Future<Result<CharactersPage>> Function(PageRequest request) onGetPage;
  final requests = <PageRequest>[];

  @override
  Future<Result<CharactersPage>> getPage({required int page, String name = ''}) {
    final request = (page: page, name: name);
    requests.add(request);
    return onGetPage(request);
  }
}
