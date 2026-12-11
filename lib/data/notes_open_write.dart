// Model answers for Write About the Photo and Read, Then Write.
// Written for this project.

/// Write About the Photo: (模範例の訳, 描写のコツ).
const Map<String, (String, String)> kPhotoNotes = {
  'wp1': ('晴れた公園で、女性がベンチに座って本を読んでいて、そのそばに犬が座っている。後ろの木々の向こうの青空には、赤い凧が高く揚がっている。', '「誰が・どこで・何をしているか」を現在進行形（is reading）で書き、while でもう一つの動作をつなぐと1文で多くを伝えられます。behind / beside など位置の前置詞も使いましょう。'),
  'wp2': ('明るい台所で、2人が一緒に料理をしている。1人は野菜を刻み、もう1人はコンロの湯気の立つ鍋をかき混ぜていて、窓辺には植物が置いてある。', 'One of them ... while the other ... で2人の動作を対比できます。chopping（刻む）、stirring（かき混ぜる）、steaming（湯気の立つ）など具体的な動詞・形容詞で細部を描くと評価が上がります。'),
  'wp3': ('雨の午後、傘を持った2人がバス停で待っていて、黄色いバスが近づいてくる。後ろの高い建物はいくつかの窓に明かりがついている。', '天気（On a rainy afternoon）で始めると場面がすぐ伝わります。as（～するとき）で同時に起きていることをつなぎ、背景（behind them）にも一言ふれましょう。'),
  'wp4': ('静かな浜辺で子どもが丁寧に砂の城を作っていて、近くでは縞模様のパラソルが日陰を作っている。遠くでは小さなヨットが、穏やかできらきら光る海をただよっている。', 'carefully（副詞）や striped・sparkling（形容詞）で描写に厚みを出しています。手前→近く（nearby）→遠く（In the distance）と視線の順に書くとまとまります。'),
  'wp5': ('2人の子どもが、赤いマフラーと黒い帽子をつけた雪だるまのそばで雪遊びをしている。1人は雪玉を投げようとしていて、背景には松の木と山がある。', 'is about to throw（今にも投げようとしている）は写真の「一瞬」を表すのに便利です。with a red scarf のように with で持ち物・特徴を足せます。'),
  'wp6': ('2人の友達が居心地のよいカフェの小さなテーブルに座り、温かいコーヒーを飲みながらペストリーを分け合っている。カウンターの向こうではバリスタが黒板メニューの横で働いていて、大きな窓から外の通りが見える。', '人物→背景（Behind the counter）→窓の外、と範囲を広げていく構成です。sharing a pastry のように分詞で動作を続けて書くと自然です。'),
  'wp7': ('静かな図書館で、学生が木の机に座り、小さな緑のランプの下でノートをとっている。もう1人は、本がぎっしり並んだ高い棚の前を、色とりどりの本を何冊も抱えて通り過ぎている。', 'Another person ... で2人目を導入しています。a stack of books（本の山）、past tall shelves（高い棚のそばを通って）など、まとまりのある表現を覚えましょう。'),
  'wp8': ('晴れた日、屋外の市場は買い物客でにぎわっている。縞模様の日よけのある2つの屋台には色とりどりの果物と野菜が並び、かごを持った女性が小さな子どもと通り過ぎ、店の人たちは客を待っている。', 'is busy with shoppers で全体の様子を先に言い、そのあと細部を and でつないでいます。全体→細部の順は写真描写の基本です。'),
  'wp9': ('列車が駅のホームで停車していて、荷物を持った2人がそちらへ歩いている。頭上には大きな時計がかかっていて、ホームの標識の近くにベンチがある。', 'walk toward it（そちらへ歩く）、hangs above them（頭上にかかる）のように、動きと位置を動詞と前置詞で表しています。'),
  'wp10': ('先生が黒板の地図を指していて、何人かの生徒が机に座っている。1人の生徒が質問しようと手を挙げていて、先生の机には地球儀がある。', 'raising a hand to ask a question のように「to＋動詞」で目的まで書くと、ただの描写より一歩深くなります。'),
  'wp11': ('夜、2人がテントの前の小さなたき火のそばに座っている。空は星でいっぱいで、木々の上に明るい月が輝き、1人は火で何かをあぶっている。', 'At night で時間を先に示しています。full of stars、shines above the trees など、空の様子を具体的に描くと場面が生きます。正体がわからない物は something で表してかまいません。'),
  'wp12': ('明るいオフィスで、2人の同僚が会議中に大きな画面のグラフについて話し合っている。1人はコーヒーカップを持っていて、2人の間の長いテーブルには植物とノートパソコンが置いてある。', 'discussing a chart during a meeting のように「何を・いつ」を加えると情報量が増えます。between them で物の位置関係も表せます。'),
};

/// Read, Then Write: (お題の訳, 模範解答, 模範解答の訳, 構成のポイント).
const Map<String, (String, String, String, String)> kWriteNotes = {
  'rw1': (
    'あなたがくつろぐお気に入りの場所を説明してください。それはどこで、なぜ好きなのですか。',
    'My favorite place to relax is a small park near my apartment. It has a pond, several old trees, and a few wooden benches. I usually go there on weekend mornings with a book and a cup of coffee. I like it because it is quiet, even though it is close to a busy street. Watching the ducks on the pond helps me forget about work, and I always feel calmer when I walk home.',
    '私がくつろぐお気に入りの場所は、アパートの近くの小さな公園です。池と古い木が何本か、木のベンチがいくつかあります。たいてい週末の朝に、本とコーヒーを持って行きます。にぎやかな通りの近くなのに静かなので気に入っています。池のカモを眺めていると仕事のことを忘れられ、帰り道はいつも気持ちが落ち着いています。',
    '「場所（どこ）→様子→いつ・何をするか→好きな理由→気持ち」の順に書くと自然です。理由は because で示し、具体的な場面（ducks on the pond）を1つ入れると説得力が増します。',
  ),
  'rw2': (
    'ひとりで勉強するのが好きな人もいれば、グループで勉強するのが好きな人もいます。あなたはどちらが好きで、なぜですか。',
    'I prefer to study alone, especially when I need to concentrate. When I study by myself, I can choose my own pace and focus on the topics I find difficult. In a group, conversations often move away from the subject, and it is easy to lose time. However, I think group study is useful before a big test, because friends can explain things in a different way. Overall, studying alone works better for me most of the time.',
    '私はひとりで勉強するほうが好きです。特に集中する必要があるときはそうです。ひとりなら自分のペースを選べ、苦手な分野に集中できます。グループだと話が本題からそれやすく、時間を無駄にしがちです。ただ、大きな試験の前にはグループ学習も役に立つと思います。友達が違う角度から説明してくれるからです。全体として、たいていはひとりのほうが自分に合っています。',
    '二択の問題は、最初の文で立場をはっきり書きます。理由→反対側の良い点（However, ...）→結論（Overall, ...）の流れにすると、バランスのとれた文章になります。',
  ),
  'rw3': (
    '将来身につけたい技能について書いてください。それはなぜあなたにとって大切なのですか。',
    'In the future, I would like to learn how to cook properly. Right now, I can only make a few simple dishes, so I often buy ready-made meals. Learning to cook would help me eat more healthily and save money. It would also let me invite friends over and share meals with them. I plan to start by taking an online course and cooking one new recipe every weekend.',
    '将来、きちんと料理ができるようになりたいです。今は簡単な料理しか作れないので、できあいの食事をよく買います。料理を覚えれば、より健康的に食べられ、お金も節約できます。友達を招いて一緒に食事することもできるようになります。まずはオンライン講座を受け、毎週末に新しいレシピを1つ作ることから始めるつもりです。',
    '「何を学びたいか→今の状況→大切な理由（2つ）→どう始めるか」の構成です。would（～だろう）で想像上の利点を、plan to で具体的な計画を書くと内容が深まります。',
  ),
  'rw4': (
    '市は中心街に入れる車の台数を制限すべきでしょうか。理由と例を挙げて意見を説明してください。',
    'I believe cities should limit the number of cars allowed downtown. First, fewer cars would reduce air pollution and noise, making city centers healthier and more pleasant. Second, streets could be redesigned for walking and cycling, which would encourage people to exercise. For example, several European cities that closed central streets to cars have seen more visitors in local shops. Of course, good public transport must be provided first, so that people can still reach the city center easily.',
    '私は、市は中心街に入れる車の台数を制限すべきだと考えます。第一に、車が減れば大気汚染と騒音が減り、中心街がより健康的で快適になります。第二に、道路を歩行者や自転車向けに作り直せるので、人々が体を動かすきっかけになります。たとえば、中心部の道路を車両通行止めにしたヨーロッパのいくつかの都市では、地元の店を訪れる人が増えました。もちろん、人々が中心街に行きやすいように、まず充実した公共交通を用意する必要があります。',
    '意見（I believe）→ First / Second で理由2つ → For example で具体例 → Of course で反論への配慮、という形は意見文の定番です。この順番を型として覚えておきましょう。',
  ),
  'rw5': (
    '多くの仕事が新しい技術によって変わるかもしれません。若者はどう備えるべきでしょうか。',
    'Young people should prepare for a changing job market by focusing on skills that machines cannot easily copy. For example, creativity, communication, and the ability to work in a team will remain valuable. It is also important to become comfortable with learning new tools, because technology will keep changing throughout their careers. Schools can help by giving students real projects instead of only tests. Most importantly, young people should see learning as something that continues for life.',
    '若者は、機械には簡単にまねできない技能に力を入れることで、変化する雇用市場に備えるべきです。たとえば、創造力、コミュニケーション力、チームで働く力は今後も価値があり続けます。また、技術はキャリアを通じて変わり続けるので、新しい道具を学ぶことに慣れておくことも大切です。学校は、テストだけでなく実際のプロジェクトを生徒に与えることで手助けできます。何より、若者は学びを一生続くものだと考えるべきです。',
    '「どう備えるか」を問われたら、具体的な行動を複数挙げます。It is also important to ～、Most importantly ～ のような表現で要点を順に並べると、読み手が追いやすくなります。',
  ),
  'rw6': (
    'あなたの親友について説明してください。どのように出会い、一緒に何をするのが好きですか。',
    'My best friend is Aki, and we met in our first year of high school. We sat next to each other in class and soon found out that we both loved the same band. Since then, we have been to many concerts together. Aki is cheerful and honest, and she always tells me the truth, even when it is hard to hear. These days we live in different cities, but we still talk on the phone every week.',
    '私の親友はアキで、高校1年生のときに出会いました。授業で隣の席になり、すぐに2人とも同じバンドが大好きだとわかりました。それ以来、一緒にたくさんのライブに行きました。アキは明るく正直で、聞くのがつらいことでもいつも本当のことを言ってくれます。今は別々の街に住んでいますが、今でも毎週電話で話しています。',
    '出会い（過去形）→ 一緒にしてきたこと（現在完了 have been）→ 人柄 → 今の関係（現在形）と、時制を変えながら時間の流れに沿って書くと自然です。人柄は形容詞＋具体的な行動で説明しましょう。',
  ),
  'rw7': (
    '好きな祝日やお祭りについて書いてください。どのように祝いますか。',
    'My favorite holiday is New Year. At the end of December, my family cleans the whole house together. On New Year\'s Day, we eat special dishes that my grandmother prepares, and we visit a shrine to pray for a good year. Children also receive small gifts of money from their relatives. I love this holiday because it is the only time of year when everyone in my family gathers in one place.',
    '私の好きな祝日はお正月です。12月の終わりに、家族みんなで家じゅうを掃除します。元日には祖母が用意する特別な料理を食べ、神社にお参りしてよい一年を祈ります。子どもたちは親戚からお年玉ももらいます。家族全員が一か所に集まる一年で唯一の時期なので、この祝日が大好きです。',
    '行事の説明は「準備→当日の流れ→特徴的な習慣→好きな理由」の順で書けます。At the end of ～ / On ～ Day のように時を表す語句で段落内の順序をはっきりさせましょう。',
  ),
  'rw8': (
    '週末はふだん何をしていますか。典型的な週末を説明してください。',
    'On a typical weekend, I try to balance rest and activity. On Saturday morning, I sleep a little later than usual and then go for a run along the river. In the afternoon, I usually do housework and buy groceries for the next week. On Sunday, I often meet a friend for lunch or watch a movie at home. By Sunday evening, I like to plan my week so that Monday feels less stressful.',
    '典型的な週末には、休息と活動のバランスをとるようにしています。土曜の朝はいつもより少し遅くまで寝て、それから川沿いを走ります。午後はたいてい家事をして、翌週の食料品を買います。日曜はよく友達とランチをするか、家で映画を見ます。日曜の夜には、月曜のストレスが減るように一週間の予定を立てるのが好きです。',
    '習慣は現在形で書き、usually / often などの頻度の副詞を使い分けます。On Saturday morning → In the afternoon → On Sunday → By Sunday evening と時系列で並べると、まとまりのある文章になります。',
  ),
  'rw9': (
    'もらった贈り物の中で、あなたにとって特別だったものを説明してください。なぜ大切だったのですか。',
    'The most special gift I have ever received is a handmade notebook from my younger brother. He made it for my birthday when he was ten. He used colored paper for the cover and drew small pictures of our family inside. It was not expensive, but I could see how much time and care he had put into it. I still keep it on my desk, and it reminds me how much my family cares about me.',
    '私がこれまでにもらった中で最も特別な贈り物は、弟が手作りしてくれたノートです。弟が10歳のとき、私の誕生日に作ってくれました。表紙に色紙を使い、中には家族の小さな絵を描いてくれました。高価なものではありませんでしたが、どれだけ時間と心を込めて作ってくれたかが伝わりました。今も机の上に置いていて、家族がどれほど自分を大切にしてくれているかを思い出させてくれます。',
    '「何を・誰から・いつ」→「どんな物か」→「なぜ特別か」→「今どうしているか」の順です。It was not ～, but ... で、値段ではなく気持ちが大切だったという対比を作ると印象に残ります。',
  ),
  'rw10': (
    '好きな食べ物について書いてください。いつ食べ、なぜ好きなのですか。',
    'My favorite food is curry and rice. I usually eat it once a week, often on Friday evenings after a long week. I like it because it is warm, filling, and full of flavor. There are also many different kinds, so I never get bored of it. Sometimes I cook it myself with lots of vegetables, which makes it healthier. For me, a plate of curry is the perfect way to relax at the end of the week.',
    '私の好きな食べ物はカレーライスです。たいてい週に1回、長い一週間を終えた金曜の夜に食べることが多いです。温かくてお腹がいっぱいになり、味わいが豊かなので好きです。いろいろな種類があるので、飽きることもありません。ときどき野菜をたっぷり入れて自分で作り、より健康的にしています。私にとって、カレーは週末にくつろぐ最高の方法です。',
    '「何か→いつ食べるか→好きな理由（形容詞を3つ）→追加情報→まとめ」の構成です。warm, filling, and full of flavor のように形容詞を3つ並べると、短くても豊かな表現になります。',
  ),
  'rw11': (
    '旅行の細かいところまで計画したい人もいれば、行き当たりばったりが好きな人もいます。あなたはどちらが好きで、なぜですか。',
    'I prefer to plan the main parts of a trip but leave some time free. Planning the transport and hotels in advance saves money and prevents stress when I arrive. On the other hand, if every hour is planned, there is no room for surprises. Some of my best travel memories come from small cafes or streets I found by chance. So I think the best trip combines a clear plan with a little freedom.',
    '私は旅行の主な部分は計画して、少し自由な時間を残しておくのが好きです。交通手段とホテルを前もって計画しておけば、お金の節約になり、着いてから慌てずにすみます。一方で、すべての時間を計画してしまうと、思いがけない出来事の入る余地がありません。私の一番の旅の思い出のいくつかは、偶然見つけた小さなカフェや通りから生まれています。だから、最高の旅とは、明確な計画と少しの自由を組み合わせたものだと思います。',
    '二択でも「両方の良いところを組み合わせる」という立場をとれます。その場合も On the other hand で両面を示し、So I think ～ で結論をはっきり書きましょう。',
  ),
  'rw12': (
    'あなたの考え方を変えた本・映画・番組について説明してください。そこから何を学びましたか。',
    'A documentary about ocean plastic changed the way I think about shopping. It showed how plastic bags and bottles end up in the sea and harm animals such as turtles and birds. Before watching it, I never thought about what happened to my trash. After that, I started carrying my own bag and water bottle every day. I learned that small daily choices, when made by many people, can have a big effect on the environment.',
    '海のプラスチックについてのドキュメンタリーが、買い物についての考え方を変えました。その番組は、レジ袋やペットボトルが最終的に海に流れ着き、カメや鳥などの動物を傷つける様子を見せていました。見る前は、自分のごみがどうなるかを考えたこともありませんでした。それ以来、毎日マイバッグと水筒を持ち歩くようになりました。多くの人が行えば、日々の小さな選択が環境に大きな影響を与えうると学びました。',
    'Before ～ / After that で「見る前と後の変化」をはっきり書くと、問いの「考え方が変わった」に正面から答えられます。最後に I learned that ～ で学んだことをまとめましょう。',
  ),
  'rw13': (
    '大都市と田舎、どちらに住むほうがよいでしょうか。意見を説明してください。',
    'In my opinion, living in a big city is better, at least for young people. Cities offer more job opportunities, and it is easier to meet people with different backgrounds and ideas. Public transport is also convenient, so you do not need a car. However, cities can be expensive and crowded, and some people miss nature. Later in life, I might move to the countryside, but for now the city suits my needs.',
    '私の意見では、少なくとも若い人にとっては大都市に住むほうがよいと思います。都市には仕事の機会が多く、さまざまな背景や考えを持つ人と出会いやすいです。公共交通も便利なので、車がなくても困りません。ただし、都市は物価が高く混雑していて、自然が恋しくなる人もいます。人生の後半には田舎に引っ越すかもしれませんが、今は都市が自分に合っています。',
    'at least for young people のように条件を付けると、意見が極端にならず説得力が出ます。However で短所も認め、最後に自分の結論へ戻る構成にしましょう。',
  ),
  'rw14': (
    '学校や職場で直面した困難について書いてください。どのように対処しましたか。',
    'Last year, I had to give a presentation in English at work, which was a big challenge for me. I was nervous because my speaking skills were weak. To prepare, I wrote a script, practiced it every evening, and asked a coworker to listen and give me feedback. On the day, I still felt nervous, but the presentation went well. This experience taught me that careful preparation can make a difficult task much easier.',
    '昨年、職場で英語のプレゼンテーションをしなければならず、私にとって大きな挑戦でした。話す力に自信がなかったので緊張しました。準備として、原稿を書き、毎晩練習し、同僚に聞いてもらって意見をもらいました。当日もやはり緊張しましたが、発表はうまくいきました。この経験から、入念な準備で難しい課題もずっと楽になると学びました。',
    '「状況→なぜ大変だったか→何をしたか（具体的な行動を3つ）→結果→学んだこと」の5段構成です。過去の話なので過去形でそろえ、最後だけ一般論（現在形）にします。',
  ),
  'rw15': (
    '学生は楽器を習うことを義務づけられるべきでしょうか。理由を挙げて答えてください。',
    'I do not think students should be required to learn a musical instrument. Music is valuable, and it can improve concentration and creativity. However, students have different interests and talents, and forcing them to practice may make them dislike music. It would be better for schools to offer instruments as an option, along with other activities such as sports or art. In this way, students could choose what they truly enjoy.',
    '私は、学生が楽器を習うことを義務づけるべきではないと思います。音楽には価値があり、集中力や創造力を高めることもあります。しかし、学生の興味や才能はさまざまで、無理に練習させると音楽を嫌いにさせてしまうかもしれません。学校はスポーツや美術などほかの活動と並んで、楽器を選択肢の一つとして用意するほうがよいでしょう。そうすれば、学生は本当に楽しめるものを選べます。',
    '反対の立場でも、まず相手側の良い点（Music is valuable）を認めてから However で自分の理由を述べると、公平で説得力のある文章になります。最後に代案（offer as an option）を出すと締まります。',
  ),
  'rw16': (
    '在宅勤務のほうがオフィス勤務より生産的だと考える人もいます。賛成ですか、反対ですか。あなたの考えを説明してください。',
    'I partly agree that working from home can be more productive. Without a long commute, workers have more time and energy, and they can focus without being interrupted by colleagues. Many people also find it easier to organize their own schedule. On the other hand, creative discussions and training are often more effective in person. Therefore, I believe a mix of home and office work is the most productive arrangement for most companies.',
    '私は、在宅勤務のほうが生産的になりうるという意見に部分的に賛成です。長い通勤がなければ時間とエネルギーに余裕ができ、同僚にじゃまされずに集中できます。自分で予定を組みやすいと感じる人も多いです。一方で、創造的な話し合いや研修は対面のほうが効果的なことが多いです。したがって、ほとんどの会社にとっては、在宅とオフィスを組み合わせる働き方が最も生産的だと考えます。',
    'I partly agree（部分的に賛成）は便利な立場です。賛成の理由→On the other hand で反対側→Therefore で結論、と論理の流れを示す語をはっきり使いましょう。',
  ),
  'rw17': (
    '政府は宇宙開発と地球上の問題の解決、どちらにより多くのお金を使うべきでしょうか。理由を挙げて意見を述べてください。',
    'Governments should spend more money on solving problems on Earth, such as poverty, health care, and climate change. These issues affect millions of people today, and the results of spending are direct and visible. That said, space research should not be stopped completely. Satellites help us predict the weather and monitor the environment, which also benefits life on Earth. The key is to set clear priorities and focus first on the most urgent needs.',
    '政府は、貧困・医療・気候変動など地球上の問題の解決にもっとお金を使うべきです。これらの問題は今まさに何百万人もの人に影響を与えており、お金を使った結果が直接目に見えます。とはいえ、宇宙研究を完全にやめるべきではありません。人工衛星は天気予報や環境の監視に役立ち、それは地球上の生活のためにもなっています。大切なのは、優先順位をはっきり決め、最も差し迫った必要から取り組むことです。',
    'such as で具体例を挙げ、That said（とはいえ）で反対側の価値を認めています。結論で The key is to ～ と提案の形にすると、硬めの意見文らしくなります。',
  ),
  'rw18': (
    '多くの美術館・博物館が無料で入館できるようにしています。この方針の利点は費用を上回るでしょうか。説明してください。',
    'I believe the benefits of free museum entry outweigh the costs. When entry is free, families with low incomes and students can visit more often, which makes culture available to everyone. Museums can also attract more visitors who may spend money in cafes and shops. Of course, museums need funding, so governments and private donors must support them. Still, a society where everyone can learn from art and history is worth the investment.',
    '私は、美術館・博物館の入館無料化の利点は費用を上回ると考えます。無料なら、収入の少ない家庭や学生がもっと頻繁に訪れることができ、文化が誰にでも開かれます。カフェや売店でお金を使うかもしれない来館者を増やすこともできます。もちろん美術館には資金が必要なので、政府や民間の寄付者が支える必要があります。それでも、誰もが芸術や歴史から学べる社会には、それだけの投資の価値があります。',
    '設問の語（benefits, outweigh, costs）をそのまま使って立場を述べると、問いにまっすぐ答えていることが伝わります。Of course ～. Still, ～. は「譲歩→再主張」の型です。',
  ),
  'rw19': (
    '学校は学問的な科目よりも、実生活に役立つ技能にもっと力を入れるべきだと主張する人もいます。あなたの意見は。',
    'I think schools should teach more practical life skills, but not at the cost of academic subjects. Many young people leave school without knowing how to manage money, cook simple meals, or understand a contract. These skills are necessary for an independent life. At the same time, subjects like math and history develop logical thinking and knowledge of the world. Schools could connect the two, for example by using real budgets in math lessons.',
    '学校は実生活の技能をもっと教えるべきだと思いますが、学問的な科目を犠牲にすべきではありません。多くの若者は、お金の管理や簡単な料理、契約書の読み方を知らないまま学校を卒業します。これらは自立した生活に必要な技能です。同時に、数学や歴史のような科目は論理的思考と世界についての知識を育てます。たとえば数学の授業で実際の家計を使うなど、学校は両者を結びつけることができるでしょう。',
    'not at the cost of ～（～を犠牲にしてではなく）で条件付きの賛成を示しています。最後に for example で具体的な解決策を出すと、ただの意見より一段深い答えになります。',
  ),
  'rw20': (
    'インターネットは人々の友人関係の作り方をどのように変えたでしょうか。良い面と悪い面の両方について論じてください。',
    'The internet has changed friendship in both positive and negative ways. On the positive side, people can find others with the same interests anywhere in the world and stay in touch with old friends easily. This is especially helpful for people who feel isolated where they live. On the negative side, online contact can replace face-to-face meetings, and some friendships become shallow. I think the internet works best as a way to support real-life relationships, not replace them.',
    'インターネットは友人関係を良い方向にも悪い方向にも変えました。良い面としては、世界中どこにいても同じ興味を持つ人を見つけられ、昔の友達とも簡単に連絡を取り続けられます。これは、住んでいる場所で孤立していると感じる人にとって特に助けになります。悪い面としては、オンラインのやりとりが直接会うことに取って代わり、関係が浅くなることもあります。インターネットは現実の人間関係を置き換えるのではなく、支えるものとして使うのが一番だと思います。',
    '「両面を論じよ」という問いには On the positive side / On the negative side で段落内をはっきり分けます。最後に自分の考え（I think ～）を一文で加えると、ただの列挙で終わりません。',
  ),
  'rw21': (
    '好きな季節を説明してください。その時期にどんなことをするのが好きですか。',
    'My favorite season is autumn. The weather is cool and dry, so it is comfortable to spend time outside. I enjoy hiking in the mountains when the leaves turn red and yellow. Autumn is also a great season for food, and I love eating sweet potatoes and fresh rice. In the evenings, I like to read a book with a cup of hot tea. For me, autumn is the most relaxing time of the year.',
    '私の好きな季節は秋です。涼しく乾燥しているので、外で過ごすのが快適です。葉が赤や黄色に色づく頃に山をハイキングするのが楽しみです。秋は食べ物もおいしい季節で、さつまいもや新米を食べるのが大好きです。夜は温かいお茶を飲みながら本を読むのが好きです。私にとって秋は一年で一番くつろげる時期です。',
    '季節の特徴（天気）→ 外での活動 → 食べ物 → 夜の過ごし方 → まとめ、と話題を1文ずつ変えていく構成です。so / when / and でつないで、短い文が続かないようにしましょう。',
  ),
  'rw22': (
    '好きなペットや動物について書いてください。なぜ好きなのですか。',
    'I really like dogs, especially my family\'s dog, Hana. She is a medium-sized dog with soft brown fur. Every morning, she waits by the door because she knows it is time for a walk. Dogs are loyal and friendly, and they seem to understand how people feel. When I am tired or sad, Hana sits next to me quietly. I think having a dog makes a home warmer and happier.',
    '私は犬が本当に好きで、特に家で飼っている犬のハナが大好きです。ハナはやわらかい茶色の毛をした中型犬です。毎朝、散歩の時間だとわかっていて、ドアのそばで待っています。犬は忠実で人懐っこく、人の気持ちを理解しているように見えます。私が疲れていたり悲しかったりすると、ハナは静かに隣に座ってくれます。犬がいると家がより温かく、幸せになると思います。',
    '一般論（Dogs are loyal）と具体例（Hana の行動）を交互に書くと、好きな理由に説得力が出ます。外見は with soft brown fur のように with でまとめて描写できます。',
  ),
  'rw23': (
    'あなたの町でよく行く場所を説明してください。そこで何をしますか。',
    'A place I often visit in my town is the public library near the station. It is a modern building with large windows and a quiet reading room on the second floor. I usually go there on Saturday afternoons to study or borrow novels. The library also holds free events, such as English conversation groups, which I sometimes join. I like it because I can concentrate there much better than at home.',
    '私が町でよく行く場所は、駅の近くの公立図書館です。大きな窓のある近代的な建物で、2階には静かな閲覧室があります。たいてい土曜の午後に行って、勉強したり小説を借りたりします。図書館では英会話グループなどの無料イベントも開かれていて、私もときどき参加します。家よりずっと集中できるので気に入っています。',
    '場所の説明（どこ・どんな建物）→ いつ・何をするか → 追加情報 → 好きな理由、の順です。which I sometimes join のように関係代名詞で情報を付け足すと、文の数を増やさずに内容を深められます。',
  ),
  'rw24': (
    '紙の本を読むのが好きな人もいれば、電子書籍が好きな人もいます。あなたはどちらが好きで、なぜですか。',
    'I prefer paper books, although e-books are very convenient. When I read a paper book, I feel more focused because there are no notifications or other apps to distract me. I also like the feeling of turning pages and seeing how much I have read. However, I use e-books when I travel, because I can carry many books in one small device. At home, though, a paper book is always my first choice.',
    '電子書籍もとても便利ですが、私は紙の本のほうが好きです。紙の本を読むときは、気を散らす通知やほかのアプリがないので、より集中できます。ページをめくる感触や、どれだけ読んだかが目で見えるのも好きです。ただし、旅行のときは小さな端末1つで何冊も持ち運べるので電子書籍を使います。でも家では、いつも紙の本を選びます。',
    'although で最初から相手側の長所を認めつつ立場を示しています。However で例外の場面を挙げ、though で自分の立場に戻る、という譲歩の流れを練習しましょう。',
  ),
  'rw25': (
    'あなたの生活を良くした習慣について説明してください。どのように始めましたか。',
    'One habit that has improved my life is going to bed at the same time every night. A few years ago, I often stayed up late watching videos, and I felt tired every morning. I decided to set an alarm for half past ten every night to remind me to turn off my phone. At first it was difficult, but after a few weeks it became natural. Now I wake up with more energy and can concentrate better during the day.',
    '私の生活を良くした習慣の一つは、毎晩同じ時間に寝ることです。数年前は動画を見てよく夜更かしをし、毎朝疲れていました。そこで、スマホの電源を切るのを思い出せるよう、毎晩10時半にアラームを設定することにしました。最初は大変でしたが、数週間で自然にできるようになりました。今では元気に目覚め、日中もよく集中できます。',
    '「習慣→以前の状態→始めたきっかけと方法→最初の苦労→今の変化」の流れです。A few years ago / At first / after a few weeks / Now と時を表す語で変化を見せましょう。',
  ),
  'rw26': (
    '学生は制服を着るべきでしょうか。理由を挙げて意見を説明してください。',
    'I think students should wear school uniforms. First, uniforms save time and money, because students do not need to choose clothes every morning or buy many fashionable items. Second, they reduce pressure between students, since no one is judged by what they wear. Some people say uniforms limit self-expression, but students can still express themselves through their ideas, hobbies, and activities. Overall, the advantages are greater than the disadvantages.',
    '学生は制服を着るべきだと思います。第一に、毎朝服を選んだり流行の服をたくさん買ったりする必要がないので、時間とお金の節約になります。第二に、着ている物で判断されることがないので、学生どうしのプレッシャーが減ります。制服は自己表現を制限すると言う人もいますが、学生は考えや趣味、活動を通して自分を表現できます。全体として、利点のほうが欠点より大きいと考えます。',
    'Some people say ～, but ... は反対意見に答える定番の形です。First / Second の理由のあとに入れて、Overall で結論を書くと、50語以上の意見文が組み立てやすくなります。',
  ),
  'rw27': (
    '何かについて考えを変えたときのことを書いてください。何がきっかけで変わりましたか。',
    'I used to think that running was boring and only for very athletic people. Two years ago, a friend asked me to join a short charity run, and I agreed only to help her. During the training, I discovered that running with others was actually fun, and I felt proud when I finished the race. That experience changed my mind completely. Now I run three times a week and even enjoy running alone.',
    '以前は、ランニングは退屈で、運動の得意な人だけのものだと思っていました。2年前、友達に短いチャリティーランに誘われ、彼女を手伝うためだけに参加することにしました。練習の間に、人と一緒に走るのは実は楽しいと気づき、完走したときには誇らしく感じました。その経験で考えがすっかり変わりました。今では週3回走り、ひとりで走るのも楽しんでいます。',
    'used to think（以前は～と思っていた）で始めると「考えが変わった」話の型になります。きっかけ（過去形）→ 気づき（discovered）→ 今（Now）と時制を切り替えましょう。',
  ),
  'rw28': (
    '大学教育は誰にとっても無料であるべきだと考える人もいます。賛成ですか、反対ですか。あなたの考えを説明してください。',
    'I agree that university education should be free, or at least much cheaper than it is today. Talented students from poor families often give up on university because of the high cost. Free education would give everyone a fair chance and help the country develop skilled workers. Critics argue that taxes would increase, which is true. However, I believe an educated population benefits the whole society, so the cost is a worthwhile investment.',
    '大学教育は無料にすべきだ、少なくとも今よりずっと安くすべきだという意見に賛成です。貧しい家庭の優秀な学生は、費用の高さのために大学をあきらめることがよくあります。無料の教育はすべての人に公平な機会を与え、国が熟練した働き手を育てる助けにもなります。批判する人は税金が上がると主張しますが、それは事実です。しかし、教育を受けた国民は社会全体の利益になるので、その費用は価値ある投資だと考えます。',
    'or at least ～ で主張の幅を持たせ、Critics argue ～, which is true. However, ... と反論を認めてから乗り越える形を使っています。高得点の意見文に欠かせない構成です。',
  ),
  'rw29': (
    '親しい友達が少しいるのと、気軽な友達がたくさんいるのと、どちらがよいでしょうか。理由と例を挙げて答えてください。',
    'In my view, it is better to have a few close friends than many casual ones. Close friends know you well, so they can give honest advice and real support when you face problems. For example, when I lost my job last year, two close friends helped me update my resume and stayed in touch every day. Casual friends are enjoyable to spend time with, but they rarely offer that kind of help.',
    '私の考えでは、気軽な友達がたくさんいるより、親しい友達が少しいるほうがよいです。親しい友達はあなたをよく知っているので、困ったときに正直な助言と本当の支えをくれます。たとえば、昨年私が仕事を失ったとき、親しい友達2人が履歴書の書き直しを手伝い、毎日連絡をくれました。気軽な友達と過ごすのは楽しいですが、そうした助けをくれることはめったにありません。',
    '個人的な経験を For example で入れると、理由に具体性が出ます。最後に相手側の長所（enjoyable）を認めつつ but で自分の立場を強調する終わり方も効果的です。',
  ),
  'rw30': (
    '多くの都市が自家用車の利用を減らそうとしています。この政策の利点と欠点は何でしょうか。',
    'Reducing the use of private cars has clear advantages. It lowers air pollution and traffic noise, and it makes streets safer for children and cyclists. It can also encourage people to walk more, which improves public health. However, there are disadvantages. People who live far from public transport or need to carry heavy goods may find daily life more difficult. Shops in city centers may also lose customers. A successful policy must offer good alternatives before limiting cars.',
    '自家用車の利用を減らすことには明らかな利点があります。大気汚染と交通騒音が減り、子どもや自転車にとって道路がより安全になります。人々がもっと歩くようになり、健康の増進にもつながります。しかし、欠点もあります。公共交通から遠くに住む人や重い荷物を運ぶ必要がある人にとっては、日々の生活が不便になるかもしれません。中心街の店が客を失う可能性もあります。政策を成功させるには、車を制限する前に十分な代わりの手段を用意する必要があります。',
    '利点と欠点を問われたら、それぞれ2つずつ挙げてから最後に自分の結論を1文で書くと、バランスのとれた答えになります。However, there are disadvantages. のように短い文で話題の転換を示すのも有効です。',
  ),
};
