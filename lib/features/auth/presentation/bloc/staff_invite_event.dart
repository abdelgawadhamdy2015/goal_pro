part of 'staff_invite_bloc.dart';
sealed class StaffInviteEvent extends Equatable {const StaffInviteEvent();@override List<Object?> get props=>[];}
final class InviteLoadRequested extends StaffInviteEvent {const InviteLoadRequested();}
final class InviteAccepted extends StaffInviteEvent {const InviteAccepted({required this.password,required this.confirmation});final String password,confirmation;@override List<Object?> get props=>[password,confirmation];}