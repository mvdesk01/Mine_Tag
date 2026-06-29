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