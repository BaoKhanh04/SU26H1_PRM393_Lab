import 'package:flutter_test/flutter_test.dart';
import 'package:api_list_screen/main.dart';
import 'package:api_list_screen/models/post_model.dart';

void main() {
  group('PostModel Tests', () {
    test('PostModel.fromJson parses JSON correctly', () {
      final json = {
        'userId': 1,
        'id': 42,
        'title': 'Test Title',
        'body': 'Test Body content here.',
      };

      final post = PostModel.fromJson(json);

      expect(post.userId, 1);
      expect(post.id, 42);
      expect(post.title, 'Test Title');
      expect(post.body, 'Test Body content here.');
    });
  });

  group('Widget Tests', () {
    testWidgets('PostListScreen shows app bar title', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Verify that the AppBar title is visible
      expect(find.text('API Powered Posts'), findsOneWidget);
    });
  });
}
