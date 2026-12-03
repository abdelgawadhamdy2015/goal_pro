part of 'connectivity_bloc.dart';

final class ConnectivityState extends Equatable {
  const ConnectivityState(bool any, {this.isOnline = true});
  final bool isOnline;
  @override
  List<Object?> get props => [isOnline];
}
