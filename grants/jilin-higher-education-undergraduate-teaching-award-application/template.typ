#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if named {m(k)}else{""}
 let s(k)=slots.at(k,default:none)
 let has(x)=x not in (none,"",[])
 let author=if named {meta.authors.map(a=>a.name)}else{()}
 let tx(x,q,f:zh-fangsong,b:false)=text(font:f,size:q,weight:if b{"bold"}else{"regular"},top-edge:q,bottom-edge:0pt,x)
 let ct(x,q,f:zh-fangsong,b:false)=align(center,tx(x,q,f:f,b:b))
 let hd(x)=block(sticky:true,above:0pt,below:9pt,tx(x,16pt,f:zh-strong))
 let br()=pagebreak(weak:true)
 let blank(n)=range(n).map(_=>"")
 let parts(x,n)={
   let a=x.split("｜")
   range(n).map(i=>if i==n - 1 {a.slice(calc.min(i,a.len())).join("｜")}else{a.at(i,default:"")})
 }
 let list-of(x,n)=x.split("\n").filter(l=>l!="").map(l=>parts(l,n))
 let val-or(x,fallback)=if has(x){x}else{fallback}
 let person-source=list-of(p("persons"),14)
 let unit-source=list-of(p("units"),9)
 let person-names=if person-source.len()>0{person-source.map(r=>r.first()).filter(x=>x!="")}else{author}
 let printed-people=val-or(p("author_names"),person-names.join("，"))
 let printed-units=val-or(p("organizations"),unit-source.map(r=>r.first()).filter(x=>x!="").join("，"))
 let persons=if person-source.len() > 0 {person-source}else{
   if author.len()>0 {author.map(x=>(x,)+blank(13))}else{(blank(14),)}
 }
 let units=if unit-source.len() > 0 {unit-source}else{(blank(9),)}
 let c(x,n:1,h:22pt,a:center,bottom:0pt)=table.cell(colspan:n,align:a+horizon,
   grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if has(x){pad(bottom:bottom,tx(x,12pt))}else{[]},box(width:0pt,height:h)))
 let tb(cols,..x)=table(columns:cols,stroke:.55pt,inset:(x:4pt,y:1pt),..x)
 let foot= context {
   let i=here().page()
   align(if calc.rem(i,2)==1{right}else{left},tx([— #i —],14pt,f:latin-serif))
 }
 let field(k,x)=grid(columns:(auto,1fr),column-gutter:5pt,align:left+bottom,tx(k,16pt),block(width:100%,above:0pt,below:0pt,stroke:(bottom:.55pt),inset:(bottom:2pt),tx(x,16pt)))
 let marginbox(prompt,x,minimum)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.55pt,inset:7pt,{
   if has(prompt){
     block(sticky:true,above:0pt,below:8pt,tx(prompt,12pt))
   }
   if has(x){x}
   context {
    let h=if has(x){measure(block(width:432pt,above:0pt,below:0pt,x)).height}else{0pt}
    if h < minimum {v(minimum - h)}
   }
 })
 let labelbox(label,x,minimum,sign:none,notice:none)=table(columns:(50pt,1fr),stroke:.55pt,inset:7pt,
  table.cell(align:center+horizon,tx(label,12pt)),
  table.cell(align:left+top,breakable:true,{
   let payload={
     if has(notice){block(above:0pt,below:9pt,tx(notice,12pt))}
     if has(x){tx(x,16pt)}
   }
   let signpart=if has(sign){
    block(breakable:false,above:0pt,below:0pt,
     align(right,block(width:287pt,above:0pt,below:0pt,{
      tx(sign,12pt);v(12pt);align(right,tx([年　　月　　日],12pt))
     })))
   }else{[]}
   payload
   context{
    let used=measure(block(width:383pt,above:0pt,below:0pt,payload)).height+measure(block(width:383pt,above:0pt,below:0pt,signpart)).height
    if used < minimum - 15pt {v(minimum - 15pt - used)}
   }
   signpart
  }))
 let people-table(r,i)=tb((95pt,166pt,60pt,1fr),
    c(if i==0{[主持人姓名]}else{[第（#(i+1)）完成人姓名]}),c(r.at(0)),c([性　别]),c(r.at(1)),
    c([出生年月]),c(r.at(2)),c([最后学历]),c(r.at(3)),
    c([专业技术职称],h:29pt),c(r.at(4),h:29pt),c([现任党政职务],h:29pt,bottom:5pt),c(r.at(5),h:29pt),
    c([现从事工作及专长],h:29pt,bottom:5pt),c(r.at(6),n:3,h:29pt),
    c([工作单位]),c(r.at(7),n:3),
    c([联系电话]),c(r.at(8)),c([移动电话]),c(r.at(9)),
    c([电子信箱]),c(r.at(10),n:3),
    c([通讯地址]),c(r.at(11),n:3),
    c([何时何地受何种省部级及以上奖励],h:38pt,bottom:5pt),c(r.at(12),n:3,h:38pt))
 let org-table(r,i)=tb((95pt,155pt,71pt,1fr),
    c(if i==0{[主持单位名称]}else{[第（#(i+1)）完成单位名称]}),c(r.at(0)),c([主管部门]),c(r.at(1)),
    c([联 系 人]),c(r.at(2)),c([联系电话]),c(r.at(3)),
    c([传　真]),c(r.at(4)),c([邮政编码]),c(r.at(5)),
    c([通讯地址]),c(r.at(6),n:3),
    c([电子信箱]),c(r.at(7),n:3))
 set document(title:meta.title,author:author)
 set page(paper:"a4",margin:(x:74pt,y:86pt),header:none,footer:foot,footer-descent:12pt)
 set text(font:zh-fangsong,size:16pt,lang:"zh",top-edge:16pt,bottom-edge:0pt)
 show heading: set text(size:14pt)
 set par(leading:12.7pt,spacing:12.7pt)
 tx([附件4-1],16pt,f:zh-strong)
 v(8pt)
 align(right,grid(columns:(90pt,99pt),align:(right+bottom,center+horizon),tx([成果代码：],16pt),
  table(columns:(1fr,)*6,inset:(x:1pt,top:0pt,bottom:5pt),stroke:.5pt,
    ..("a","b","c","d","e","f").map(t=>c(tx(t,10pt,f:latin-serif),h:12pt)),
    ..range(6).map(i=>c(if i < 2 {m("discipline").clusters().at(i,default:"")}else if i==2{m("kind")}else{""},h:15pt)))))
 v(38pt)
 ct([2026年吉林省高等教育（本科）教学成果奖],22pt,f:zh-serif,b:true)
 v(4pt);ct([申报书],22pt,f:zh-serif,b:true)
 context {
  let r=(meta.title,printed-people,printed-units,p("recommend_by")).map(x=>calc.max(0pt,measure(block(width:211pt,tx(x,16pt))).height - 16pt)).sum()
  v(calc.max(30pt,54pt - .58*r))
  pad(x:36pt,{
    field([成果名称：],meta.title);v(15pt)
    field([成果主要完成人：],printed-people);v(15pt)
    field([成果主要完成单位：],printed-units);v(15pt)
    field([推荐单位：],p("recommend_by"))
  })
  v(calc.max(35pt,105pt - .48*r))
  block(width:100%,above:0pt,below:0pt,breakable:false,{
   ct([吉林省教育厅制],16pt)
   v(9pt);ct(if has(p("date")){p("date")}else{[2026年　月　日]},16pt)
  })
 }
 br()
 ct([填表说明],16pt,f:zh-strong);v(16pt)
 let paragraphs=(
  [1. 成果名称：字数（含符号）不超过35个。],
  [2. 成果主要完成人：按贡献大小从左到右顺序填写，请使用逗号“，”隔开。],
  [3. 成果主要完成单位：单位规范名称，按贡献大小从左到右填写，请使用逗号“，”隔开。],
  [4. 成果代码：组成形式为：a、b、c、d、e、f，其中：],
  [a、b：成果所属科类代码：哲学—01，经济学—02，法学—03，教育学—04，文学—05，历史学—06，理学—07，工学—08，农学—09，医学—10，军事学—11，管理学—12，艺术学—13，交叉学科—14，其他—15。],
  [\*科类代码（规范）与教育部颁布的《研究生教育学科专业目录（2022年）》的学科代码（规范）一致。填写科类代码一般应按成果所属学科归类。],
  [c：成果类别代码，其中人才培养模式改革填1，学科专业建设填2，课程建设填3，教学方式方法改革填4，实践教学改革填5，教学管理与质量保障体系建设填6，思想政治教育改革填7，素质教育改革填8，创新创业教育改革填9。],
  [d、e、f：评审用序列号，不需申报人填写。],
  [填写代码时，不得少填、多填或错位填写。],
  [5. 成果起止时间：起始时间指立项研究或开始研制日期；完成时间指成果开始实施（包括试行）日期；实践检验时间应从正式实施（包括试行）教育教学方案的时间开始计算，不含研讨、论证及制定方案的时间，即不早于成果完成时间。],
  [6. 主要完成人和主要完成单位情况，是核实推荐吉林省高等教育教学成果奖主要完成人、主要完成单位是否具备获奖条件的依据，应按表格要求逐项、准确无误填写。单位是指学校或其他法人单位。],
  [7. 主要贡献：应在栏目内如实写明该完成人或该完成单位对本成果作出的贡献。],
  [8. 成果曾获奖励情况：指国务院有关部门和省、市政府设立的教学奖励；经登记常设的社会力量设立的教学奖励，但不包括商业性的奖励。],
  [9. 本申报书用A4幅面，竖装格式。正文内容所用字型应不小于4号字。],
  [10. 需签字、盖章处，打印或复印无效。],
  [11. 支撑材料封面信息应与申报书封面一致，并增加“支撑材料”字样。申报书和应用成效证明材料中列出的关键数据，应在支撑材料中提供详细列表，并附能证明列表信息的代表性支撑材料。应列出材料目录。A4幅面，竖装格式，不超过200页码。],
  [12. 所有推荐材料一律不退，请自行留底。],
 )
 block(width:100%,above:0pt,below:0pt,{
  set par(leading:12.7pt,spacing:12.7pt)
  for x in paragraphs {block(above:0pt,below:8pt,[#h(30pt)#x])}
 })
 br()
 hd([一、成果简介])
 let awards=list-of(p("awards"),4)
 let award-rows=awards+range(calc.max(0,5 - awards.len())).map(_=>blank(4))
 tb((50pt,58pt,158pt,74pt,1fr),
   ..if award-rows.len()==5 {
    (table.cell(rowspan:6,align:center+horizon,tx([成#linebreak()果#linebreak()曾#linebreak()获#linebreak()奖#linebreak()励#linebreak()情#linebreak()况],12pt)),
     ..([获奖时间],[奖项名称],[获奖等级],[授奖部门]).map(x=>c(x,h:30pt)),..award-rows.map(r=>r.map(x=>c(x))).flatten())
   }else{
    (table.header(c([成果曾获奖励情况],h:30pt),..([获奖时间],[奖项名称],[获奖等级],[授奖部门]).map(x=>c(x,h:30pt))),
     ..award-rows.map(r=>(c([]),..r.map(x=>c(x)))).flatten())
   },
   c([成果起止时间],h:33pt,bottom:5pt),c([起始：#m("started")　实践检验期：#m("practice") 年#linebreak()完成：#m("finished")],n:4,h:33pt,a:left,bottom:5pt))
 marginbox([1. 成果简介及主要解决的教学问题（对成果内容概述并阐明其主要解决的教学问题，不超过1000字）],{
   if has(s("body")){s("body")}
   if slots.at("bibliography",default:none) not in (none,[],[ ]) {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0 {oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
 },385pt)
 br()
 marginbox([2. 成果解决教学问题的方法（具体指出成果解决问题所采用的方法，思路要清晰，不超过1000字）],s("solution"),616pt)
 br()
 marginbox([3. 成果的创新点（是成果在创新性方面的归纳与提炼，不超过800字）],s("innovation"),635pt)
 br()
 marginbox([4. 成果的推广应用效果（就成果的应用、推广情况及实际效果进行阐述，不超过1000字）（含应用学校及教学质量提升、教师和学生受益等情况。提供应用学校的证明并加盖学院或教务部门、学校公章）],s("impact"),613pt)
 for (i,r) in persons.enumerate(){
   br()
   if i==0{hd([二、主要完成人情况])}else{align(center,hd([主要完成人情况]))}
   people-table(r,i)
   labelbox([主#linebreak()要#linebreak()贡#linebreak()献],r.at(13),331pt)
   br()
   labelbox([],none,130pt,sign:[本人签名：])
   labelbox([政治#linebreak()思想#linebreak()表现#linebreak()情况#linebreak()（由所在单位党组织填写）],none,449pt,sign:[单位党组织盖章：])
   if i>0{v(7pt);tx([备注：本表格可根据主要完成人数量自行复制增加。],12pt)}
 }
 for (i,r) in units.enumerate(){
   br()
   if i==0{hd([三、主要完成单位情况])}else{align(center,hd([主要完成单位情况]))}
   org-table(r,i)
   labelbox([主#linebreak()要#linebreak()贡#linebreak()献],r.at(8),434pt,sign:[单位盖章：])
   if i>0{v(7pt);tx([备注：本表格可根据主要完成单位数量自行复制增加。],12pt)}
 }
 br()
 hd([四、推荐单位意见])
 labelbox([推#linebreak()荐#linebreak()意#linebreak()见],if named{s("recommended-opinion")}else{none},580pt,sign:[推荐单位公章：],notice:[（本栏由推荐单位填写，根据成果创新性特点、水平和应用情况写明推荐理由和结论性意见）])
 br()
 hd([五、评审意见])
 labelbox([评#linebreak()审#linebreak()意#linebreak()见],none,345pt,sign:[省级教学成果奖（本科）评审委员会主任委员签字：])
 labelbox([审#linebreak()定#linebreak()意#linebreak()见],none,244pt,sign:[签字：])
}
