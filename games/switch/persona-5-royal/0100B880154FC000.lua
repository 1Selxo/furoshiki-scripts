-- reader: title ペルソナ５ ザ・ロイヤル (Persona 5 Royal)
-- reader: version Japanese Switch 1.0.0
-- reader: reads Dialogue, speaker names, party chatter, and choices
-- reader: no hooks
-- Character map adapted from 0xDC00/scripts, Persona 5 Royal by
-- Koukdw & [DC] and libPCAtlus.js. https://github.com/0xDC00/scripts
--[[
MIT License

Copyright (c) 2021 0xDC00

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

]]
if reader.build_id ~= "0C7233FFBED4013B1E8193B79899907AE7387D62" then
    error("Expected the Japanese base game")
end
local charset = table.concat({
    [==[................................ !"#$%&′()*+,-./0123456789:;<=>?]==],
    [==[@ABCDEFGHIJKLMNOPQRSTUVWXYZ[＼]^_`abcdefghijklmnopqrstuvwxyz{|}~ぁ]==],
    [==[あぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめ]==],
    [==[もゃやゅゆょよらりるれろゎわゐゑをんァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノ]==],
    [==[ハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲンヴヵヶ、。・゛゜´｀¨ヽヾゝゞ〃仝々〆〇ー‐～∥…‥“]==],
    [==[〔〕〈〉《》「」『』【】－±×・÷≠≦≧∞∴♂♀°′″℃￥￠￡§☆★○●◎◇◆□■△▲▽▼※〒→←↑↓〓ΑΒΓΔΕΖΗΘΙΚΛΜ]==],
    [==[ΝΞΟΠΡΣΤΥΦΧΨΩαβγδεζηθικλμνξοπρστυφχψωАБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪ]==],
    [==[ЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя亜唖娃阿哀愛挨姶逢葵茜穐悪握渥旭葦芦鯵梓圧斡扱宛姐虻]==],
    [==[飴絢綾鮎或粟袷安庵按暗案闇鞍杏以伊位依偉囲夷委威尉惟意慰易椅為畏異移維緯胃萎衣謂違遺医井亥域育郁磯一壱溢逸稲茨芋鰯允印咽員因姻引]==],
    [==[飲淫胤蔭院陰隠韻吋右宇烏羽迂雨卯鵜窺丑碓臼渦嘘唄欝蔚鰻姥厩浦瓜閏噂云運雲荏餌叡営嬰影映曳栄永泳洩瑛盈穎頴英衛詠鋭液疫益駅悦謁越閲]==],
    [==[榎厭円園堰奄宴延怨掩援沿演炎焔煙燕猿縁艶苑薗遠鉛鴛塩於汚甥凹央奥往応押旺横欧殴王翁襖鴬鴎黄岡沖荻億屋憶臆桶牡乙俺卸恩温穏音下化仮]==],
    [==[何伽価佳加可嘉夏嫁家寡科暇果架歌河火珂禍禾稼箇花苛茄荷華菓蝦課嘩貨迦過霞蚊俄峨我牙画臥芽蛾賀雅餓駕介会解回塊壊廻快怪悔恢懐戒拐改]==],
    [==[魁晦械海灰界皆絵芥蟹開階貝凱劾外咳害崖慨概涯碍蓋街該鎧骸浬馨蛙垣柿蛎鈎劃嚇各廓拡撹格核殻獲確穫覚角赫較郭閣隔革学岳楽額顎掛笠樫橿]==],
    [==[梶鰍潟割喝恰括活渇滑葛褐轄且鰹叶椛樺鞄株兜竃蒲釜鎌噛鴨栢茅萱粥刈苅瓦乾侃冠寒刊勘勧巻喚堪姦完官寛干幹患感慣憾換敢柑桓棺款歓汗漢澗]==],
    [==[潅環甘監看竿管簡緩缶翰肝艦莞観諌貫還鑑間閑関陥韓館舘丸含岸巌玩癌眼岩翫贋雁頑顔願企伎危喜器基奇嬉寄岐希幾忌揮机旗既期棋棄機帰毅気]==],
    [==[汽畿祈季稀紀徽規記貴起軌輝飢騎鬼亀偽儀妓宜戯技擬欺犠疑祇義蟻誼議掬菊鞠吉吃喫桔橘詰砧杵黍却客脚虐逆丘久仇休及吸宮弓急救朽求汲泣灸]==],
    [==[球究窮笈級糾給旧牛去居巨拒拠挙渠虚許距鋸漁禦魚亨享京供侠僑兇競共凶協匡卿叫喬境峡強彊怯恐恭挟教橋況狂狭矯胸脅興蕎郷鏡響饗驚仰凝尭]==],
    [==[暁業局曲極玉桐粁僅勤均巾錦斤欣欽琴禁禽筋緊芹菌衿襟謹近金吟銀九倶句区狗玖矩苦躯駆駈駒具愚虞喰空偶寓遇隅串櫛釧屑屈掘窟沓靴轡窪熊隈]==],
    [==[粂栗繰桑鍬勲君薫訓群軍郡卦袈祁係傾刑兄啓圭珪型契形径恵慶慧憩掲携敬景桂渓畦稽系経継繋罫茎荊蛍計詣警軽頚鶏芸迎鯨劇戟撃激隙桁傑欠決]==],
    [==[潔穴結血訣月件倹倦健兼券剣喧圏堅嫌建憲懸拳捲検権牽犬献研硯絹県肩見謙賢軒遣鍵険顕験鹸元原厳幻弦減源玄現絃舷言諺限乎個古呼固姑孤己]==],
    [==[庫弧戸故枯湖狐糊袴股胡菰虎誇跨鈷雇顧鼓五互伍午呉吾娯後御悟梧檎瑚碁語誤護醐乞鯉交佼侯候倖光公功効勾厚口向后喉坑垢好孔孝宏工巧巷幸]==],
    [==[広庚康弘恒慌抗拘控攻昂晃更杭校梗構江洪浩港溝甲皇硬稿糠紅紘絞綱耕考肯肱腔膏航荒行衡講貢購郊酵鉱砿鋼閤降項香高鴻剛劫号合壕拷濠豪轟]==],
    [==[麹克刻告国穀酷鵠黒獄漉腰甑忽惚骨狛込此頃今困坤墾婚恨懇昏昆根梱混痕紺艮魂些佐叉唆嵯左差査沙瑳砂詐鎖裟坐座挫債催再最哉塞妻宰彩才採]==],
    [==[栽歳済災采犀砕砦祭斎細菜裁載際剤在材罪財冴坂阪堺榊肴咲崎埼碕鷺作削咋搾昨朔柵窄策索錯桜鮭笹匙冊刷察拶撮擦札殺薩雑皐鯖捌錆鮫皿晒三]==],
    [==[傘参山惨撒散桟燦珊産算纂蚕讃賛酸餐斬暫残仕仔伺使刺司史嗣四士始姉姿子屍市師志思指支孜斯施旨枝止死氏獅祉私糸紙紫肢脂至視詞詩試誌諮]==],
    [==[資賜雌飼歯事似侍児字寺慈持時次滋治爾璽痔磁示而耳自蒔辞汐鹿式識鴫竺軸宍雫七叱執失嫉室悉湿漆疾質実蔀篠偲柴芝屡蕊縞舎写射捨赦斜煮社]==],
    [==[紗者謝車遮蛇邪借勺尺杓灼爵酌釈錫若寂弱惹主取守手朱殊狩珠種腫趣酒首儒受呪寿授樹綬需囚収周宗就州修愁拾洲秀秋終繍習臭舟蒐衆襲讐蹴輯]==],
    [==[週酋酬集醜什住充十従戎柔汁渋獣縦重銃叔夙宿淑祝縮粛塾熟出術述俊峻春瞬竣舜駿准循旬楯殉淳準潤盾純巡遵醇順処初所暑曙渚庶緒署書薯藷諸]==],
    [==[助叙女序徐恕鋤除傷償勝匠升召哨商唱嘗奨妾娼宵将小少尚庄床廠彰承抄招掌捷昇昌昭晶松梢樟樵沼消渉湘焼焦照症省硝礁祥称章笑粧紹肖菖蒋蕉]==],
    [==[衝裳訟証詔詳象賞醤鉦鍾鐘障鞘上丈丞乗冗剰城場壌嬢常情擾条杖浄状畳穣蒸譲醸錠嘱埴飾拭植殖燭織職色触食蝕辱尻伸信侵唇娠寝審心慎振新晋]==],
    [==[森榛浸深申疹真神秦紳臣芯薪親診身辛進針震人仁刃塵壬尋甚尽腎訊迅陣靭笥諏須酢図厨逗吹垂帥推水炊睡粋翠衰遂酔錐錘随瑞髄崇嵩数枢趨雛据]==],
    [==[杉椙菅頗雀裾澄摺寸世瀬畝是凄制勢姓征性成政整星晴棲栖正清牲生盛精聖声製西誠誓請逝醒青静斉税脆隻席惜戚斥昔析石積籍績脊責赤跡蹟碩切]==],
    [==[拙接摂折設窃節説雪絶舌蝉仙先千占宣専尖川戦扇撰栓栴泉浅洗染潜煎煽旋穿箭線繊羨腺舛船薦詮賎践選遷銭銑閃鮮前善漸然全禅繕膳糎噌塑岨措]==],
    [==[曾曽楚狙疏疎礎祖租粗素組蘇訴阻遡鼠僧創双叢倉喪壮奏爽宋層匝惣想捜掃挿掻操早曹巣槍槽漕燥争痩相窓糟総綜聡草荘葬蒼藻装走送遭鎗霜騒像]==],
    [==[増憎臓蔵贈造促側則即息捉束測足速俗属賊族続卒袖其揃存孫尊損村遜他多太汰詑唾堕妥惰打柁舵楕陀駄騨体堆対耐岱帯待怠態戴替泰滞胎腿苔袋]==],
    [==[貸退逮隊黛鯛代台大第醍題鷹滝瀧卓啄宅托択拓沢濯琢託鐸濁諾茸凧蛸只叩但達辰奪脱巽竪辿棚谷狸鱈樽誰丹単嘆坦担探旦歎淡湛炭短端箪綻耽胆]==],
    [==[蛋誕鍛団壇弾断暖檀段男談値知地弛恥智池痴稚置致蜘遅馳築畜竹筑蓄逐秩窒茶嫡着中仲宙忠抽昼柱注虫衷註酎鋳駐樗瀦猪苧著貯丁兆凋喋寵帖帳]==],
    [==[庁弔張彫徴懲挑暢朝潮牒町眺聴脹腸蝶調諜超跳銚長頂鳥勅捗直朕沈珍賃鎮陳津墜椎槌追鎚痛通塚栂掴槻佃漬柘辻蔦綴鍔椿潰坪壷嬬紬爪吊釣鶴亭]==],
    [==[低停偵剃貞呈堤定帝底庭廷弟悌抵挺提梯汀碇禎程締艇訂諦蹄逓邸鄭釘鼎泥摘擢敵滴的笛適鏑溺哲徹撤轍迭鉄典填天展店添纏甜貼転顛点伝殿澱田]==],
    [==[電兎吐堵塗妬屠徒斗杜渡登菟賭途都鍍砥砺努度土奴怒倒党冬凍刀唐塔塘套宕島嶋悼投搭東桃梼棟盗淘湯涛灯燈当痘祷等答筒糖統到董蕩藤討謄豆]==],
    [==[踏逃透鐙陶頭騰闘働動同堂導憧撞洞瞳童胴萄道銅峠鴇匿得徳涜特督禿篤毒独読栃橡凸突椴届鳶苫寅酉瀞噸屯惇敦沌豚遁頓呑曇鈍奈那内乍凪薙謎]==],
    [==[灘捺鍋楢馴縄畷南楠軟難汝二尼弐迩匂賑肉虹廿日乳入如尿韮任妊忍認濡禰祢寧葱猫熱年念捻撚燃粘乃廼之埜嚢悩濃納能脳膿農覗蚤巴把播覇杷波]==],
    [==[派琶破婆罵芭馬俳廃拝排敗杯盃牌背肺輩配倍培媒梅楳煤狽買売賠陪這蝿秤矧萩伯剥博拍柏泊白箔粕舶薄迫曝漠爆縛莫駁麦函箱硲箸肇筈櫨幡肌畑]==],
    [==[畠八鉢溌発醗髪伐罰抜筏閥鳩噺塙蛤隼伴判半反叛帆搬斑板氾汎版犯班畔繁般藩販範釆煩頒飯挽晩番盤磐蕃蛮匪卑否妃庇彼悲扉批披斐比泌疲皮碑]==],
    [==[秘緋罷肥被誹費避非飛樋簸備尾微枇毘琵眉美鼻柊稗匹疋髭彦膝菱肘弼必畢筆逼桧姫媛紐百謬俵彪標氷漂瓢票表評豹廟描病秒苗錨鋲蒜蛭鰭品彬斌]==],
    [==[浜瀕貧賓頻敏瓶不付埠夫婦富冨布府怖扶敷斧普浮父符腐膚芙譜負賦赴阜附侮撫武舞葡蕪部封楓風葺蕗伏副復幅服福腹複覆淵弗払沸仏物鮒分吻噴]==],
    [==[墳憤扮焚奮粉糞紛雰文聞丙併兵塀幣平弊柄並蔽閉陛米頁僻壁癖碧別瞥蔑箆偏変片篇編辺返遍便勉娩弁鞭保舗鋪圃捕歩甫補輔穂募墓慕戊暮母簿菩]==],
    [==[倣俸包呆報奉宝峰峯崩庖抱捧放方朋法泡烹砲縫胞芳萌蓬蜂褒訪豊邦鋒飽鳳鵬乏亡傍剖坊妨帽忘忙房暴望某棒冒紡肪膨謀貌貿鉾防吠頬北僕卜墨撲]==],
    [==[朴牧睦穆釦勃没殆堀幌奔本翻凡盆摩磨魔麻埋妹昧枚毎哩槙幕膜枕鮪柾鱒桝亦俣又抹末沫迄侭繭麿万慢満漫蔓味未魅巳箕岬密蜜湊蓑稔脈妙粍民眠]==],
    [==[務夢無牟矛霧鵡椋婿娘冥名命明盟迷銘鳴姪牝滅免棉綿緬面麺摸模茂妄孟毛猛盲網耗蒙儲木黙目杢勿餅尤戻籾貰問悶紋門匁也冶夜爺耶野弥矢厄役]==],
    [==[約薬訳躍靖柳薮鑓愉愈油癒諭輸唯佑優勇友宥幽悠憂揖有柚湧涌猶猷由祐裕誘遊邑郵雄融夕予余与誉輿預傭幼妖容庸揚揺擁曜楊様洋溶熔用窯羊耀]==],
    [==[葉蓉要謡踊遥陽養慾抑欲沃浴翌翼淀羅螺裸来莱頼雷洛絡落酪乱卵嵐欄濫藍蘭覧利吏履李梨理璃痢裏裡里離陸律率立葎掠略劉流溜琉留硫粒隆竜龍]==],
    [==[侶慮旅虜了亮僚両凌寮料梁涼猟療瞭稜糧良諒遼量陵領力緑倫厘林淋燐琳臨輪隣鱗麟瑠塁涙累類令伶例冷励嶺怜玲礼苓鈴隷零霊麗齢暦歴列劣烈裂]==],
    [==[廉恋憐漣煉簾練聯蓮連錬呂魯櫓炉賂路露労婁廊弄朗楼榔浪漏牢狼篭老聾蝋郎六麓禄肋録論倭和話歪賄脇惑枠鷲亙亘鰐詫藁蕨椀湾碗腕♡♥🐾💀😁]==],
    [==[😞😢😆😺💋✨・・・・　　　　　　　　　　　　　　　　　　　　　　　　　　　　　　　　　酩酊煌蜃熾祠跋扈巫憫蟲磔倅殲丼刹絆綺踪囁傲]==],
    [==[貪偃榴弩鴉韋脛鋏髑髏祟鬱悍佇嗚邂逅ⅠⅣ埒騙贖罠眸謳號蜻蛉鬣蠢洒眩曰贄奢呟曖峙枷珈琲璧椒舐憑暫恍渾颯痺賽瞑籠祀攪絆驕嬌眞祓闊唸埃呻]==],
    [==[焉鉈逞頷磋漱垓梵嗅甦淹慄嘘笄藺踵澪凰鉤搏搗褄拗餃媚炸睨訝炒茹囮轢彷拉爛駘訛鈿沽遽艘屁几箋咆哮揉儚弉冉矮嘲呵贔屓涎袂徨戮澤魑魍魎蛛]==],
    [==[茫翔芒♪閻躾冤鸞屏藉咎刮攫腑婉餞貶啖檻棍黎洸做軋嗜暈穢摯饉饒跪嵌岾咥凛贅侘咤掟疼癪愕繚瑣獰簒恫痒狡猾紆晰嶽緻憊俯迸邁躓謗瞞誅藪烙]==],
    [==[瞼煥檸檬鍮辣蜀魏毟絨毯胄捏乖仄帷匕筐彗僥竄幇餡筍緘僭苺撻杞錮朦朧懺斃簀囃揶揄嗟眷蹂躙嘔焙涸喩譚撼姜誂壺鬨荳蒄齎痙攣勒娑訶羞憚拮檜]==],
    [==[蜥蜴毀猥隕詭躊躇燻蝸渗慟哭鍼彙剪徘徊痍慇懃穹夥疸謐炙敲遙闖澁薔薇搦沁棘羹鑽榜鑚皺悸櫃]==],
})
local glyphs = {}
for _, code in utf8.codes(charset) do glyphs[#glyphs + 1] = utf8.char(code) end


-- The game keeps its message windows in a list that starts at LIST:
--   node    +0x08 next node, +0x10 number, +0x18 window
--   window  +0x00 state, +0x08 message file, +0x20 name's line, +0x30 message (0: none),
--           +0x38 last text line, +0x4a page, +0x68 choice's message, +0x70 last answer's line,
--           +0x318 kind of box, +0x348 box
--   line    +0x04 left edge * 16, +0x08 top edge * 8, +0x0c width, +0x28 first letter,
--           +0x30 last letter, +0x38 previous line or answer, all on a 1920x1080 screen
--   letter  +0x00 code, +0x0c width, +0x18 colour (low byte: opacity), +0x40 next letter
-- The state's low byte is 3 while a page is typed out and 4 once the game waits on it. Party
-- chatter reaches 4 only as it leaves, so a page also counts as shown when its last letter does.
-- Bits 12 to 14 of the state are 1 as a choice opens, 2 while it waits and 3 once it is
-- answered, when only the chosen answer is left in the list.
-- A message holds its page count at +0x18 and its speaker's number at +0x1a, -1 for none.
-- Answers are drawn by the box, and their own lines stay off screen. The box keeps x, y and
-- an angle in degrees for each answer, on a 1280x720 screen; x is -1000 while one is hidden.
-- PLACES says where that table starts in each kind of box that can show answers.
local PLACES={[0]=0x28,[1]=0x78,[5]=0x2c,[6]=0x3c,[10]=0x28,[11]=0x78,[12]=0x78}
local LIST=reader.base+0x231A7C8
-- Bit 0: the 3D scene is drawn. The log and the menus turn it off when they cover the screen.
local SCENE=reader.base+0x1DFF7E4
local TYPING,SHOWN=3,4
local OPENING,WAITING=1,2
local HEIGHT=44

local function s16(a) local v=mem.u16(a) return v and (v>=0x8000 and v-0x10000 or v) end

local function character(code)
    if code<0x100 then return code>=0x20 and code<0x7f and string.char(code) or nil end
    return glyphs[128*((code>>8)-0x80)+(code&0xff)-0x60+1]
end

-- The letters drawn in one line and their cells. With a place, the line starts that far
-- along from it and follows its angle; a place of false leaves the letters without cells.
local function read_line(line,out,cells,place,along)
    local x,y,width=mem.s32(line+4),mem.s32(line+8),mem.s32(line+12)
    if not x or not y or not width then return end
    x,y=x/16,y/8
    local dx,dy=1,0
    if place then
        dx,dy=math.cos(place[3]),math.sin(place[3])
        x,y=place[1]+along*dx,place[2]+along*dy
    end
    local letters,total={},0
    local letter=mem.u64(line+0x28)
    while letter and letter~=0 and #letters<128 do
        local data=mem.read(letter,0x48)
        if not data or #data<0x48 then return end
        local code,advance=string.unpack("<I2",data),string.unpack("<i4",data,13)
        letters[#letters+1]={code,advance}
        total=total+advance
        letter=string.unpack("<I8",data,0x41)
    end
    local scale=total>0 and width/total or 1
    for _,l in ipairs(letters) do
        local w=l[2]*scale
        local c=character(l[1])
        if c then
            out[#out+1]=c
            cells[#cells+1]=place~=false and {x,y,w*dx,HEIGHT}
        end
        x,y=x+w*dx,y+w*dy
    end
end

-- The rows chained to this line, the last one drawn, from the top down. A name put into the
-- text splits its row into several lines at the same height; they are put together here.
local function rows(line)
    local list,seen={},{}
    while line and line~=0 and #list<32 and not seen[line] do
        list[#list+1]={line=line,x=mem.s32(line+4) or 0,y=mem.s32(line+8) or 0}
        seen[line]=true
        line=mem.u64(line+0x38)
    end
    table.sort(list,function(a,b) if a.y~=b.y then return a.y<b.y end return a.x<b.x end)
    local out={}
    for _,part in ipairs(list) do
        local row=out[#out]
        if not row or row[1].y~=part.y then row={} out[#out+1]=row end
        row[#row+1]=part
    end
    return out
end

local function read_rows(list,places)
    local out,cells={},{}
    for i,row in ipairs(list) do
        if i>1 then out[#out+1]="\n" cells[#cells+1]=false end
        for _,part in ipairs(row) do
            local place=places and (places[i] or false)
            read_line(part.line,out,cells,place,(part.x-row[1].x)/16)
        end
    end
    return table.concat(out),cells
end

local function same_cells(a,b)
    if not a or #a~=#b then return false end
    for i,c in ipairs(b) do
        local d=a[i]
        if (c and true)~=(d and true) then return false end
        if c and (math.abs(c[1]-d[1])>=1 or math.abs(c[2]-d[2])>=1) then return false end
    end
    return true
end

local scene=true

local function place(name,seen,cells)
    -- The scene went away under a window that was already open: the log is over it.
    if seen.scene and not scene then
        if seen.cells then reader.layout(name,nil) end
        seen.cells=nil
        return
    end
    if not cells or same_cells(seen.cells,cells) then return end
    seen.cells=cells
    reader.layout(name,{space={1920,1080},glyphs=cells})
end

-- What is on screen now, by window: messages and choices apart.
local shown={}
local function show(key,id,text,cells,event)
    local seen=shown[key]
    if not seen or seen.id~=id then
        seen={id=id,scene=scene}
        shown[key]=seen
        event.text,event.window=text,key
        reader.emit(event)
    end
    seen.alive=true
    place(key,seen,cells)
end

local function is_shown(window,state)
    if state&0xff~=TYPING then return state&0xff==SHOWN end
    local line=mem.u64(window+0x38)
    local letter=line and line~=0 and mem.u64(line+0x30) or 0
    return letter and letter~=0 and (mem.u32(letter+0x18) or 0)&0xff==0xff
end

local function read_message(number,window,state)
    local message=mem.u64(window+0x30)
    if not message or message==0 or not is_shown(window,state) then return end
    local page,pages=mem.u16(window+0x4a),mem.u16(message+0x18)
    if not page or not pages or page>=pages then return end
    local text,cells=read_rows(rows(mem.u64(window+0x38)))
    if not text:find("%S") then return end
    local speaker=""
    if s16(message+0x1a)>=0 then
        speaker=read_rows(rows(mem.u64(window+0x20)))
        if not speaker:gsub("　",""):find("%S") then speaker="" end
    end
    show("message"..number,message..":"..page,text,cells,{speaker=speaker})
end

-- Where the box draws each answer, from the top down; nil before it has placed any.
local function answer_places(window,count)
    local offset,box=PLACES[mem.u32(window+0x318) or -1],mem.u64(window+0x348)
    if not offset or not box or box==0 then return end
    local places,any={},false
    for i=1,count do
        local data=mem.read(box+offset+(i-1)*12,12)
        if not data or #data<12 then return end
        local x,y,angle=string.unpack("<fff",data)
        if x>-1000 and x<1280 and y>-100 and y<720 and (x~=0 or y~=0) then
            places[i]={x*1.5,y*1.5,math.rad(angle)}
            any=true
        end
    end
    return any and places or nil
end

local function read_choice(number,window,state)
    local last=mem.u64(window+0x70)
    local step=state>>12&7
    if (step~=OPENING and step~=WAITING) or not last or last==0 then return end
    local list=rows(last)
    local places=answer_places(window,#list)
    local answers,cells=read_rows(list,places)
    if not answers:find("%S") then return end
    if not places then cells=nil end
    show("choice"..number,last..":"..(mem.u32(window+0x68) or 0),answers,cells,{channel="choice"})
end

reader.on_frame(function()
    scene=(mem.u8(SCENE) or 1)&1==1
    for _,seen in pairs(shown) do seen.alive=false end
    local node,count=mem.u64(LIST),0
    while node and node~=0 and count<256 do
        count=count+1
        local data=mem.read(node,0x20)
        if not data or #data<0x20 then break end
        local number,window=string.unpack("<I4",data,0x11),string.unpack("<I8",data,0x19)
        local state=window~=0 and mem.u32(window) or 0
        if state~=0 then
            read_message(number,window,state)
            read_choice(number,window,state)
        end
        node=string.unpack("<I8",data,9)
    end
    for key,seen in pairs(shown) do
        if not seen.alive then
            shown[key]=nil
            if seen.cells then reader.layout(key,nil) end
        end
    end
end)
