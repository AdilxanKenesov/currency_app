import 'package:flutter_bloc/flutter_bloc.dart';

enum AppTab { rates, converter, archive, settings }

class NavCubit extends Cubit<AppTab> {
  NavCubit() : super(AppTab.rates);

  void go(AppTab tab) => emit(tab);
}
