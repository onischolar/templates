#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let lead=authors.at(0,default:(:))
 let members=authors.slice(calc.min(authors.len(),1))
 let n(x)=x.at("name",default:"")
 let u(x)=x.at("affiliation_list",default:()).map(a=>a.name).join("；")
 let raw(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
 let g(k)=if blind{""}else{raw(k)}
 let row(x)=x.replace("｜","|").split("|")
 let staff=g("team").replace("；",";").split(";").map(row)
 let prof=row(g("profile"))
 let get(x,i)=x.at(i,default:"")
 let s(k)=slots.at(k,default:[])
 let safe(x,w)=context{
  let z=if x==none{""}else{str(x)}
  for m in z.matches(regex("[!-~]+|[^!-~]+")){
   let v=m.text
   if v.match(regex("^[!-~]+$"))==none or measure(text(v)).width<=w {text(v)}
   else {let t="";for c in v.clusters(){if t!="" and measure(text(t+c)).width>w{text(t);linebreak();t=c}else{t+=c}};text(t)}
  }
 }
 let fill(x)=if x==""{box(width:273pt,height:.5pt,fill:black)}else{block(width:273pt,above:0pt,below:0pt,stroke:(bottom:.5pt),safe(x,265pt))}
 let labelrow(k,x)=grid(columns:(116pt,1fr),align:horizon,k,fill(x))
 let dept=if g("unit")==""{u(lead)}else{g("unit")}
 let cover(q)={
  text(font:zh-sans,size:16pt)[附件1]
  v(51pt*q)
  {
   set text(font:zh-serif,size:20pt,weight:"bold")
   align(center,[教育部中外人文交流中心与文化旅游行业中外人文])
   v(13pt*q)
   align(center,[交流研究院“区域国别与文化旅游中外人文交流”])
   v(13pt*q)
   align(center,[专项研究课题立项申请书])
   v(11pt*q)
   align(center,[（2027年度）])
  }
  v(65pt*q)
  pad(left:32pt,{
   set text(font:zh-fangsong,size:16pt)
   for (k,x) in (([课 题 名 称],meta.title),([选 题 序 号],raw("topic")),([课题申请人],n(lead)),([申 报 单 位],dept),([填 表 日 期],g("date"))){
    labelrow(k,x);v(29pt*q)
   }
  })
  v(58pt*q)
  align(center,text(font:zh-fangsong,size:16pt)[文化旅游行业中外人文交流研究院制])
  v(13pt*q)
  align(center,text(font:zh-fangsong,size:16pt)[2026年11月])
 }
 set document(title:meta.title,author:authors.map(n))
 set page(paper:"a4",margin:(x:72.3pt,top:99.25pt,bottom:82.2pt),footer-descent:21pt,footer:context align(right,text(font:latin-serif,size:9pt,counter(page).display("1"))))
 set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
 set par(leading:9pt,spacing:9pt)
 context {
  let fit(l:0.0,r:1.0,n:8)={let q=(l+r)/2;if n==0{l}else if measure(block(width:450pt,cover(q))).height < 649pt{fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 let hd(x)=block(sticky:true,above:13pt,below:7pt,text(font:zh-sans,size:15pt,weight:"bold",x))
 v(65pt)
 align(center,text(font:zh-sans,size:16pt,weight:"bold")[申请人的承诺])
 v(24pt)
 {
  set text(font:zh-sans,size:14pt)
  set par(first-line-indent:(amount:2em,all:true),leading:15.7pt,spacing:15.7pt,justify:true)
  par([我保证如实填写本表各项内容。如果获准立项，我承诺以本表为有约束力的协议，遵守教育部文化旅游行业中外人文交流研究院的有关规定和要求。恪守学术道德，维护学术尊严，认真开展研究工作，按时完成研究任务。])
 }
 v(92pt)
 pad(right:53pt,align(right,text(font:zh-sans,size:14pt)[申请人（签字）：　　　]))
 v(18pt)
 pad(right:65pt,align(right,text(font:zh-sans,size:14pt)[2026年　　月　　日]))
 pagebreak(weak:true)
 align(center,text(font:zh-sans,size:16pt,weight:"bold")[填 表 说 明])
 v(18pt)
 {
  set text(size:12pt)
  set par(first-line-indent:(amount:32pt,all:true),leading:17.7pt,spacing:17.7pt,justify:true)
  for line in ([1.本表请使用计算机如实准确填写各项内容，外来语要同时用原文和中文表述。],[2.本表报送一式三份，请用A4复印纸双面打印（封面单面打印），于左侧装订成册。],[3.同一申请人同时主持或参与不超过两项课题。申请人签章处不得用打印字和印刷体代替。],[4.课题名称应准确、简明反映研究内容，最多不超过40个汉字（包括标点符号）。],[5.课题参加人员不超过10人，含课题申请人；课题参加人员必须真正参加本课题的研究工作。],[6.预期成果指最终研究成果形式，主要有论文、研究报告、专著、译著、教材等。],[7.本表须经课题申请人所在单位审核，签署明确意见，承担信誉保证和管理职责并加盖公章后方可上报。]){par(line)}
 }
 pagebreak(weak:true)
 hd([一、课题基本信息数据表])
 let f(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let span(w,x)=table.cell(colspan:w,x)
 let tc(x)=table.cell(breakable:false,{set par(leading:4pt,spacing:4pt);x})
 table(columns:(68pt,73pt,42pt,55pt,55pt,56pt,54pt,1fr),stroke:.5pt,align:center+horizon,inset:4pt,
   f(25pt,[课题名称]),span(7,safe(meta.title,370pt)),
   f(25pt,[课题类别]),span(3,[一般课题]),[经费来源],span(3,[自筹]),
   f(27pt,[申请人姓名]),safe(n(lead),64pt),[性别],safe(get(prof,0),47pt),[出生年月],safe(get(prof,1),47pt),[专业领域],safe(get(prof,2),39pt),
   f(26pt,[职称]),span(2,safe(get(prof,3),105pt)),[最后学位],safe(get(prof,4),47pt),[最后学历],span(2,safe(get(prof,5),93pt)),
   f(26pt,[所在单位]),span(3,safe(dept,159pt)),[E-mail],span(3,safe(g("mail"),148pt)),
   f(26pt,[联系电话]),span(3,safe(g("phone"),159pt)),[预计完成时间],span(3,if g("expected_date")==""{[年　 月]}else{safe(g("expected_date"),148pt)}))
 let title=[课题参加人员（不含课题申请人；不超过9人）]
 let heads=([姓 名],[出生年月],[职称],[学历/学位],[研究专长],[职责],[工作单位])
 let staffcell(i)={
   let a=members.at(i,default:(:))
   let d=staff.at(i,default:())
   (tc(f(25pt,safe(n(a),47pt))),tc(safe(get(d,0),46pt)),tc(safe(get(d,1),40pt)),tc(safe(get(d,2),48pt)),tc(safe(get(d,3),49pt)),tc(safe(get(d,4),49pt)),tc(safe(u(a),68pt)))
 }
 let body=if members.len()<=9{
   let count=if members.len()==0{9}else{members.len()}
   let zz=(table.cell(rowspan:count+1,title),..heads)
   for i in range(count){zz+=staffcell(i)}
   zz
 }else{
   (table.header(tc(title),..heads),)+members.enumerate().map(((i,a))=>([],)+staffcell(i)).flatten()
 }
 table(columns:(43pt,55pt,54pt,48pt,56pt,57pt,57pt,1fr),stroke:.5pt,align:center+horizon,inset:4pt,..body)
 let frame(x)=block(width:100%,inset:6pt,stroke:.5pt,above:0pt,below:0pt,breakable:true,x)
 let room(h,x)=context {let y=measure(block(width:438pt,x)).height;x;if y < h{v(h - y)}}
 pagebreak(weak:true)
 table(columns:(45pt,1fr),align:(center+horizon,left+top),stroke:.5pt,inset:5pt,
    [课题摘要（简介）限500字以内],if s("abstract")==[]{f(635pt,[])}else{room(635pt,s("abstract"))})
 pagebreak(weak:true)
 hd([二、课题设计论证])
 frame({
   set text(size:12pt)
   set par(leading:11.7pt,spacing:11.7pt)
   block(sticky:true,below:8pt,[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。本表内容与《论证活页》内容一致。(限4000字以内)])
   let items=(
    ([1.选题依据：国内外相关研究的学术史梳理、研究动态及评价；本项目的学术价值和应用价值等。],"body"),
    ([2.研究内容：本课题的研究对象、主要目标、总体框架、重点难点等。],"content"),
    ([3.思路方法：本课题研究的基本思路、研究方法、可行性等。],"method"),
    ([4.创新之处：在学术思想、学术观点、研究方法等方面的特色和创新。],"innovation"),
    ([5.预期成果：成果形式、使用去向及预期社会效益等。],"expected"),
   )
   room(530pt,{
    for (title,k) in items {block(sticky:true,above:5pt,below:3pt,title);s(k)}
    block(sticky:true,above:5pt,[6.参考文献：开展本课题研究的主要中外参考文献。])
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
   })
 })
 pagebreak(weak:true)
 hd([三、课题研究计划和进度])
 frame(room(198pt,s("schedule")))
 hd([四、研究基础和条件保障])
 frame(room(219pt,{
   [本表参照以下提纲撰写，要求填写内容真实准确。(限1000字以内。)]
   v(6pt)
   [1.学术简历：课题申请人的主要学术简历、学术兼职，在相关研究领域的学术积累和贡献等；]
   if not blind{s("cv")}
   v(5pt)
   [2.研究基础：课题申请人和参加人员的前期相关研究成果或开展研究所具备的专业背景和研究能力。]
   if not blind{s("foundation")}
   v(5pt)
   [3.条件保障：完成本课题研究的时间保证、资料设备等科研条件。]
   s("conditions")
 }))
 block(above:8pt,[说明：前期相关研究成果中的成果名称、形式（如论文、研究报告等）须与《论证活页》相同，《论证活页》中不能填写的成果作者、发表刊物或出版社名称、发表或出版时间等信息要在本表中加以注明。与本课题无关的成果不能作为前期成果填写；合作者注明作者排序。课题申请人和参加者的成果要分开填写。课题申请人的成果不列入参考文献。])
 pagebreak(weak:true)
 let sign(x)=block(width:100%,breakable:false,align(right,stack(dir:ttb,spacing:8pt,x,[年　　月　　日])))
 hd([四、高级职称专家推荐意见])
 frame({[(课题申请人具备中级及以上职称或博士学位的不用填写)];v(82pt);sign([推荐人签名：])})
 frame({v(70pt);sign([推荐人签名：])})
 hd([五、课题申请人所在单位意见])
 frame({[所在单位意见（对申请书的真实性；申请人和参加者的政治业务素质能否承担本课题；是否提供完成本课题所需的时间、经费和条件；是否同意承担本项目的管理任务和信誉保证等具体意见）];v(116pt);sign([公　　章])})
}
