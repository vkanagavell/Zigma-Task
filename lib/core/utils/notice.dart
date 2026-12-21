import 'package:equatable/equatable.dart';

enum UsersStatus { initial, loading, success, error }

/// A one-time message (snackbar). Every new Notice is different, so a
/// BlocListener fires even when the text is the same as before.
class Notice extends Equatable {
  final String message;
  final bool isError;
  final int id;

  Notice(this.message, {this.isError = false})
    : id = DateTime.now().microsecondsSinceEpoch;

  @override
  List<Object?> get props => [message, isError, id];
}
