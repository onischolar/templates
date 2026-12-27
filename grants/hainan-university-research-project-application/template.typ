#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let named=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if named {m(k)}else {""}
 let s(k)=slots.at(k,default:none)
 let ps(k)=if named {s(k)}else {none}
 let yes(x)=x not in (none,"",[])
 let names=if named {meta.authors.map(a=>a.name)}else {()}
 let lead=if yes(p("lead")){p("lead")}else {names.at(0,default:"")}
 let tx(n,x,f:zh-serif,b:false)=text(size:n,font:f,weight:if b {"bold"}else {"regular"},top-edge:n,bottom-edge:0pt,x)
 let ct(n,x,f:zh-serif,b:false)=align(center,tx(n,x,f:f,b:b))
 let hd(x)=block(sticky:true,above:0pt,below:12pt,tx(14pt,x,f:zh-strong))
 let b()=pagebreak(weak:true)
 let box0(text0,marked:false)=box(width:10pt,height:10pt,baseline:12%,stroke:.55pt,align(center+horizon,if marked {tx(7pt,text0)}))
 let cattext={
  let ks=("重点项目","一般项目","自筹项目")
  ks.map(k=>[#k#box0([√],marked:m("category_kind")==k)]).join([　])
 }
 let kr(k,w,blankcount,priv:false)={
   let x=if priv{p(k)}else {m(k)}
   let t=if yes(x){x.split("\n").filter(l=>l!="").map(l=>{
    let v=l.split("｜")
    range(w).map(j=>if j==w - 1 {v.slice(calc.min(j,v.len())).join("｜")}else {v.at(j,default:"")})
   })}else {()}
   t+range(calc.max(0,blankcount - t.len())).map(i=>range(w).map(j=>""))
 }
 let cell(x,k:1,h:18pt,a:center)=table.cell(colspan:k,align:a+horizon,
  grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if yes(x){x}else {[]},box(width:0pt,height:h)))
 let pairs(a)=a.map(z=>cell(z.first(),k:z.last()))
 let table0(cols,..data,ys:4pt)=table(columns:cols,stroke:.55pt,inset:(x:4pt,top:ys,bottom:6pt),..data)
 let field(label,x)=grid(columns:(114pt,1fr),align:left+bottom,tx(15pt,label,b:true),
   block(width:100%,above:0pt,below:0pt,stroke:(bottom:.65pt),inset:(bottom:2pt),if yes(x){tx(15pt,x)}else {[]}))
 let frame(label,x,min:0pt,seal:false,border:true)=block(width:100%,above:0pt,below:0pt,breakable:true,stroke:if border {.55pt}else {none},inset:(x:6pt,y:8pt),{
  if yes(label){block(sticky:true,above:0pt,below:7pt,tx(12pt,label))}
  if yes(x){x}
  context{let h0=if yes(x){measure(block(width:436pt,above:0pt,below:0pt,x)).height}else {0pt}
   if h0 < min {v(min - h0)}
  }
  if seal {block(width:100%,breakable:false,above:9pt,below:0pt,align(right,[#tx(12pt,[(公　章)],f:zh-fangsong)#linebreak()#v(11pt)年　月　日]))}
 })
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(top:90.7pt,bottom:72pt,left:73.7pt,right:70.85pt),header:none,footer:none)
 set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:9pt,spacing:9pt,first-line-indent:0pt)
 v(79pt)
 ct(26pt,[海南省高等学校科学研究项目申请书],b:true)
 context{
  let wrap=calc.max(0pt,measure(block(width:239pt,tx(15pt,meta.title))).height - 15pt)
  v(calc.max(48pt,104pt - .65*wrap))
  pad(left:40pt,right:24pt,{
   for (i,t) in (([项 目 名 称],meta.title),([申　请　者],lead),([学 科 门 类],m("discipline")),([项 目 类 别],cattext),([联 系 电 话],p("phone")),([电 子 邮 箱],p("email")),([所 在 学 校],p("school")),([申 请 日 期],if yes(p("date")) {p("date")}else {[年　　月　　日]})).enumerate(){
    field(..t);if i < 7 {v(calc.max(13pt,17pt - .08*wrap))}
   }
  })
  v(calc.max(35pt,72pt - .5*wrap));ct(16pt,[海南省教育厅制],f:zh-strong)
  v(9pt);ct(16pt,[2024 年 11 月],f:zh-strong)
 }
 b()
 set page(margin:(top:72pt,bottom:72pt,left:73.7pt,right:70.85pt),header:none,footer:none)
 hd([一、项目基本信息])
 table0((.65fr,1.05fr,1.1fr,.80fr,.66fr,.71fr,.87fr,.87fr,1.05fr),ys:2.4pt,
  table.cell(rowspan:2,align:center+horizon,[项#linebreak()目]),
  cell([名　称]), cell(meta.title,k:7,a:left),
  ..pairs((([申请金额],1),([#m("budget") 万元],3),([起止年月],1),(if yes(m("period")){m("period")}else {[年　月 至　年　月]},3))),
  table.cell(rowspan:8,align:center+horizon,[项目#linebreak()负责#linebreak()人]),
  ..pairs((([姓 名],1),(lead,1),([性别],1),(p("gender"),1),([年龄],1),(p("age"),1),([职称],1),(p("rank"),1))),
  ..pairs((([最后学历],2),(p("education"),2),([最后学位],2),(p("degree"),2))),
  table.cell(rowspan:6,align:center+horizon,[科学研究工作简历（限5项）]),
  ..pairs((([时　间],2),([项 目 名 称],3),([获奖情况],2))),
  ..kr("history",3,5,priv:true).slice(0,5).map(r=>(cell(r.at(0),k:2,h:11pt),cell(r.at(1),k:3,h:11pt),cell(r.at(2),k:2,h:11pt))).flatten())
 let counters=kr("group_counts",7,0,priv:true).at(0,default:("","","","","","",""))
 let old=kr("members",7,7,priv:true)
 let group=if yes(p("members")){old}else {
   let t=names.slice(calc.min(1,names.len())).map(i=>(i,"","","","","",""))
   t+range(calc.max(0,7 - t.len())).map(i=>("","","","","","",""))
 }
 table0((.72fr,.83fr,.67fr,.73fr,1.12fr,1.75fr,1.55fr,.70fr),ys:2.4pt,
   cell([]),..([总人数],[高级],[中级],[初级],[博士],[硕士],[学士]).map(x=>cell(x,h:12pt)),
   cell([]),..counters.map(x=>cell(x,h:12pt)),
   table.header(cell([主要成员],h:18pt),..([姓名],[年龄],[职称],[专业],[所在单位],[项目中的分工],[签字]).map(x=>cell(x,h:18pt))),
   ..group.slice(0,calc.min(group.len(),7)).enumerate().map(((i,r))=>(cell(if i==0 {[（不超过7人）]},h:14pt),..r.slice(0,6).map(x=>cell(x,h:14pt)),cell([],h:14pt))).flatten())
 let ab=s("abstract")
 table0((49pt,47pt,1fr),cell([主要研究内容]),cell([摘要#linebreak()（限300字）]),cell({if yes(ab){ab}},a:left,h:48pt))
 v(5pt);tx(10.5pt,[注：学科名称按照《中华人民共和国学科分类与代码国家标准》GB/T 13745-2009 填写到二级学科。])
 b()
 hd([二、立项依据])
 block(width:100%,breakable:true,stroke:.55pt,above:0pt,below:0pt,{
 frame([1. 项目的研究意义],slots.body,min:180pt,border:false)
 frame([2. 国内外研究现状分析],s("status-review"),min:161pt,border:false)
 frame([3. 主要参考文献及出处],{
   if yes(s("references")){s("references")}
   if slots.bibliography not in (none,[],[ ]) {{slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}}
 },min:177pt,border:false)
 })
 v(5pt);tx(10.5pt,[注：不够可加页，下同。])
 b()
 hd([三、研究方案])
 block(width:100%,breakable:true,stroke:.55pt,above:0pt,below:0pt,{
 frame([1. 研究目标、研究内容及拟解决的关键问题],s("targets"),min:298pt,border:false)
 frame([2. 拟采取的研究方法、实验方案及可行性分析（包括有关方法、技术路线、实验手段、关键技术等说明）],s("approach"),min:257pt,border:false)
 })
 b()
 block(width:100%,breakable:true,stroke:.55pt,above:0pt,below:0pt,{
 frame([3. 本项目的创新之处],s("innovation"),min:267pt,border:false)
 frame([4. 研究工作安排及预测进展],s("schedule"),min:187pt,border:false)
 frame([5. 预期研究成果（表述形式为：专利若干项、应用转化若干项、成果鉴定若干项、专著、译著或教材若干部、论文若干篇，其中 SCI、EI、ISTP 收录若干篇、研究报告若干篇等）],s("outcomes"),min:78pt,border:false)
 })
 b()
 hd([四、研究基础])
 frame([与本项目有关的研究工作积累和已取得的研究工作成绩及目前承担项目的情况（项目负责人和其他成员情况分开填写并且项目、成果及奖励等须注明承担或完成人姓名等相关信息）],ps("foundation"),min:545pt)
 b()
 hd([五、经费预算])
 let direct=kr("direct",3,3,priv:true)
 let indirect=kr("indirect",3,2,priv:true)
 table0((1fr,1fr,1.55fr),
  table.header(cell([经费科目],h:28pt),cell([金额（万元）],h:28pt),cell([说明],h:28pt)),
  cell([合　计],h:28pt),cell(p("total"),h:28pt),cell(p("budget_explanation"),h:28pt),
  cell([直接经费小计],h:28pt),cell(p("direct_total"),h:28pt),cell([],h:28pt),
  ..direct.enumerate().map(((i,r))=>(cell([#(i + 1).　#r.at(0)],h:28pt,a:left),cell(r.at(1),h:28pt),cell(r.at(2),h:28pt))).flatten(),
  cell([……],h:28pt),cell([],h:28pt),cell([],h:28pt),
  cell([间接经费小计],h:28pt),cell(p("indirect_total"),h:28pt),cell([],h:28pt),
  ..indirect.enumerate().map(((i,r))=>(cell([#(i + 1).　#r.at(0)],h:28pt,a:left),cell(r.at(1),h:28pt),cell(r.at(2),h:28pt))).flatten(),
 table.cell(colspan:3,stroke:none,breakable:false,tx(10.5pt,[注：经费科目主要包括直接经费和间接经费，其中直接经费主要包括设备费、材料费、测试化验加工费、会议／差旅／国际合作与交流费、出版／文献／信息传播／知识产权事务费、劳务费、专家咨询费和其他支出等；间接经费不超过直接经费扣除设备购置费后的 20%。])))
 if direct.len()+indirect.len()<=8 {b()}else{v(17pt)}
 hd([六、合作单位意见]);frame(none,ps("partner-review"),min:141pt,seal:true)
 v(18pt);hd([七、学校意见]);frame(none,ps("school-review"),min:141pt,seal:true)
}
