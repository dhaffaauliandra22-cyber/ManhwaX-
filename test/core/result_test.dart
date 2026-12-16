import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/error/failures.dart';
import 'package:manga_reader/core/error/result.dart';

void main() {
  test('Success folds to value', () {
    const Result<int> result = Success<int>(42);
    expect(
      result.fold(
        success: (value) => value,
        failure: (failure) => -1,
      ),
      42,
    );
  });

  test('Err folds to failure', () {
    const Result<int> result = Err<int>(NetworkFailure('offline'));
    expect(
      result.fold(
        success: (value) => value,
        failure: (failure) => failure.message,
      ),
      'offline',
    );
  });
}
