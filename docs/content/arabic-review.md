# Arabic review

Every text of RoboFix in English and Arabic. Play the game in Arabic, then write a better Arabic
text in the last column where one is needed. Leave it empty when the Arabic is right.

- Words in square brackets, such as `[n]`, are filled in by the game. Keep them.
- 🔊 marks texts that only screen readers say. They have never been checked.
- This file is made by `app/tool/arabic_review.dart`. Do not edit the first three columns.

## Start and station map

| Key | English | Arabic | Correction |
|---|---|---|---|
| `appTitle` | RoboFix | روبوفيكس |  |
| `tagline` | Fix the station. Learn to code. | نصلح المحطة ونتعلّم البرمجة |  |
| `play` | Play | لنبدأ |  |
| `start` | Start | لنبدأ |  |
| `settings` | Settings | الإعدادات |  |
| `back` | Back | رجوع |  |
| `stationName` | Repair Station | محطة الإصلاح |  |
| `stationMap` | Station map | خريطة المحطة |  |
| `playLevel` | Play level [n] | لنلعب المستوى [n] |  |
| `levelNumber` | Level [n] | المستوى [n] |  |
| `levelWithTitle` | Level [n]: [title] | المستوى [n]: [title] |  |
| `levelLocked` | Level [n], locked | المستوى [n]، مقفل |  |
| `levelDone` | Level [n], fixed | المستوى [n]، تمّ إصلاحه |  |
| `levelBroken` | This level can't open. | تعذّر فتح هذا المستوى. |  |
| `saveReset` | Saved progress could not be read, so the game starts fresh. | تعذّرت قراءة التقدّم المحفوظ، فبدأت اللعبة من جديد. |  |

## Level screen

| Key | English | Arabic | Correction |
|---|---|---|---|
| `room` | Room [n] | الغرفة [n] |  |
| `run` | Run | تشغيل |  |
| `step` | Step | خطوة |  |
| `reset` | Reset | إعادة |  |
| `undo` | Undo | تراجع |  |
| `redo` | Redo | إعادة التعديل |  |
| `startOver` | Start over | البدء من جديد |  |
| `hint` | Hint | تلميح |  |
| `showPython` | Show Python | عرض بايثون |  |
| `moveUp` | Move up | نقل لأعلى |  |
| `moveDown` | Move down | نقل لأسفل |  |
| `copy` | Copy | نسخ |  |
| `delete` | Delete | حذف |  |
| `dropToDelete` | Drop here to delete | أفلت هنا للحذف |  |
| `howMany` | How many times? | كم مرة؟ |  |
| `conditionTitle` | If what is true? | ما الشرط؟ |  |
| `conditionEmpty` | choose one | أي شرط؟ |  |
| `cancel` | Cancel | إلغاء |  |
| `pythonTitle` | Your program in Python | برنامجك بلغة بايثون |  |
| `backToBlocks` | Back to blocks | العودة إلى الأوامر |  |
| `changeDirection` | Change direction | تغيير الاتجاه |  |

## Blocks

| Key | English | Arabic | Correction |
|---|---|---|---|
| `blockMove` | Move forward | تقدّم |  |
| `blockTurnLeft` | Turn left | استدر يسارًا |  |
| `blockTurnRight` | Turn right | استدر يمينًا |  |
| `blockRepair` | Repair | أصلِح |  |
| `blockRepeat` | {count, plural, =2{Repeat [count] times} other{Repeat [count] times}} | {count, plural, =2{كرّر [count]} other{كرّر [count] مرات}} |  |
| `chipRepeat` | {count, plural, =2{[n]} other{[n]}} | {count, plural, =2{مرتين} other{[n]}} |  |
| `blockIf` | If [condition] | إذا [condition] |  |
| `blockElse` | Else | وإلا |  |
| `condOnBroken` | on a broken machine | هنا آلة معطّلة |  |
| `condPathAhead` | path ahead is clear | الطريق أمامه سالك |  |
| `condPathLeft` | path on the left is clear | الطريق يساره سالك |  |
| `condPathRight` | path on the right is clear | الطريق يمينه سالك |  |
| `paletteMove` | Move | تقدّم |  |
| `paletteTurn` | Turn | استدر |  |
| `paletteRepair` | Repair | أصلِح |  |
| `paletteRepeat` | Repeat | كرّر |  |
| `paletteIf` | If | إذا |  |
| `paletteIfElse` | If/else | إذا/وإلا |  |

## Messages in a level

| Key | English | Arabic | Correction |
|---|---|---|---|
| `failBumped` | Bump! Something is in the way here. | اصطدم بولت! يوجد حاجز هنا. |  |
| `failNothingToRepair` | Nothing to repair here. Check where Bolt is standing. | لا شيء يحتاج إلى إصلاح هنا. أين يقف بولت الآن؟ |  |
| `failRepairsLeft` | {count, plural, =1{Good try! One machine still needs fixing.} other{Good try! [n] machines still need fixing.}} | {count, plural, =1{محاولة جيدة! بقيت آلة واحدة معطّلة.} =2{محاولة جيدة! بقيت آلتان معطّلتان.} few{محاولة جيدة! بقيت [n] آلات معطّلة.} other{محاولة جيدة! بقيت [n] آلة معطّلة.}} |  |
| `failNotAtDock` | Everything works! Now bring Bolt to the dock. | كل الآلات تعمل! بقي أن يصل بولت إلى محطة الشحن. |  |
| `failOtherRoom` | It works in room [passed]. Now make it work in room [n] too. | البرنامج نجح في الغرفة [passed]. بقي أن ينجح في الغرفة [n] أيضًا. |  |
| `failTooManySteps` | Bolt is going round in circles! Check your loop. | بولت يدور بلا توقّف! لنراجع التكرار. |  |
| `failUnknown` | Something went wrong with this block. Your program is safe. | حدثت مشكلة في هذا الأمر. برنامجك محفوظ. |  |
| `issueEmptyProgram` | Add a block first. | لنضع أمرًا أولًا. |  |
| `issueEmptyCondition` | This If needs a condition. | «إذا» تحتاج إلى شرط. |  |
| `issueNotAllowed` | This block can't be used in this level. | لا يمكن استخدام هذا الأمر في هذا المستوى. |  |
| `limitBlocks` | This level has room for [n] blocks. | عدد الأوامر المسموح في هذا المستوى: [n]. |  |
| `limitDepth` | Blocks can't go any deeper here. | لا يمكن وضع أمر أعمق من ذلك هنا. |  |

## Where will Bolt stop?

| Key | English | Arabic | Correction |
|---|---|---|---|
| `predictQuestion` | Where will Bolt stop? | أين سيقف بولت؟ |  |
| `checkAnswer` | Check my answer | فحص الإجابة |  |
| `predictRight` | Yes! Bolt stops here. | نعم! هنا يقف بولت. |  |
| `predictWrong` | Bolt stopped somewhere else. Watch the path again. | وقف بولت في مكان آخر. لنشاهد الطريق مرة ثانية. |  |
| `roundOf` | Round [n] of [total] | الجولة [n] من [total] |  |

## Hints

| Key | English | Arabic | Correction |
|---|---|---|---|
| `hintOf` | Hint [n] of [total] | تلميح [n] من [total] |  |
| `biggerHint` | Bigger hint | تلميح أوضح |  |
| `tryIt` | Try it | لنجرّب |  |
| `skipForNow` | Skip for now | تخطّي المستوى |  |

## After a level

| Key | English | Arabic | Correction |
|---|---|---|---|
| `fixed` | Fixed! | تمّ الإصلاح! |  |
| `tidyCode` | {count, plural, other{Tidy code: [n] blocks}} | {count, plural, =2{برنامج مرتّب: أمران} few{برنامج مرتّب: [n] أوامر} other{برنامج مرتّب: [n] أمرًا}} |  |
| `nextLevel` | Next level | المستوى التالي |  |
| `replay` | Replay | لعب من جديد |  |
| `roomWorks` | Room [n] works. Now room [next]. | نجح في الغرفة [n]. والآن الغرفة [next]. |  |
| `worldDone` | Station restored | عادت المحطة للعمل |  |
| `worldDoneBody` | You can put steps in order, find bugs, use loops and make decisions. More worlds are planned. | تعلّمنا ترتيب الخطوات واكتشاف الأخطاء والتكرار واتخاذ القرار. ونخطّط لعوالم جديدة. |  |

## Settings

| Key | English | Arabic | Correction |
|---|---|---|---|
| `soundEffects` | Sound effects | المؤثرات الصوتية |  |
| `music` | Music | الموسيقى |  |
| `speed` | Bolt's speed | سرعة بولت |  |
| `speedSlow` | Slow | بطيئة |  |
| `speedNormal` | Normal | متوسطة |  |
| `speedFast` | Fast | سريعة |  |
| `lessMovement` | Less movement | حركة أقل |  |
| `language` | Language | اللغة |  |
| `languagePhone` | Same as phone | مثل لغة الجهاز |  |
| `numberStyle` | Number style | شكل الأرقام |  |
| `eraseProgress` | Erase progress | مسح التقدّم |  |
| `eraseTitle` | Erase all progress? | هل نمسح كل التقدّم؟ |  |
| `eraseBody` | Every level will be locked again. This cannot be undone. | ستُقفل كل المستويات من جديد، ولا يمكن التراجع عن ذلك. |  |
| `erase` | Erase | مسح |  |

## For parents

| Key | English | Arabic | Correction |
|---|---|---|---|
| `forParents` | For parents | لأولياء الأمور |  |
| `parentsLearnTitle` | What your child learns | ماذا يتعلّم الأطفال؟ |  |
| `parentsLearnBody` | Putting steps in order, finding mistakes, using loops, and making decisions with if and else. | ترتيب الخطوات، واكتشاف الأخطاء، واستخدام التكرار، واتخاذ القرار بالشرط. |  |
| `parentsPrivacyTitle` | Privacy | الخصوصية |  |
| `parentsPrivacyBody` | RoboFix works offline. It has no accounts, ads or tracking. Progress stays on this device. | يعمل روبوفيكس دون إنترنت، وبلا حسابات أو إعلانات أو تتبّع. ويبقى التقدّم على هذا الجهاز. |  |
| `parentsHelpTitle` | How to help | كيف نساعد؟ |  |
| `parentsHelpBody` | Ask: “What did you expect Bolt to do? What did it do instead?” | نسأل: «ماذا توقّعت أن يفعل بولت؟ وماذا فعل؟» |  |
| `privacyPolicy` | Privacy policy | سياسة الخصوصية |  |
| `contactUs` | Contact us | تواصل معنا |  |
| `licences` | Licences | التراخيص |  |
| `gateTitle` | Ask a grown-up | سؤال للكبار |  |
| `gateBody` | This opens a page outside RoboFix. Answer to continue. | سيفتح هذا الرابط صفحة خارج روبوفيكس. للمتابعة، ما الناتج؟ |  |
| `continueLabel` | Continue | متابعة |  |
| `gateWrong` | That is not the answer. Here is a new question. | هذه ليست الإجابة. هذا سؤال جديد. |  |
| `linkFailed` | This link could not be opened. The address is [address]. | تعذّر فتح الرابط. العنوان هو [address]. |  |

## Only for screen readers

| Key | English | Arabic | Correction |
|---|---|---|---|
| `a11yBlock` | 🔊 [label]. Block [n] of [total], level [depth] | [label]. الأمر [n] من [total]، المستوى [depth] |  |
| `meanMove` | 🔊 move forward | تقدّم |  |
| `meanTurnLeft` | 🔊 turn left | استدر يسارًا |  |
| `meanTurnRight` | 🔊 turn right | استدر يمينًا |  |
| `meanRepair` | 🔊 repair the machine | أصلِح الآلة |  |
| `meanIfOnBroken` | 🔊 if this machine is broken | إذا كانت هنا آلة معطّلة |  |
| `meanIfPathAhead` | 🔊 if the path ahead is clear | إذا كان الطريق أمامه سالكًا |  |
| `meanIfPathLeft` | 🔊 if the path on the left is clear | إذا كان الطريق يساره سالكًا |  |
| `meanIfPathRight` | 🔊 if the path on the right is clear | إذا كان الطريق يمينه سالكًا |  |
| `meanIfEmpty` | 🔊 if … (no condition yet) | إذا … (ينقصها الشرط) |  |
| `meanElse` | 🔊 else | وإلا |  |
| `meanPass` | 🔊 nothing here yet | لا شيء هنا بعد |  |
| `a11yBolt` | 🔊 Bolt is in column [n], row [row], facing [direction] | بولت في العمود [n]، الصف [row]، وينظر إلى [direction] |  |
| `a11yBroken` | 🔊 Broken machine in column [n], row [row] | آلة معطّلة في العمود [n]، الصف [row] |  |
| `a11yFixed` | 🔊 Working machine in column [n], row [row] | آلة تعمل في العمود [n]، الصف [row] |  |
| `a11yDock` | 🔊 Charging dock in column [n], row [row] | محطة الشحن في العمود [n]، الصف [row] |  |
| `a11yRoomDone` | 🔊 Room [n], done | الغرفة [n]، اكتملت |  |
| `a11yRunning` | 🔊 Running now | يعمل الآن |  |
| `a11yProblem` | 🔊 Look at this block | راجع هذا الأمر |  |
| `a11yTidy` | 🔊 tidy code | برنامج مرتّب |  |
| `a11yHintReady` | 🔊 Hint. A new hint can help | تلميح. يوجد تلميح قد يساعد |  |
| `a11yTile` | 🔊 Column [n], row [row] | العمود [n]، الصف [row] |  |
| `dirNorth` | 🔊 up | الأعلى |  |
| `dirEast` | 🔊 right | اليمين |  |
| `dirSouth` | 🔊 down | الأسفل |  |
| `dirWest` | 🔊 left | اليسار |  |

## Level 1: Wake up, Bolt!

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l01.title` | Wake up, Bolt! | استيقظ يا بولت! |  |
| `w1_l01.story` | The station has lost power. Guide Bolt to the charging dock. | انقطعت الكهرباء عن المحطة. لنوصل بولت إلى محطة الشحن. |  |
| `w1_l01.hints.1` | Where does Bolt need to go? | إلى أين يجب أن يصل بولت؟ |  |
| `w1_l01.hints.2` | Each Move goes one tile. Count the tiles. | كل «تقدّم» تنقل بولت مربعًا واحدًا. كم مربعًا أمامه؟ |  |
| `w1_l01.hints.3` | Start like this. | لنبدأ هكذا. |  |
| `w1_l01.learned` | You put commands in order. | تعلّمنا ترتيب الأوامر. |  |

## Level 2: First repair

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l02.title` | First repair | أول إصلاح |  |
| `w1_l02.story` | The first broken machine is close. Repair it, then go to the dock. | أول آلة معطّلة قريبة. لنصلحها، ثم نذهب إلى محطة الشحن. |  |
| `w1_l02.hints.1` | Bolt can only repair the machine it is standing on. | يصلح بولت الآلة التي يقف عليها فقط. |  |
| `w1_l02.hints.2` | Move to the machine first, then repair. | الوصول إلى الآلة أولًا، ثم الإصلاح. |  |
| `w1_l02.hints.3` | Start like this. | لنبدأ هكذا. |  |
| `w1_l02.learned` | You used two different commands together. | استخدمنا أمرين مختلفين معًا. |  |

## Level 3: Around the corner

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l03.title` | Around the corner | حول الزاوية |  |
| `w1_l03.story` | The next machine is around a corner. Bolt moves only in the direction it is facing. | الآلة التالية خلف الزاوية. يتقدّم بولت في الاتجاه الذي ينظر إليه فقط. |  |
| `w1_l03.hints.1` | Imagine you are Bolt. Which way are you facing? | لنتخيّل أننا مكان بولت. إلى أين ننظر؟ |  |
| `w1_l03.hints.2` | Turning doesn't move Bolt. Turn first, then move. | الاستدارة لا تنقل بولت. الاستدارة أولًا، ثم التقدّم. |  |
| `w1_l03.hints.3` | Start like this. | لنبدأ هكذا. |  |
| `w1_l03.learned` | You turned from Bolt's point of view. | تعلّمنا الاستدارة من مكان بولت. |  |

## Level 4: Wrong turn

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l04.title` | Wrong turn | اتجاه خاطئ |  |
| `w1_l04.story` | This program is already written, but it has one bug. Find it and fix it. | هذا البرنامج مكتوب، لكن فيه خطأ واحد. لنبحث عنه ونصلحه. |  |
| `w1_l04.hints.1` | Use Step to watch one block at a time. | زر «خطوة» يعرض أمرًا واحدًا في كل مرة. |  |
| `w1_l04.hints.2` | The repair works. Look at what happens after it. | الإصلاح يعمل. ماذا يحدث بعده؟ |  |
| `w1_l04.hints.3` | Look closely at this block. | لننظر جيدًا إلى هذا الأمر. |  |
| `w1_l04.learned` | You found a bug and fixed it. | اكتشفنا الخطأ وأصلحناه. |  |

## Level 5: Say it once

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l05.title` | Say it once | مرة واحدة تكفي |  |
| `w1_l05.story` | The dock is far away, and there is room for only three blocks. | محطة الشحن بعيدة، والمكان يتّسع لثلاثة أوامر فقط. |  |
| `w1_l05.hints.1` | You're doing the same thing many times. Is there a block for that? | الأمر نفسه يتكرّر كثيرًا. هل يوجد أمر لذلك؟ |  |
| `w1_l05.hints.2` | Put one Move inside Repeat. | «تقدّم» واحدة داخل «كرّر» تكفي. |  |
| `w1_l05.hints.3` | Use this shape. How many times should it repeat? | هذا هو الشكل. كم مرة يجب أن يتكرّر؟ |  |
| `w1_l05.learned` | You used a loop to repeat a command. | استخدمنا التكرار بدل كتابة الأمر مرات كثيرة. |  |

## Level 6: Where will Bolt stop?

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l06.title` | Where will Bolt stop? | أين سيقف بولت؟ |  |
| `w1_l06.story` | Read the program before it runs, then choose the tile where Bolt will stop. | لنقرأ البرنامج قبل تشغيله، ثم نختار المربع الذي سيقف عليه بولت. |  |
| `w1_l06.hints.1` | Follow the code with your finger. | لنتتبّع الأوامر بالإصبع. |  |
| `w1_l06.hints.2` | Do everything inside Repeat, then start it again. | ننفّذ كل ما بداخل «كرّر»، ثم نبدأ من جديد. |  |
| `w1_l06.hints.3` | Bolt is here after one repeat. | هنا يقف بولت بعد مرة واحدة. |  |
| `w1_l06.learned` | You read a loop and predicted the result. | قرأنا التكرار وتوقّعنا النتيجة. |  |

## Level 7: Mixed-up stairs

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l07.title` | Mixed-up stairs | الدرج المبعثر |  |
| `w1_l07.story` | The blocks are in the wrong order. Put them right so Bolt can climb down. | الأوامر في ترتيب خاطئ. لنرتّبها كي ينزل بولت الدرج. |  |
| `w1_l07.hints.1` | Solve just one stair first. | لنحلّ درجة واحدة أولًا. |  |
| `w1_l07.hints.2` | At the end of each repeat, Bolt should face the same way as at the start. | في نهاية كل مرة، ينظر بولت إلى الاتجاه نفسه الذي بدأ به. |  |
| `w1_l07.hints.3` | The first two blocks are now in place. | أول أمرين الآن في مكانهما. |  |
| `w1_l07.learned` | You found a pattern and put it in a loop. | اكتشفنا النمط ووضعناه داخل التكرار. |  |

## Level 8: Check first

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l08.title` | Check first | الفحص أولًا |  |
| `w1_l08.story` | The broken machines keep changing places. Teach Bolt to check before repairing. | الآلات المعطّلة تغيّر أماكنها كل مرة. لنعلّم بولت أن يفحص المكان قبل الإصلاح. |  |
| `w1_l08.hints.1` | The broken machines are in different places. How can Bolt check? | الآلات المعطّلة في أماكن مختلفة. كيف يعرف بولت مكانها؟ |  |
| `w1_l08.hints.2` | After each Move, ask: is this machine broken? | بعد كل «تقدّم»، لنسأل: هل هنا آلة معطّلة؟ |  |
| `w1_l08.hints.3` | Start like this. What belongs inside If? | لنبدأ هكذا. ماذا نضع داخل «إذا»؟ |  |
| `w1_l08.learned` | You used if, so Bolt checks before it acts. | بفضل «إذا»، صار بولت يفحص قبل أن يعمل. |  |

## Level 9: Find the way

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l09.title` | Find the way | البحث عن الطريق |  |
| `w1_l09.story` | The corner keeps moving. One program must find the way in both rooms. | مكان الزاوية يتغيّر. نحتاج إلى برنامج واحد يجد الطريق في الغرفتين. |  |
| `w1_l09.hints.1` | What should Bolt do when the path is clear? And when it isn't? | ماذا يفعل بولت إذا كان الطريق سالكًا؟ وماذا يفعل إذا لم يكن؟ |  |
| `w1_l09.hints.2` | Clear: move. Not clear: turn. Then repeat. | الطريق سالك: تقدّم. غير سالك: استدر. ثم نكرّر. |  |
| `w1_l09.hints.3` | Start like this. What belongs inside Else? | لنبدأ هكذا. ماذا نضع داخل «وإلا»؟ |  |
| `w1_l09.learned` | You used if and else to choose between two actions. | استخدمنا «إذا» و«وإلا» للاختيار بين أمرين. |  |

## Level 10: Restart the station

| Key | English | Arabic | Correction |
|---|---|---|---|
| `w1_l10.title` | Restart the station | إعادة تشغيل المحطة |  |
| `w1_l10.story` | This is the last repair. Find the way and fix every machine in both rooms. | هذا آخر إصلاح. لنجد الطريق ونصلح كل الآلات في الغرفتين. |  |
| `w1_l10.hints.1` | You solved both parts in levels 8 and 9. | حللنا الجزأين في المستويين 8 و9. |  |
| `w1_l10.hints.2` | First find the way, then check for a broken machine. Repeat both. | نجد الطريق أولًا، ثم نفحص وجود آلة معطّلة. ونكرّر الاثنين. |  |
| `w1_l10.hints.3` | This part finds the way. What is still missing? | هذا الجزء يجد الطريق. ما الذي ينقص؟ |  |
| `w1_l10.learned` | You combined loops and decisions in one program. | جمعنا التكرار واتخاذ القرار في برنامج واحد. |  |
