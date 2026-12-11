/// 화면 경로.
abstract final class Routes {
  static const home = '/';
  static const search = '/search';
  static String listing(String id) => '/listing/$id';

  static const candidates = '/candidates';
  static const compare = '/candidates/compare';

  static const questions = '/questions';
  static const visitMode = '/questions/visit';

  static const glossary = '/glossary';
}
