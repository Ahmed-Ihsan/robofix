/// What each block contains, does and looks like as Python.
library;

import 'src/block_pack.dart';
import 'src/core/core_pack.dart';
import 'src/robot/robot_pack.dart';

export 'src/block_pack.dart';
export 'src/core/core_pack.dart' show corePack;
export 'src/robot/robot_pack.dart' show robotPack;

/// The eight blocks of the first version.
final mvpLibrary = BlockLibrary([corePack, robotPack]);
