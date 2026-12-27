
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let named=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if named {m(k)}else{""}
 let s(k)=slots.at(k,default:none)
 let have(a)=a not in (none,"",[])
 let people=if named {meta.authors.map(a=>a.name)}else{()}
 let lead=if have(p("leader")){p("leader")}else{people.at(0,default:"")}
 let base=if have(m("base_name")){m("base_name")}else{meta.title}
 let tx(x,q,f:zh-serif,b:false)=text(font:f,size:q,weight:if b{"bold"}else{"regular"},top-edge:q,bottom-edge:0pt,x)
 let ct(x,q,f:zh-serif,b:false)=align(center,tx(x,q,f:f,b:b))
 let hd(x)=block(sticky:true,above:0pt,below:9pt,tx(x,16pt,f:zh-strong))
 let br()=pagebreak(weak:true)
 let field(k,x)=grid(columns:(104pt,1fr),align:left+bottom,tx(k,16pt,f:zh-strong),
   block(width:100%,above:0pt,below:0pt,stroke:(bottom:.6pt),inset:(bottom:3pt),
     tx(x,16pt)))
 let c(x,n:1,h:23pt,a:center)=table.cell(colspan:n,align:a+horizon,
    grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if have(x){tx(x,10.5pt,f:zh-sans)}else{[]},box(width:0pt,height:h)))
 let tb(cols,..xs)=table(columns:cols,stroke:.55pt,inset:(x:4pt,top:2pt,bottom:6pt),..xs)
 let checkbox(check,x)={
  box(baseline:1pt,width:10pt,height:10pt,stroke:.5pt,
   if check{align(center+horizon,tx([✓],8pt))}else{[]})
  h(3pt);x
 }
 let branch(k,x)=checkbox(m("unit_type")==k,x)
 let boxarea(x,minimum)=block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.55pt,inset:8pt,{
  if have(x){x}
  context{
   let t=if have(x){measure(block(width:395pt,x)).height}else{0pt}
   if t < minimum{v(minimum - t)}
  }
 })
 let rawStaff=p("staff").split("\n").filter(x=>x!="")
 let staff=if rawStaff.len()>0{rawStaff.slice(0,calc.min(5,rawStaff.len())).map(l=>{
   let x=l.split("｜");range(6).map(i=>if i==5{x.slice(calc.min(i,x.len())).join("｜")}else{x.at(i,default:"")})
 })}else{
   let from=if have(p("leader")){0}else{calc.min(1,people.len())}
   people.slice(from,calc.min(from+5,people.len())).map(n=>(n,"","","","",""))
 }
 let memberRows=staff + range(5 - staff.len()).map(i=>("","","","","",""))
 let footer(later:false)=context {
  let i=here().page()
  let a=if calc.rem(i,2)==1 {right}else{left}
  align(a,pad(left:if a==left {55pt}else{0pt},right:if a==right {if later{106pt}else{13pt}}else{0pt},tx([— #i —],14pt)))
 }
 set document(title:meta.title,author:people)
 set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:3.6pt,spacing:3.6pt)
 set page(paper:"a4",margin:(left:79.35pt,right:73.7pt,y:72pt),header:none,footer:footer(),footer-descent:0pt)
 v(11pt);tx([附件1],16pt,f:zh-strong)
 v(60pt);ct([福建省社会科学普及基地申报表],20pt,f:zh-strong)
 v(15pt);ct([（2026-2028年度）],20pt,f:zh-strong)
 context {
  let r=calc.max(0pt,measure(block(width:208pt,tx(base,16pt))).height - 16pt)
  v(calc.max(45pt,94pt - .70*r))
  pad(x:63pt,{
   field([申报单位],p("organization"));v(30pt)
   field([基地名称],base);v(30pt)
   field([基地负责人],lead);v(30pt)
   field([填表日期],p("date"))
  })
  v(calc.max(42pt,104pt - .30*r))
  ct([中共福建省委宣传部],16pt,f:zh-strong);v(13pt)
  ct([福建省社会科学界联合会],16pt,f:zh-strong);v(13pt)
  ct([2025年7月制],16pt)
 }
 br()
 v(125pt);ct([填写说明],22pt,f:zh-strong);v(27pt)
 block(width:100%,above:0pt,below:0pt,{
  set text(font:zh-sans,size:15pt,top-edge:15pt,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:30pt,all:true))
  for x in (
   [1. 严格按规定的格式、栏目及所列标题如实、认真填写。],
   [2. 《申报表》请用计算机填写，不能跳页，统一用A3纸双面印制、中缝装订。],
   [3. 在相应的选项内划“√”。],
   [4. “基地名称”是指申报单位拟建立的承担社科普及功能的基地的名称。“基地名称”可以与“申报单位”相同，也可不同。],
   [5. 申报单位应对所提供材料的真实性负责，单位负责人签字，加盖单位公章。],
   [6. 推荐单位应写明推荐意见，单位负责人签字，加盖单位公章。],
   [7. 社科普及骨干工作人员限填五人。],
   [8. 《申报表》中第三项内容要求简洁精炼、逻辑清晰，有数据和案例支撑，字数控制在1500字。],
  ) {block(above:0pt,below:12pt,x)}
 })
 br()
 set page(margin:(left:85pt,right:84pt,y:72pt))
 v(84pt);hd([一、基本信息])
 tb((107pt,146pt,72pt,1fr),
  c([申报单位]),c(p("organization")),c([法定代表人]),c(p("representative")),
  c([申报单位类型]),c({
    branch("文化场所",[文化场所（包括博物馆、纪念馆、展览馆、美术馆、文创基地等）]);linebreak()
    branch("历史文化街区和村镇",[历史文化街区和村镇（包括街区、特色小镇和历史文化主题公园等）]);linebreak()
    branch("社会科学研究机构",[社会科学研究机构]);linebreak()
    branch("其他",[其他有条件向公众宣传、展示人文社会科学优秀成果，具备人文社会科学传播、普及、教育示范功能的部门和机构])
  },n:3,a:left),
  c([上级主管单位]),c(p("supervisor"),n:3),
  c([社科普及基地名称]),c(base),c([基地负责人]),c(lead),
  c([职务/职称]),c(p("position")),c([联系电话]),c(p("leader_phone")),
  c([财务账号名称]),c(p("financial_name")),c([开户银行及账号],h:33pt),c(p("bank_account"),h:33pt),
  c([通信地址]),c(p("address")),c([邮政编码]),c(p("postal")),
  c([电子邮箱]),c(p("email")),c([传真]),c(p("fax")),
  c([联系人]),c(p("contact")),c([联系电话]),c(p("contact_phone")),
  c([现有社科普及场所面积]),c({
   for x in ("100–300平方米","300–500平方米以上","500平方米以上"){checkbox(x==m("area"),x);h(4pt)}
  },n:3,a:left),
  ..(([现有社科普及载体],m("carrier")),([现有社科普及软、硬件条件],m("conditions")),
   ([社科普及活动经费及来源],p("budget")),([社科普及宣传工作获奖情况],p("awards"))).map(((k,x))=>(c(k,h:27pt),c(x,n:3,h:27pt,a:left))).flatten(),
  c([2023-2025年度福建省社会科学普及基地],h:27pt),c({
   checkbox(m("past")=="是",[是]);h(42pt);checkbox(m("past")=="否",[否])
  },n:3,h:27pt))
 br()
 let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
 let note-margin=if has-note(s("body")) or has-note(s("development-plan")){12pt}else{0pt}
 set page(footer:footer(later:true),margin:(left:85pt,right:84pt,top:72pt,bottom:72pt+note-margin),footer-descent:note-margin)
 hd([二、社科普及工作人员情况])
 tb((62pt,97pt,58pt,66pt,59pt,1fr),
  c([现有从事社科普及工作人员数],n:3,h:29pt),c([专职　#m("full_time")　名，兼职　#m("part_time")　名],n:3,h:29pt),
  table.header(c([骨干工作人员（包括专兼职）情况],n:6,h:23pt),
   ..([姓　名],[工作单位],[出生年月],[职称职务],[本人专长],[联系电话]).map(x=>c(x,h:22pt))),
  ..memberRows.map(r=>r.map(x=>c(x,h:20pt))).flatten())
 v(20pt);hd([三、近3年开展社科普及活动主要内容、规模、特色及成效])
 boxarea({
  if have(s("body")){s("body")}
  if slots.bibliography not in (none,[],[ ]) {{slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}}
 },364pt)
 br()
 hd([四、2026-2028年度社科普及基地建设的基本思路与规划])
 boxarea(s("development-plan"),612pt)
 br()
 hd([五、申报单位承诺])
 let signatures=block(breakable:false,width:100%,above:0pt,below:0pt,
   grid(columns:(1fr,1fr),align:center+horizon,
    tx([单位负责人（签章）#linebreak()年　　月　　日],10.5pt,f:zh-sans),tx([单位（公章）#linebreak()年　　月　　日],10.5pt,f:zh-sans)))
 block(width:100%,height:297pt,above:0pt,below:0pt,breakable:false,stroke:.55pt,inset:8pt,
  grid(rows:(auto,1fr,auto),row-gutter:0pt,columns:(1fr,),{
   set text(font:zh-sans,size:10.5pt,top-edge:10.5pt)
   block(above:0pt,below:4pt,[1. 自愿申报2026-2028年度福建省社会科学普及基地，申报材料真实有效。])
   block(above:0pt,below:4pt,[2. 获批后将严格遵守《福建省社会科学普及基地管理办法》，积极主动承接、响应各级社科联主办、交办的社科普及任务，接受社会监督。])
   block(above:0pt,below:4pt,[3. 严格落实意识形态工作责任制。])
  },[],signatures))
 v(19pt);hd([六、设区市、平潭综合实验区社科联或主管单位意见])
 block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.55pt,inset:8pt,{
  let x=if named{s("recommendation")}else{none}
  if have(x){x}
  context{
   let h=if have(x){measure(block(width:395pt,x)).height}else{0pt}
   if h < 221pt{v(221pt - h)}
  }
  signatures
 })
}
