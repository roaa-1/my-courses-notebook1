# AI Assistant Test Cases

Run each case in the app and fill in the last two columns.

| # | Scenario | Input | Scope | Expected | Actual | Status |
|---|---|---|---|---|---|---|
| 1 | Known answer | متى تسليم المشروع؟ | All courses | التاريخ الصحيح مع اسم المادة |  |  |
| 2 | Missing information | متى الامتحان النهائي؟ | All courses | المعلومة غير متوفرة بدون اختراع |  |  |
| 3 | Course scope | شو الفرق بين TCP و UDP؟ | Mobile | غير متوفرة، لأنها بملاحظة Networks |  |  |
| 4 | Source references | شو الفرق بين context.watch و context.read؟ | All courses | زر باسم الملاحظة يفتحها |  |  |
| 5 | Summarize, then Discard | Summarize | Entry | ملخص للمراجعة، والملاحظة ما بتتغير |  |  |
| 6 | Organize, then Replace note | Organize | Entry | النص بتغير بعد الموافقة فقط |  |  |
| 7 | Service failure | سؤال بدون إنترنت | All courses | رسالة خطأ والتطبيق ما بعلق |  |  |
| 8 | Data isolation | متى تسليم المشروع؟ (حساب ثاني) | All courses | ما بشوف بيانات الحساب الأول |  |  |