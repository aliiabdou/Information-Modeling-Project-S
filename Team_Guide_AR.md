# دليل التيم للمناقشة

الملف ده لينا إحنا، مش للتسليم. الهدف إن كل واحد فينا يفهم المشروع كله ويعرف يرد على "ليه عملتوا كده؟".

## القاعدة الذهبية

أي سؤال "ليه" إجابته دايمًا: **"عشان الـ business case بيقول كده"**، وبعدين نفتح `00_Story_Business_Case.md` ونوري الفقرة اللي عليها الـ tag. كل جدول في `sql/01_schema.sql` فوقيه comment فيه الـ tag بتاعه، وكل قرار في جدول الـ Design Decisions (Section 6 في الـ Solution Document) مكتوب جنبه الـ tag.

## القصة في دقيقة

شركة إنتاج بتصور فيلم *Last Train to Alexandria*: سكريبت فيه 120 مشهد، و40 يوم تصوير [S1]. المشاهد ليها شخصيات، وكل شخصية بيلعبها ممثل واحد، والممثل ممكن يلعب أكتر من شخصية [S3]. الممثلين مشغولين في شغل تاني، والـ agent بيبعت الأيام اللي **مش** فاضيين فيها [S4]. الأماكن محتاجة تصاريح ليها تاريخ بداية ونهاية وممكن تكون PENDING أو REVOKED [S5]. التصوير مش بترتيب السكريبت، بيتجمع حسب المكان [S7]. كل يوم ليه call sheet بمواعيد الممثلين، ولو حصل تغيير بيتعمل REVISED [S9]. فيه حاجات لازم تفضل شكلها واحد بين المشاهد (الجاكيت اتقطع في مشهد 41 ولازم يفضل مقطوع بعد كده) [S12]. والسؤال الأساسي: "هنا سمير تعبانة يومين، نصور إيه؟ وإيه اللي يتأجل؟ ونبلغ مين؟" [S13].

## إيه اللي اتغير عن النسخة الكبيرة (ولو المعيد سأل ليه بسطنا)

| النسخة الكبيرة | النسخة البسيطة | ليه (من القصة) |
|---|---|---|
| جدول cast_assignment | عمود actor_id في film_character | الشخصية بيلعبها ممثل واحد بس، والـ dublé شخصية لوحدها [S3] |
| actor_availability فيها yes/no لكل يوم | actor_unavailability فيها الأيام المشغولة بس | الـ agent بيبعت الأيام المشغولة، والباقي فاضي [S4] |
| location_travel_time (من مكان لمكان) | عمود travel_min_from_base | كل يوم بيبدأ من الـ base [S6] |
| crew_assignment يومي | crew_member ليه role واحد + crew_unavailability | الطاقم متعاقد على كل الأيام [S10] |
| call_sheet_line فيها ممثل أو crew | الممثلين بس، والطاقم كله ييجي في crew_call_time | الطاقم كله بييجي في نفس الميعاد [S9] |
| continuity_item + scene_continuity_item | equipment.needs_continuity + scene_equipment.continuity_note | الـ continuity items هي props و costumes أصلًا، فمش محتاجين جدولين زيادة [S12] |
| أسعار وميزانية | مفيش فلوس | العميل ماطلبش أي سؤال عن الميزانية (سؤال 14 في الـ interview) |
| 22 جدول، 6 views، function، trigger، procedure | 17 جدول، view واحد، trigger واحد، procedure واحد | كل حاجة لازم يكون ليها جملة في القصة أو query |

## أسئلة متوقعة وإجاباتها

1. **ليه الـ location في scene_schedule مش في scene؟** لأن "EXT. ALEXANDRIA STATION" بيتصور في رمسيس في القاهرة، والمكان بيتحدد وقت التخطيط [S7].
2. **ليه scene_schedule ليه id خاص بيه؟** مشهد 42 بيتصور على يومين، فالـ scene_id لوحده مش unique، بس (scene_id, shooting_day_id) unique [S7].
3. **ليه actor_id في film_character ممكن يبقى NULL؟** لأن الأدوار الصغيرة بيتعمل لها casting متأخر، وإحنا لازم نعمل الجدول قبلها (Ticket inspector) [S3].
4. **ليه بتخزنوا الأيام المشغولة بس؟** ده اللي الـ agents بيبعتوه، و10 ممثلين × 40 يوم = 400 صف معظمهم "فاضي" ملهمش لازمة [S4].
5. **إمتى التصريح يعتبر expired؟** لو مفيش permit حالته ACTIVE وتواريخه بتغطي اليوم ده. فده بيمسك المنتهي، والـ PENDING، والـ REVOKED (Q2 و Q2b) [S5].
6. **ليه studio ليها permit؟** عقد إيجار الاستوديو بنعامله زي التصريح عشان نفس الـ query تشيك على كل الأماكن [S5].
7. **الـ continuity item فين؟** هو equipment عليه needs_continuity = 1، وشكله في كل مشهد في continuity_note. وفيه CHECK بيمنع إن عربية مثلًا تبقى continuity item [S12].
8. **إيه الـ trigger؟** بيمنع إننا نحط ممثل في call sheet يوم هو مش فاضي فيه [S4][S9].
9. **إيه الـ procedure؟** sp_actor_unavailable: بيسجل الأيام، يأجل المشاهد، يشيل الممثل من الـ call sheets ويعملها REVISED، كله في transaction واحدة [S13]. وده نفس الـ critical flow بتاع البونص.
10. **ليه مشهد 42 يوم 6 فيه ممثل مشغول ومفيش حاجة منعت ده؟** قصدًا: الـ AD ممكن يخطط الأول ويصلح بعدين، فعملنا Q5 تطلع الـ clashes كتحذير بدل ما نمنع (Problem P7).
11. **إزاي الجداول 3NF؟** كل جدول ليه PK وقيم مفردة (1NF)، الجداول اللي الـ key بتاعها مركب كل عمود فيها معتمد على الـ key كله (2NF)، ومفيش عمود معتمد على عمود مش key، مثلًا role_name في crew_role مش متكرر في crew_member (3NF).
12. **ليه COUNT على scene بيطلع 20 والقصة بتقول 120؟ وshooting_day 15 مش 40؟** القصة نفسها بتقول كده في [S14]: الـ 120 مشهد والـ 40 يوم هما الهدف ومتخزنين في جدول script (planned_scenes, planned_days)، والداتابيز فيها اللي جاهز النهارده: 20 مشهد اتقسموا، وأول 15 يوم اتحدد تاريخهم (1 لـ 8 متخططين كامل، 9 لـ 15 ليهم call sheet فاضي DRAFT). وscene_schedule فيه 20 صف لـ 19 مشهد مختلف (مشهد 42 على يومين، ومشهد 77 لسه من غير ميعاد).

## لو المعيد عمل Change Request

الطريقة: (1) نلاقي فقرة القصة اللي اتغيرت، (2) نقول الـ entities والـ relationships اللي اتغيرت، (3) بعدين الجداول. الجدول جاهز في Section 14 في الـ Solution Document (ممثلين لنفس الشخصية، travel بين الأماكن، crew بأكتر من role، نسخ الـ call sheet، permit لأكتر من مكان، second unit، makeup continuity).

## البونص في دقيقة

- **6 services على حسب أقسام الإنتاج:** Script & Cast، Locations & Permits، Scheduling، Crew، Props & Continuity، Notification (من غير جداول). كل جدول ليه service واحدة.
- **الـ query بين servicesين:** Q1 محتاجة Scheduling و Script & Cast. Scheduling بتحتفظ بنسخة صغيرة (scene_id, actor_id) بتتحدث بالـ event اسمه CastChanged، عشان الـ AD يشتغل حتى لو Script & Cast واقعة.
- **5 patterns:** API Gateway، Database per Service، Publish-Subscribe (معماريين)، State لحالة المشهد [S8]، Strategy لطريقة تبليغ الشخص SMS/Email/Push [S9].
- **الـ critical flow:** الـ AD يبلغ إن ممثل مش فاضي → Scheduling تأجل وتعدل الـ call sheets في transaction → ترد على الـ AD فورًا → events لـ Script & Cast و Notification. لو service واقعة الرسايل بتستنى في الـ broker.

## تقسيم الشرح (اقتراح)

| العضو | يشرح |
|---|---|
| aliiabdou | القصة، الـ design decisions، الـ change request |
| amiraazzam25 | Script & Cast: scene, film_character, actor, scene_character, actor_unavailability + Q1, Q4 |
| Salma-Salah420 | Places & Schedule: location, permit, shooting_day, scene_schedule, call_sheet + Q2, Q7, Q8 |
| 0xZeinab | Crew, equipment, continuity + Q3, Q6, Q10 + الـ normalization |
| AMRYB | الـ SQL كله (constraints, view, trigger, procedure, tests) + البونص |

بس افتكروا: أي حد ممكن يتسأل في أي جزء، فكل واحد يقرا القصة والـ Design Decisions كويس.
