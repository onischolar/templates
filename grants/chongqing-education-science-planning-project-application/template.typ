#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let pledge=("一、本人自愿申报重庆市教育科学规划课题，认可填写的《重庆市教育科学规划课题申报书》（以下简称为《课题申报书》）为有约束力协议，承诺对填写的《课题申报书》所涉及各项内容的真实性负责，保证没有知识产权争议；同意重庆市教育科学规划领导小组办公室有权使用《课题申报书》所有数据和资料；课题申报如获准立项,在研究中接受重庆市教育科学规划领导小组办公室及其委托部门的管理，并信守如下承诺：",
 "1.遵守法律法规。遵守我国《著作权法》和《专利法》等相关法律法规，以及我国政府签署加入的相关国际知识产权规定；按照《国家通用语言文字法》规定，正确规范使用中国语言文字、标点符号、数字及外国语言文字。",
 "2.遵循学术规范。科学设计研究方案，采用适当研究方法，按期完成研究任务，取得预期研究成果，保证研究成果质量；客观公正、准确介绍和评论已有学术成果，凡引用他人的观点、方案、资料数据等，无论是否公开发表，或是纸质还是电子版均清楚注释，转引文献资料如实说明。",
 "3.恪守学术道德。研究过程真实诚信，不以任何方式抄袭、剽窃或侵吞他人学术成果，杜绝伪注、伪造、篡改文献和数据等学术不端行为；研究成果真实有效，不重复发表研究成果，对课题负责人和参与者的各自贡献均要在成果中以明确方式标明，特别是为课题研究做出重要贡献的非课题组个人和集体要以明确方式标明。",
 "4.维护学术尊严。保持研究学者尊严，增强公共服务意识，维护社会公共利益，维护重庆市教育科学规划课题声誉，不以课题名义牟取非法利益。",
 "5.严遵管理规定。遵守《重庆市教育科学规划课题管理办法》及其成果管理有关规定，课题研究成果材料均在醒目位置标明如下字样：重庆市教育科学规划××年度×××课题（课题批准编号：×××）研究成果，课题名称和类别与课题立项通知书相一致。凡涉及政治、宗教、军事、民族等问题的研究成果须经重庆市教育科学规划领导小组办公室同意后方可公开发表。",
 "6.遵守财务制度。合理有效规范使用课题研究经费，不得滥用和挪用课题经费，自觉接受财务审计。",
 "二、作为课题负责人完全了解重庆市教育科学规划领导小组办公室有关管理规定，完全意识到本声明法律后果由本人承担，特授权重庆市教育科学规划领导小组办公室：有权保留并向有关部门或机构报送课题研究成果的原件、复印件、摘要和电子版；有权公布课题研究成果的全部或部分内容，同意以影印、缩印、扫描、出版等形式复制、保存、汇编课题研究成果；有权允许课题研究成果被他人查阅和借阅；有权推广研究成果，允许将课题研究成果通过内部报告、学术会议、专业报刊、大众媒体、专门网站、评奖等形式进行宣传、试验和培训。",)
#let instructions=("一、按照《重庆市教育科学规划课题管理办法》有关规定，使用“重庆市教育科学规划管理平台”在线填写《课题申报书》各项内容，填写完毕后在平台中下载自动生成的《课题申报书》Word文件，打开该文件补充图表（如有），重新调整格式（表内正文部分统一用宋体、小四号字体，页面之间不得出现整页或半页空白），确认内容及排版无误后打印，经课题负责人签字、课题组成员签名、所在单位负责人审核签字、加盖单位公章后彩色扫描为PDF文件，再上传到平台。",
 "二、《课题申报书》封面左上方框申报号系统自动生成，其他栏目申报人如实填写，不留空白。",
 "三、课题申报基本信息表按照如下要求准确清晰填写各栏目内容。",
 "1.课题名称。应准确、简明反映研究内容，最多不超过40个汉字（课题题目不得出现标点符号，不加副标题）；年度规划重大课题、重点课题与课题指南题目保持一致。",
 "2.关键词。按研究内容设立，一般不超过3个关键词，词与词之间空一格。",
 "3.课题类型及编码。根据自身研究需要在系统选择课题类型，课题类型包括年度规划重大课题、年度规划重点课题、年度规划一般课题、年度规划青年课题、XX专项重点课题、XX专项一般课题、委托课题等，所有课题编码由系统自动生成。",
 "4.课题负责人。系指真正承担课题研究和负责课题组织、指导的研究者，满足课题类型申报资格要求，不能承担实质性研究工作者不得申报。",
 "5.担任导师。系指课题负责人担任博士生导师或硕士生导师情况，请选项填写，限报1项。A.博士生导师  B.硕士生导师  C.未担任导师",
 "6.工作单位。系指课题负责人工作单位公章全称。",
 "7.行政职务。系指课题负责人担任具体领导职务或管理职务及职级。",
 "8.主要参加者与研究角色。系指真正参加本课题研究工作人员（不含课题负责人），主研人员不超过12人；研究角色填写“主研”。",
 "9.研究周期。咨政类课题研究一般1-3年，其他课题一般2-3年，以立项当年9月作为研究周期的起始时间，以此系统自动生成完成时间。",
 "10.预期最终成果。系指预期取得最终研究成果形式，请选项填写，最多选填5项，其中必须包含研究报告。A.研究报告  B.学术论文  C.学术著作  D.咨政报告  E.其他",
 "四、重庆市教育科学规划领导小组办公室",
 "咨询电话：63853100   传真：63853119   电子信箱：cqjyghb@163.com",
 "邮寄地址：重庆市渝中区桂花园路12号市教科院科研处  邮编400015",)
#let prior-note=("注：1.按相关立项课题级别从最高依序填写，一般不超过5项；",
 "2.“课题级别”填国家级、省部级、厅局级、区县级；",
 "3.批准单位填课题立项批准单位全称；",
 "4.完成情况填“结题”（含具体时间）或“在研”；",
 "5.须上传课题负责人的身份证、职称证或学位证、结题证书扫描件。",)
#let designs=("·研究选题：选题说明、意义价值、核心概念界定、国内外研究现状、研究理论基础、主要参考文献；",
 "·研究设计：研究目标、研究内容、研究重难点、研究创新点、研究方法、预期成果；",
 "·研究实施：研究思路、技术路线、实施计划等；（略写）",
 "·本课题设计论证与《课题论证活页》内容一致，限5000字内。",)
#let design-notes=("说明：1.选题说明包括选题依据、研究问题、研究视角等，限300字；",
 "2.国内外研究现状包括研究进展综述、研究不足述评、近5年市规划办已立项相关课题情况评述等。",)
#let feasible=("·研究基础：课题负责人主要学术经历，支撑本课题前期相关代表性研究课题、研究成果及核心观点等；",
 "·研究团队：课题组研究人员来源、学术及职称、专业等结构情况；",
 "·研究保障：课题承担单位支撑本课题研究的组织、制度、条件、经费等保障情况；（略写）",
 "·课题完成可行性分析与《课题论证活页》一致，限2000字内。",)
#let feasible-note="说明：课题负责人前期相关代表性研究课题与成果限报5项，研究课题、成果名称与形式（如论文、著作、咨询报告等）须与《课题论证活页》相同，活页中不能填写的课题负责人、成果作者、发表刊物或出版社名称、发表或出版时间、课题承担单位及所在区域等信息要在本表中加以注明。与本课题无关的成果不能作为前期成果填写，合作者注明作者排序。"
#let result-note="说明：预期研究成果的形式和数量应科学合理，确保成果质量和学术水准；课题负责人确定预期最终研究成果的形式、数量、级别等，一经立项原则上不得擅自变更，课题申报时承诺的预期最终研究成果作为课题评审重要参考和课题结题必备要件；《课题论证活页》预期最终研究成果内容（负责人信息隐匿）必须与本表内容一致。"
#let unit-note="说明：属于高校课题负责人所在单位可统一盖学校教育科研管理部门公章，属于高校参与协同单位可盖所在二级院系或部门公章，其他课题承担单位和协同到位一律盖所在法人单位公章。"
#let unit-pledge="本单位完全了解重庆市教育科学规划领导小组办公室有关管理规定，完全意识到本声明的法律后果由本单位承担；保证课题负责人之申报书所填写内容完全属实，无意识形态方面问题；课题负责人和参加者的政治素质和业务能力适合承担该课题研究工作；能够提供完成课题所需的时间、经费和条件，同意承担课题的管理职责和信誉保证。"
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let n=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if n {m(k)}else {""}
 let s(k)=slots.at(k,default:none)
 let ps(k)=if n {s(k)}else {none}
 let ok(x)=x not in (none,"",[])
 let people=if n {meta.authors.map(a=>a.name)}else {()}
 let lead=if ok(p("leader")){p("leader")}else {people.at(0,default:"")}
 let tx(q,x,f:zh-serif,b:false)=text(font:f,size:q,weight:if b{"bold"}else{"regular"},top-edge:q,bottom-edge:0pt,x)
 let ct(q,x,f:zh-serif,b:false)=align(center,tx(q,x,f:f,b:b))
 let br()=pagebreak(weak:true)
 let hd(x)=block(sticky:true,above:0pt,below:12pt,tx(16pt,x,f:zh-strong,b:true))
 let field(k,x)=grid(columns:(122pt,1fr),align:left+bottom,tx(18pt,k,f:zh-fangsong,b:true),
  block(width:100%,above:0pt,below:0pt,stroke:(bottom:.55pt),inset:(bottom:2pt),if ok(x){tx(18pt,x,f:zh-fangsong)}else {[]}))
 let c(x,k:1,h:17pt,a:center)=table.cell(colspan:k,align:a+horizon,grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if ok(x) {x}else {[]},box(width:0pt,height:h)))
 let pc(x)=x.map(z=>c(z.first(),k:z.last()))
 let tb(cols,..cells,ys:3.5pt)=table(columns:cols,stroke:.55pt,inset:(x:4pt,top:calc.max(0pt,2*ys - 6pt),bottom:6pt),..cells)
 let mat(k,w,fill,private:false)={
  let val=if private {p(k)}else {m(k)}
  let dat=if ok(val){val.split("\n").filter(e=>e!="").map(l=>{
   let e=l.split("｜")
   range(w).map(i=>if i==w - 1 {e.slice(calc.min(i,e.len())).join("｜")}else {e.at(i,default:"")})
  })}else {()}
  dat+range(calc.max(0,fill - dat.len())).map(i=>range(w).map(j=>""))
 }
 let pane(notes,x,ht)=block(width:100%,breakable:true,stroke:.55pt,inset:(x:5pt,y:8pt),above:0pt,below:0pt,{
   if notes.len() > 0 {block(sticky:true,above:0pt,below:9pt,{
     set text(font:zh-kai,size:12pt)
     set par(leading:7pt,spacing:7pt)
     for x in notes {par(x)}
   })}
   if ok(x) {x}
   context{
    let h0=if ok(x){measure(block(width:460pt,above:0pt,below:0pt,x)).height}else{0pt}
    if h0 < ht {v(ht - h0)}
   }
 })
 let notice(lines)=block(above:7pt,below:7pt,{
  set text(font:zh-kai,size:12pt,top-edge:12pt)
  set par(leading:8pt,spacing:8pt)
  for t in lines {par(t)}
 })
 set document(title:meta.title,author:people)
 set page(paper:"a4",margin:(left:45.1pt,right:38.85pt,top:53.85pt,bottom:59.55pt),header:none,footer:none)
 set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:7pt,spacing:7pt)
 v(15pt)
 grid(columns:(140pt,1fr),table(columns:(63pt,77pt),stroke:.55pt,inset:(x:4pt,y:4pt),c(tx(14pt,[申报号],b:true),h:19pt),c([],h:19pt)),[])
 v(56pt);ct(26pt,[重庆市教育科学规划课题],f:zh-strong,b:true)
 v(28pt);ct(36pt,[申#h(12pt)报#h(12pt)书],f:zh-strong,b:true)
 v(22pt);ct(22pt,text(fill:red,[（2026版）]),f:zh-strong,b:true)
 context{
  let r=calc.max(0pt,measure(block(width:243pt,tx(18pt,meta.title,f:zh-fangsong))).height - 18pt)
  v(calc.max(55pt,104pt - .65*r))
  pad(x:73pt,{
   for (i,t) in (([课 题 名 称],meta.title),([课 题 类 型],m("kind")),([课 题 编 码],p("code")),([课题负责人],lead),([承 担 单 位],p("school")),(text(fill:red,[协 同 单 位]),p("partner")),([填 表 日 期],p("form_date"))).enumerate(){
     field(..t);if i < 6 {v(calc.max(9pt,17pt - .10*r))}
   }
  })
  v(calc.max(19pt,33pt - .31*r))
  ct(22pt,[重庆市教育科学规划领导小组办公室研制],f:zh-strong,b:true)
 }
 br()
 set page(margin:(left:65.2pt,right:56.7pt,top:65.2pt,bottom:56.7pt))
 ct(22pt,[申报者承诺与授权],f:zh-strong,b:true);v(29pt)
 {
  set text(font:zh-fangsong,size:12pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6.5pt,spacing:6.5pt)
  for t in pledge {par(t)}
 }
 v(21pt)
 align(center,tx(12pt,[课题负责人（签字）：＿＿＿＿＿＿＿＿＿],f:zh-fangsong))
 v(10pt);align(center,tx(12pt,[年　月　日],f:zh-fangsong))
 br()
 ct(22pt,[填 表 说 明],f:zh-strong,b:true);v(11pt)
 {
  set text(font:zh-fangsong,size:12pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:7pt,spacing:7pt)
  for t in instructions {par(t)}
 }
 br()
 set page(footer:context {
  let i=here().page() - 3
  if i > 0{ct(12pt,[—#i—],f:zh-fangsong)}
 },footer-descent:3pt)
 hd([一、课题申报基本信息表])
 tb((1.12fr,1.15fr,.63fr,.80fr,.63fr,.90fr,.85fr,1.42fr),ys:2.65pt,
  ..pc((([课题名称],1),(meta.title,7),([关 键 词],1),(m("terms"),7),([课题类型],1),(m("kind"),3),([课题编码],1),(p("code"),3),
   ([负责人姓名],1),(lead,1),([性别],1),(p("gender"),1),([民族],1),(p("nation"),1),([出生日期],1),(p("birth"),1),
   ([行政职务],1),(p("position"),2),([专业技术职务],1),(p("rank"),1),([研究专长],1),(p("focus"),2),
   ([最后学历],1),(p("education"),2),([最后学位],1),(p("degree"),1),([担任导师],1),(p("mentor"),2),
   ([工作单位],1),(p("school"),3),([电子信箱],1),(p("email"),3),([通讯地址],1),(p("address"),5),([邮政编码],1),(p("postal"),1),
   ([联系电话],1),([单位：#p("office_phone")　手机：#p("phone")],3),([QQ 或微信],1),(p("chat"),3),([身份证号],1),(p("identity"),7))))
 let m0=if ok(p("members")){mat("members",7,12,private:true)}else{
   let t=people.slice(calc.min(1,people.len())).map(a=>(a,"","","","","",""))
   t+range(calc.max(0,12 - t.len())).map(i=>("","","","","","",""))
 }
 tb((.43fr,1fr,1.25fr,1.1fr,1fr,1fr,.7fr,1.27fr,.60fr),ys:2.65pt,
  table.header(c([]),..([姓名],[身份证号],[职务职称],[研究专长],[学历学位],[研究角色],[工作单位],[本人签名]).map(x=>c(x,h:22pt))),
  ..m0.slice(0,calc.min(12,m0.len())).enumerate().map(((i,r))=>(c(("主","要","参","加","者").at(i,default:""),h:9pt),..r.map(x=>c(x,h:9pt)),c([],h:9pt))).flatten())
 tb((1.20fr,1.6fr,.80fr,2fr),..pc((([预期最终成果],1),(m("outputs"),3),([研究周期],1),([#m("cycle") 年],1),([预期完成时间],1),(m("expected"),1))))
 br()
 hd([二、课题负责人和主研人员近五年主持与本课题相关的研究课题])
 let old=mat("prior_projects",6,5,private:true)
 tb((1.14fr,2.35fr,.93fr,1.07fr,1.31fr,1.18fr),
  table.header(..([课题主持人],[课 题 名 称],[课题级别],[课题立项#linebreak()批准时间],[课题立项#linebreak()批准单位],[完成情况]).map(x=>c(x,h:28pt))),
  ..old.slice(0,calc.min(5,old.len())).map(r=>r.map(x=>c(x,h:22pt))).flatten())
 notice(prior-note)
 hd([三、课题负责人相关材料粘贴处])
 tb((1fr,1fr),..(("身份证","id-attachment"),("结题证书","completion-attachment"),("职称证","rank-attachment"),("学位证","degree-attachment")).map(((lab,k))=>
   table.cell(align:left+top,block(width:100%,above:0pt,below:0pt,{
     tx(16pt,[#lab：],f:zh-fangsong)
     if ok(ps(k)){ps(k)}else {v(73pt)}
   }))))
 br()
 hd([四、课题设计论证])
 pane(designs,{
  if ok(s("abstract")){s("abstract")}
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){({render-bib((slots.at("bib_manual", default: none)));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
 },462pt)
 notice(design-notes)
 br()
 hd([五、课题完成可行性分析])
 pane(feasible,ps("feasibility"),438pt)
 notice((feasible-note,))
 br()
 hd([六、课题预期研究成果])
 let results=mat("results",5,5)
 tb((.57fr,1.08fr,2.2fr,1.04fr,1.11fr,1.12fr),
  c([预期最终研究成果（限5项以内，其中必含研究报告）],k:6,h:13pt),
  ..([序号],[完成时间],[成果名称],[成果形式],[成果等级],[负责人]).map(x=>c(x,h:13pt)),
  ..results.slice(0,calc.min(5,results.len())).enumerate().map(((i,r))=>(c(str(i+1),h:13pt),..r.enumerate().map(((j,x))=>c(if j==4 and not n {[]}else{x},h:13pt)))).flatten())
 notice((result-note,))
 hd([七、课题研究经费概算])
 tb((1.05fr,.55fr,2fr,1.25fr,2.2fr),
  ..([项目],[序号],[经费开支科目],[金额（元）],[说明]).map(x=>c(x,h:13pt)),
  table.cell(rowspan:3,align:center+horizon,[直接#linebreak()费用]),
  ..(("1",[业务费],"business","business_note"),("2",[劳务费],"labor","labor_note"),("3",[资料与设备费],"materials","materials_note")).map(((i,l,a,b0))=>(c(i,h:13pt),c(l,h:13pt),c(p(a),h:13pt),c(p(b0),h:13pt))).flatten(),
  c([间接费用（元）（≤40%总经费）],k:3,h:14pt),c(p("indirect"),h:14pt),c(p("indirect_note"),h:14pt),
  c([合计（元）],k:3,h:14pt),c(p("total"),h:14pt),c([],h:14pt))
 v(12pt)
 hd([八、课题承担单位意见])
 pane((),{
   tx(14pt,unit-pledge,f:zh-kai)
   if ok(ps("unit-opinion")){ps("unit-opinion")}
   v(12pt)
   block(width:100%,above:0pt,below:0pt,breakable:false,
     grid(columns:(1fr,1fr),align:center+horizon,
      [课题负责人所在单位#linebreak()（盖章）#linebreak()年　月　日],
      [课题研究协同单位#linebreak()（盖章）#linebreak()年　月　日]))
 },0pt)
 notice((unit-note,))
}
