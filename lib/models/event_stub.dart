import '../../widgets/loading_dialog.dart';

abstract class Events {}

extension XEvent on Events {
  Events when() {
    if (this is EventInValidValidation) {
      return EventInValidValidation();
    } else {
      return EventIdeal();
    }
  }
}

class EventIdeal implements Events {}

class EventInValidValidation implements Events {}

class EventProcessing implements Events {
  EventProcessing(context) {
    showLoadingDialog(context: context);
  }
}

class EventSuccess<T> implements Events {
  late final T result;
  EventSuccess(context, this.result) {
    hideLoadingDialog(context: context);
  }
}

class EventFailure implements Events {
  late final String failure;
  EventFailure(context, String error) {
    failure = error;
    //hideLoadingDialog(context: context);
  }
}
