import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/login_state.dart';
import '../../domain/usecases/login_usecase.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase loginUseCase;

  LoginCubit(this.loginUseCase) : super(const LoginInitial());

  Future<void> login({
    required String username,
    required String password,
  }) async {

    emit(const LoginLoading());

    try {

      final user = await loginUseCase(
        username: username,
        password: password,
      );

      if (user == null) {
        emit(const LoginFailure("Invalid Username or Password"));
        return;
      }

      emit(LoginSuccess(user));

    } catch (e) {

      emit(LoginFailure(e.toString()));
    }
  }
}









// class LoginCubit
//     extends Cubit<LoginState> {
//
//   final LoginUseCase loginUseCase;
//
//   LoginCubit(
//       this.loginUseCase,
//       ) : super(LoginInitial());
//
//   Future<void> login({
//     required String username,
//     required String password,
//   }) async {
//
//     emit(LoginLoading());
//
//     try {
//       final user =
//       await loginUseCase(
//         username: username,
//         password: password,
//       );
//
//       if (user == null) {
//
//         emit(
//           LoginFailure(
//             "Invalid Credentials",
//           ),
//         );
//
//         return;
//       }
//
//       emit(LoginSuccess(user),
//       );
//
//     } catch (e) {
//
//       emit(LoginFailure(
//           e.toString(),
//         ),
//       );
//     }
//   }
// }