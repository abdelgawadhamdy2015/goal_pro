part of 'connectivity_bloc.dart';
sealed class ConnectivityEvent extends Equatable {const ConnectivityEvent();@override List<Object?> get props=>[];}
final class ConnectivityCheckRequested extends ConnectivityEvent {const ConnectivityCheckRequested();}
final class ConnectivityChanged extends ConnectivityEvent {const ConnectivityChanged(this.results);final List<ConnectivityResult> results;@override List<Object?> get props=>[results];}