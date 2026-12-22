import 'frame.dart';
import 'outcome.dart';

/// The behaviour of one type of block.
abstract interface class BlockExecutor {
  /// Called at the start, and again after each outcome is completed, until it
  /// returns [Done]. Keep progress in [frame], never in the executor.
  Outcome resume(Frame frame);
}
