import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'connectivity_event.dart'; part 'connectivity_state.dart';
class ConnectivityBloc extends Bloc<ConnectivityEvent,ConnectivityState>{
 ConnectivityBloc({Connectivity? connectivity}):_connectivity=connectivity??Connectivity(),super(const ConnectivityState(false)){
 on<ConnectivityCheckRequested>((e,emit) async {final r=await _connectivity.checkConnectivity();emit(ConnectivityState(r.any((x)=>x!=ConnectivityResult.none)));});
 on<ConnectivityChanged>((e,emit)=>emit(ConnectivityState(e.results.any((x)=>x!=ConnectivityResult.none))));
 _subscription=_connectivity.onConnectivityChanged.listen((r)=>add(ConnectivityChanged(r))); add(const ConnectivityCheckRequested());
 }
 final Connectivity _connectivity; StreamSubscription<List<ConnectivityResult>>? _subscription;
 @override Future<void> close() async {await _subscription?.cancel();return super.close();}
}