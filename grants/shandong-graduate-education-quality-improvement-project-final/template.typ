#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let lead=authors.at(0,default:(:))
 let n(a)=a.at("name",default:"")
 let u(a)=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let g(k)={let z=meta.at(k,default:"");if z==none{""}else{str(z)}}
 let p(k)=if blind{""}else{g(k)}
 let split(x)=x.replace("｜","|").split("|")
 let rows(x)=x.replace("；",";").split(";").filter(y=>y!="").map(split)
 let safe(x,w)=context {
  let v=if x==none{""}else{str(x)}
  for k in v.matches(regex("[!-~]+|[^!-~]+")){
   let z=k.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let buf="";for c in z.clusters(){if buf!="" and measure(text(buf+c)).width>w{text(buf);linebreak();buf=c}else{buf+=c}};text(buf)}
  }
 }
 let kind=g("kind")
 let level=g("level")
 let payload(k)=slots.at(k,default:[])
 let hcell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let H(x)=block(sticky:true,above:0pt,below:9pt,pad(top:6pt,left:39pt,text(font:zh-sans,size:14pt,x)))
 let border(x)=block(width:100%,stroke:.55pt,inset:6pt,above:0pt,below:0pt,breakable:true,x)
 let body(x)=block(width:100%,breakable:true,{set text(size:10pt);set par(leading:8pt,spacing:8pt);x})
 let strict(x)=table.cell(breakable:false,x)
 let col(x,i)=x.at(i,default:"")
 let b=split(p("budget"))
 let ld=split(p("leader"))
 let t=rows(p("team"))
 let results=rows(p("result_rows"))
 let result-fill=if results.len()==0{("附件 1","附件 2","附件 3","…","…","","","").map(x=>(x,))}else{results}
 let unit=if p("unit")==""{u(lead)}else{p("unit")}
 let check(k,s)={s;box(width:9pt,height:9pt,stroke:.55pt,baseline:1pt,if k==s{align(center,text(font:zh-sans,size:7pt)[✓])})}
 let field(k,x,line)=grid(columns:(87pt,1fr),align:horizon,k,if line{block(width:239pt,above:0pt,below:0pt,stroke:(bottom:.45pt),hcell(12pt,x))}else{x})
 show: oni-academic-defaults
  show std.heading: set text(size:10pt)
 set document(title:meta.title,author:authors.map(n))
 set page(paper:"a4",margin:(left:69.9pt,right:69.9pt,top:109pt,bottom:105pt),footer-descent:10%,footer:context {
  let i=counter(page).get().first()+4
  pad(left:if calc.odd(i){396pt}else{17pt},text(font:zh-serif,size:12pt,[— #i —]))
 })
 set text(font:zh-serif,size:10pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt)
 let cover(q)={
  pad(left:8pt,top:4pt,text(font:zh-sans,size:15.5pt)[附件 1])
  v(34pt*q)
  align(center,text(size:27.5pt,weight:"bold")[研究生优质教育教学资源项目])
  v(13pt*q)
  align(center,text(size:27.5pt,weight:"bold")[结题报告书])
  v(121pt*q)
  pad(left:84pt,right:14pt,{
   set text(size:14pt)
   for (i,(k,x)) in (
     ([项目名称：],safe(meta.title,231pt)),
     ([项目编号：],safe(p("project_code"),231pt)),
     ([单位名称：],safe(unit,231pt)),
     ([项目类别：],[#check(kind,"课程")　#check(kind,"案例库")　#check(kind,"教改")]),
     ([项目级别：],[#check(level,"校级")　#check(level,"省级")]),
     ([项目负责人：],safe(n(lead),231pt)),
     ([联系电话：],safe(p("phone"),231pt)),
     ([E-mail:],safe(p("email"),231pt)),
     ([验收日期：],if p("exam_date")==""{[年　月　日]}else{safe(p("exam_date"),231pt)})).enumerate(){
    field(k,x,i < 8)
    v((if i < 5{19pt}else{15pt})*q)
   }
  })
 }
 context {
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:455pt,cover(m))).height < 620pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 H[一、基本情况]
 table(columns:(54pt,64pt,75pt,45pt,45pt,62pt,1fr),stroke:.55pt,inset:(x:4pt,y:3pt),align:center+horizon,
  hcell(18pt,[项目名称]),table.cell(colspan:6,align:left+horizon,safe(meta.title,385pt)),
  hcell(15pt,[成果形式]),table.cell(colspan:2,safe(g("result_form"),131pt)),table.cell(colspan:2,[起止年月]),table.cell(colspan:2,safe(p("duration"),151pt)),
  table.cell(rowspan:2,[项 目#linebreak()负责人]),hcell(25pt,[姓 名]),safe(n(lead),66pt),[性 别],safe(col(ld,0),36pt),stack(dir:ttb,spacing:3pt,[出生年月],safe(col(ld,1),53pt)),stack(dir:ttb,spacing:3pt,[职务职称],safe(col(ld,2),98pt)),
  hcell(29pt,[主要贡献]),table.cell(colspan:5,align:left+horizon,safe(col(ld,3),321pt)))
 table(columns:(54pt,76pt,83pt,72pt,1fr),stroke:.55pt,inset:(x:4pt,y:3pt),align:center+horizon,
  table.header(hcell(19pt,[项目主要参加人]),[姓 名],[单 位],[职务/职称],[主要贡献]),
  ..range(if authors.len() <= 1{5}else{authors.len() - 1}).map(i=>{
    let a=authors.at(i+1,default:(:))
    let x=t.at(i,default:())
    (strict(hcell(18pt,[])),strict(safe(n(a),67pt)),strict(safe(u(a),74pt)),strict(safe(col(x,0),63pt)),strict(safe(col(x,1),160pt)))
  }).flatten())
 border({
   block(sticky:true,below:6pt,align(center)[项 目 实 施 工 作 报 告])
   block(sticky:true,below:6pt,align(center)[（项目完成情况、组织实施办法、改革创新手段、项目团队建设情况、主要结论、研究中存在的问题和今后的研究方向等）])
   if payload("body")==[]{hcell(247pt,[])}else{body(payload("body"))}
   if slots.bibliography not in (none,[],[ ]){render-bib(slots.bibliography)}
 })
 pagebreak(weak:true)
 table(columns:(80pt,59pt,77pt,83pt,66pt,1fr),stroke:.55pt,inset:(x:4pt,y:3pt),align:center+horizon,
  table.cell(colspan:6,align:left+horizon,hcell(19pt,[项目经费总支出　#safe(col(b,0),120pt)　万元])),
  hcell(18pt,[省教育厅拨款]),safe(col(b,1),49pt),[学校配套资助],safe(col(b,2),74pt),[自筹经费],safe(col(b,3),80pt))
 border({block(sticky:true,below:5pt,[经费支出情况：]);if payload("budget-narrative")==[]{hcell(540pt,[])}else{body(payload("budget-narrative"))}})
 pagebreak(weak:true)
 H[二、研究成果]
 block(width:100%,stroke:.55pt,inset:0pt,above:0pt,below:0pt,breakable:true,{
  block(width:100%,sticky:true,above:0pt,below:0pt,stroke:(bottom:.55pt),inset:(x:6pt,y:5pt),align(center)[成果综述（基本内容、学术价值、社会效益、成果应用范围及人才培养成效等）])
  block(width:100%,above:0pt,below:0pt,inset:6pt,breakable:true,if payload("outcomes")==[]{hcell(550pt,[])}else{body(payload("outcomes"))})
 })
 pagebreak(weak:true)
 table(columns:(40pt,143pt,64pt,78pt,1fr),stroke:.55pt,inset:(x:4pt,y:3pt),align:center+horizon,
  table.header(table.cell(colspan:5,hcell(25pt,[成 果 清 单])),hcell(25pt,[序 号]),[成 果 名 称],[成果形式],[完成人及位次],[发表或应用单位及时间]),
  ..result-fill.map(x=>(
   strict(hcell(25pt,safe(col(x,0),31pt))),strict(safe(col(x,1),134pt)),strict(safe(col(x,2),55pt)),strict(safe(col(x,3),69pt)),strict(safe(col(x,4),120pt)),
  )).flatten())
 payload("appendix")
 pagebreak(weak:true)
 H[三、专家审查意见]
 block(breakable:false,border({
  [请对项目主要工作、取得成果和人才培养成效等方面进行简要评价，不少于 300 字。]
  v(176pt)
  pad(left:228pt,[专家签字：])
  v(52pt)
  pad(left:243pt,[年　　月　　日])
  v(20pt)
 }))
 table(columns:(40pt,66pt,115pt,76pt,1fr),stroke:.55pt,inset:(x:4pt,y:3pt),align:center+horizon,
  table.header(table.cell(colspan:5,hcell(21pt,[评审专家组成员])),hcell(25pt,[序 号]),[姓名],[工作单位],[现从事专业],[专业技术职务#linebreak()（必须为高级职称）]),
  ..(1,2,3,4,5,"……","").map(i=>(hcell(24pt,str(i)),if i==1{[（组长）]}else{[]},[],[],[])).flatten())
 pagebreak(weak:true)
 H[四、学校审核意见]
 block(breakable:false,border({
  v(496pt)
  pad(left:216pt,[（分管）校领导（签字/签章）：])
  v(24pt)
  align(right,[学校（公章）：　　　年　　月　　日])
  v(12pt)
 }))
}
