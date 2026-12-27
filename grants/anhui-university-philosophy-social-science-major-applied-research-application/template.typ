#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let subjects=("马克思主义理论","中共党史党建学","纪检监察学","公安学","哲学","理论经济学","应用经济学","法学","政治学","社会学","民族学","教育学","心理学","体育学","中国语言文学","外国语言文学","新闻传播学","考古学","中国史","世界史","艺术学","管理科学与工程","工商管理学","农林经济管理","公共管理学","信息资源管理","国家安全学","设计学","区域国别学")
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
  show std.heading: set text(size:16pt)
 let named=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if named {m(k)}else{""}
 let s(k)=slots.at(k,default:none)
 let ps(k)=if named{s(k)}else{none}
 let have(x)=x not in (none,"",[])
 let authors=if named{meta.authors.map(a=>a.name)}else{()}
 let applicant=if have(p("applicant")){p("applicant")}else{authors.at(0,default:"")}
 let tx(x,q,f:zh-serif,b:false)=text(font:f,size:q,weight:if b{"bold"}else{"regular"},top-edge:q,bottom-edge:0pt,x)
 let ct(x,q,f:zh-serif,b:false)=align(center,tx(x,q,f:f,b:b))
 let h2(x)=block(sticky:true,above:0pt,below:8pt,tx(x,16pt,f:zh-strong))
 let br()=pagebreak(weak:true)
 let fiv=(1fr,)*5
 let c(x,n:1,row:1,h:19pt,a:center)=table.cell(colspan:n,rowspan:row,align:a+horizon,
   grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if have(x){tx(x,12pt)}else{[]},box(width:0pt,height:h)))
 let tb(cols,..cells)=table(columns:cols,stroke:.5pt,inset:(x:4pt,top:3pt,bottom:6pt),..cells)
 let line(x,n)={
   let z=x.split("｜")
   range(n).map(i=>if i==n - 1 {z.slice(calc.min(i,z.len())).join("｜")}else{z.at(i,default:"")})
 }
 let data(x,n)=x.split("\n").filter(z=>z!="").map(y=>line(y,n))
 let floor-rows(a,n,minimum)=a + range(calc.max(0,minimum - a.len())).map(_=>range(n).map(_=>""))
 let data-table(label,header,cols,rows,minimum,rowheight:21pt)={
   let a=floor-rows(rows,header.len(),minimum)
   if a.len()<=minimum{
     tb((55pt,)+cols,
       table.cell(rowspan:a.len()+1,align:center+horizon,tx(label,12pt)),
       ..header.map(x=>c(x,h:24pt)),
       ..a.map(r=>r.map(x=>c(x,h:rowheight))).flatten())
   }else{
     tb(cols,table.header(c(label,n:header.len(),h:23pt),..header.map(x=>c(x,h:24pt))),
       ..a.map(r=>r.map(x=>c(x,h:rowheight))).flatten())
   }
 }
 let field(k,x)=grid(columns:(102pt,1fr),align:left+bottom,tx(k,16pt,f:zh-strong),
  block(width:100%,above:0pt,below:0pt,stroke:(bottom:.55pt),inset:(bottom:2pt),tx(x,16pt)))
 let boxcheck(on,x)={
  box(width:9pt,height:9pt,baseline:1pt,stroke:.5pt,if on{align(center+horizon,tx([✓],8pt))}else{[]})
  h(3pt);x
 }
 let writing(x,min,prompt:none)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.5pt,inset:7pt,{
   if have(prompt){block(sticky:true,above:0pt,below:8pt,tx(prompt,12pt))}
   if have(x){x}
   context{
    let used=if have(x){measure(block(width:400pt,above:0pt,below:0pt,x)).height}else{0pt}
    if used < min {v(min - used)}
   }
 })
 let folio(centered:false)=context{
  let i=here().page()
  align(if centered{center}else if calc.rem(i,2)==0{left}else{right},tx([— #i —],14pt))
 }
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(x:76.55pt,y:102.05pt),header:none,footer:folio(),footer-descent:0pt)
 set text(font:zh-serif,size:16pt,lang:"zh",top-edge:16pt,bottom-edge:0pt)
 set par(leading:4pt,spacing:4pt,first-line-indent:(amount:32pt,all:true))
 tx([附件],16pt,f:zh-strong)
 v(76pt);ct([2026年度安徽省高校哲学社会科学重大应用],22pt,f:zh-strong)
 v(16pt);ct([课题研究项目申请书],22pt,f:zh-strong)
 context{
  let r=calc.max(0pt,measure(block(width:230pt,tx(meta.title,16pt))).height - 16pt)
  v(calc.max(42pt,107pt - .74*r))
  pad(x:44pt,{
   field([课 题 名 称：],meta.title);v(21pt)
   field([申 报 学 科：],m("subject"));v(21pt)
   field([申　请　人：],applicant);v(21pt)
   field([所 在 学 校：],[#p("school")　（盖章）]);v(21pt)
   field([申 请 日 期：],p("date"))
  })
  v(calc.max(29pt,79pt - .38*r))
  block(width:100%,above:0pt,below:0pt,breakable:false,{
   ct([中共安徽省委教育工委　安徽省教育厅制],16pt,f:zh-strong)
   v(12pt);ct([2026年8月],16pt)
  })
 }
 br()
 set page(margin:(left:61.5pt,right:72pt,y:72pt),footer:folio())
 v(90pt);h2([项目申请人承诺：])
 block(width:100%,above:0pt,below:0pt,tx([#h(24pt)我对本人填写的本表各项内容的真实性负责，无抄袭、剽窃、侵占、篡改行为，AI工具未参与核心观点、研究结论、关键数据、逻辑论证等创造性思维和决策性过程，无不当署名行为，无提供虚假信息行为，无涉及知识产权争议等学术不端行为。如获立项，我承诺以本表为有约束力的协议，遵守安徽省教育厅的有关规定，按计划认真开展研究工作，取得预期研究成果。安徽省教育厅有权使用本表所有数据和资料。],12pt))
 v(20pt);align(center,pad(left:80pt,tx([申请人（签章）：＿＿＿＿#linebreak()　　　　　　年　月　日],14pt)))
 v(26pt);ct([填　表　说　明],16pt,f:zh-strong);v(9pt)
 let instructions=(
  [1. 由申请人用中文（简体）填写。请使用宋体四号字填写、行间距20磅，段首首行缩进2字符。若表格空间不足，可适当统一调小字号，需保证表格内容完整。],
  [2. 封面“申报学科”范围：#(subjects.enumerate().map(((i,x))=>("（"+str(i+1)+"）"+x)).join("；"))。],
  [3. 课题组主要成员信息最多填写9人。],
  [4. 《申请书》须由课题申请人所在高校签署审核意见并加盖公章。],
  [5. 《申请书》填写内容应客观真实、简明扼要，突出重点和关键。],
  [6. 本表中近四年时间从2023年1月1日起算。],
  [7. 如有其他不清楚的情况，请与省教育厅思政处联系。],
 )
 for para in instructions {
  block(width:100%,above:0pt,below:6pt,tx([#h(24pt)#para],12pt))
 }
 br()
 h2([一、基本信息])
 tb((60pt,86pt,1fr,77pt,1fr),
  c([项目概况],row:5),c([课题名称]),c(meta.title,n:3),
  c([关键词]),c(m("key_terms"),n:3),
  c([项目申请人]),c(applicant,n:3),
  c([预期成果形式（多选）],h:38pt),c({
   boxcheck(m("out_articles")=="yes",[A 系列论文]);h(12pt)
   boxcheck(m("out_report")=="yes",[B 研究报告]);h(12pt)
   boxcheck(m("out_book")=="yes",[C 著作]);linebreak()
   boxcheck(have(m("out_other")),[D 其他　#m("out_other")　（请注明）])
  },n:3,h:38pt,a:left),
  c([申请资助金额]),c([#p("funding") 万元]),c([预期完成时间]),c(m("due")),
  c([项目申请人信息],row:5),c([姓　名]),c(applicant),c([出生年月]),c(p("birth")),
  c([高校具体工作单位]),c(p("department")),c([职称]),c(p("title_rank")),
  table.cell(colspan:4,align:left+horizon,inset:0pt,
    grid(columns:(86pt,1fr,45pt,1fr,77pt,1fr),align:center+horizon,stroke:(left:.5pt),inset:(x:3pt,top:5pt,bottom:6pt),
     ..([学历],p("education"),[学位],p("degree"),[研究专长],p("specialty")).map(x=>tx(x,12pt)))),
  table.cell(colspan:4,align:left+horizon,inset:0pt,
    grid(columns:(86pt,70pt,61pt,1fr),align:center+horizon,stroke:(left:.5pt),inset:(x:3pt,top:5pt,bottom:6pt),
     ..([手机号码],p("phone"),[电子邮箱],p("email")).map(x=>tx(x,12pt)))),
  c([通讯地址]),c(p("address"),n:3))
 data-table([申请人近四年来主要研究成果],([成果名称（与本申报项目相关）],[发表刊物／出版单位／采纳单位],[发表、出版、采纳时间],[成果影响力]),(1.16fr,1.3fr,1fr,.8fr),data(p("prior_outcomes"),4),5,rowheight:40pt)
 br()
 data-table([申请人近四年来主持课题情况],([项目名称（与本申报项目相关）],[项目来源],[立项年度],[批准经费（万元）],[是否完成]),(1.55fr,1fr,.64fr,.83fr,.7fr),data(p("prior_projects"),5),4,rowheight:27pt)
 v(6pt)
 let tm=data(p("team"),5)
 let members=if tm.len()>0{tm.slice(0,calc.min(9,tm.len()))}else{
  let rest=authors.filter(a=>a!=applicant)
  rest.slice(0,calc.min(9,rest.len())).map(x=>(x,"","","",""))
 }
 data-table([项目组成员信息],([姓名],[职称],[研究专长],[工作单位],[分工情况]),fiv,members,9)
 v(7pt)
 let ou=p("team_outcomes").split("\n").filter(l=>l!="")
 writing({
   for x in ou.slice(0,calc.min(10,ou.len())) {block(above:0pt,below:3pt,tx(x,12pt))}
 },92pt,prompt:[以上成员近四年来与本课题有关的主要研究成果，注明刊物的年、期／出版社、出版日期／采纳单位、采纳时间，限填10项：])
 br()
 set page(margin:(x:90pt,y:72pt))
 h2([二、课题设计论证（详细填写，可以附页，5000字左右）])
 writing({
   if have(s("body")){s("body")}
   if (slots.bibliography not in (none,[])) {render-bib((slots.at("bib_manual", default: none)));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
 },255pt,prompt:[1. 本课题研究所涉及的研究背景、研究现状分析。])
 writing(s("outline"),338pt,prompt:[2. 本课题的研究大纲和基本内容，分析阐述主要思想或主要观点，研究重点、难点和预期对策建议创新点。])
 br()
 writing(s("method"),278pt,prompt:[3. 本课题研究的具体方法以及研究的阶段性计划。])
 writing(s("results"),338pt,prompt:[4. 本课题的中期成果、最终研究成果，研究成果的预计去向。])
 br()
 h2([三、完成课题的条件和保证])
 writing(ps("conditions"),307pt,prompt:[课题申请人和主要成员的前期相关研究成果及社会反响，所在高校、团队的研究工作基础、项目组织及保障能力等。])
 v(12pt);h2([四、经费预算])
 tb((54pt,89pt,1fr,90pt),
   ..([序号],[开支科目],[开支明细],[金额（万元）]).map(x=>c(x,h:24pt)),
   ..(("1",[业务费],"business"),("2",[劳务费],"labor"),("3",[设备费],"equipment")).map(((i,k,x))=>{
    let r=line(p(x),2);(c(i),c(k),c(r.first(),a:left),c(r.last()))
   }).flatten(),
   c([合　计],n:3),c(p("total")))
 tb((144pt,82pt,1fr),c([经费管理单位及开户银行、账号、地址],row:3,h:28pt),
   c([账号]),c(p("account")),c([开户行]),c(p("bank")),c([户　名]),c(p("account_name")))
 br()
 h2([五、申请人所在高校党委意见])
 block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.5pt,inset:7pt,{
  block(sticky:true,above:0pt,below:8pt,tx([申请书所填写的内容是否属实；本课题负责人、参加者的政治业务素质是否适合承担课题的研究工作；本校能否提供完成本课题所需的时间和条件；能否给予相应的配套经费；是否同意承担本课题的管理任务和信誉保证。],12pt))
  if have(ps("party-opinion")){ps("party-opinion")}
  context {
   let x=ps("party-opinion")
   let used=if have(x){measure(block(width:400pt,above:0pt,below:0pt,x)).height}else{0pt}
   if used < 445pt {v(445pt - used)}
  }
  block(width:100%,above:0pt,below:0pt,breakable:false,{
   align(right,tx([公　章：　　　　　　　　],14pt))
   v(15pt);align(right,tx([高校负责人签名：　　　　　　　　],14pt))
   v(11pt);align(right,tx([年　月　日],14pt))
  })
 })
}
