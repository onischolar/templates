#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v in (none, "") { d } else { v }
  }
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [], [ ])
  let en = g("body_language", d: "ko") == "en"
  let phd = g("degree_type", d: "masters") == "doctorate"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let author-ko=if named{g("author_ko",d:author)}else{""}
  let author-en=if named{g("author_en",d:author)}else{""}
  let advisor=if named{g("advisor")}else{""}
  let advisor-en=if named{g("advisor_en",d:advisor)}else{""}
  let committee=if named{g("committee").split("\n").filter(x=>x!="")}else{()}
  let degree=if phd{"박사"}else{"석사"}
  let school-id=g("graduate_school",d:"general")
  let school-ko=(general:"대학원",industry:"산업대학원",software:"소프트웨어융합대학원",management:"창업경영대학원").at(school-id,default:"대학원")
  let school-en=(general:"Graduate School",industry:"Graduate School of Industry",software:"Graduate School of Software Convergence",management:"Graduate School of Entrepreneurial Management").at(school-id,default:"Graduate School")
  let title-ko=if en{g("title_ko")}else{meta.title}
  let title-en=if en{meta.title}else{g("title_en")}
  let fs=if g("body_size",d:"11")=="10"{10pt}else{11pt}
  let lead=fs*.65
  let next()=pagebreak(weak:true)
  let c(t,size:15pt,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set text(size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,t)
  })
  let ko(t)=oni-passage("ko",t)
  let titles(inner:false)={
    if title-ko!=""{c(ko(title-ko),size:19pt)}
    if title-en!=""{if title-ko!=""{v(6mm)};c(title-en,size:if inner{13pt}else{19pt})}
    if g("subtitle")!=""{v(4mm);c(g("subtitle"),size:13pt)}
  }
  set document(title:meta.title,author:names)
  set page(width:182mm,height:257mm,margin:(top:30mm,bottom:25mm,left:25mm,right:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:fs,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:lead,spacing:lead,justify:true)
  c(ko([#degree 학위논문]),size:13pt)
  v(20mm)
  titles()
  v(1fr)
  c(ko([국립한밭대학교 #school-ko]))
  if g("department")!=""{v(10mm);c(ko(g("department")))}
  if author-ko!=""{v(10mm);c(ko(author-ko))}
  if g("graduation")!=""{v(10mm);c(ko(g("graduation")))}
  v(5mm)
  pagebreak()
  box(width:1pt,height:1pt)
  pagebreak()
  titles(inner:true)
  v(18mm)
  if advisor!=""{c(ko([지도교수 #advisor]),size:14pt);v(8mm)}
  c(ko([이 논문을 #g("degree_field")#degree 학위 청구논문으로 제출함]),size:14pt)
  v(1fr)
  c(ko(g("submission_date",d:g("graduation"))),size:14pt)
  v(12mm)
  c(ko([국립한밭대학교 #school-ko]))
  if g("department")!=""{v(10mm);c(ko(g("department")))}
  if author-ko!=""{v(10mm);c(ko(author-ko))}
  v(4mm)
  next()
  v(10mm)
  c(ko([#author-ko 의 #degree 학위 논문을 인준함]),size:19pt)
  v(17mm)
  block(width:100%,{
    set text(size:15pt)
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    for i in range(if phd{5}else{3}){
      grid(columns:(33mm,1fr,13mm),column-gutter:3mm,align:left+horizon,
        ko(if i==0{[심사위원장]}else{[심 사 위 원]}),
        box(width:100%,inset:(top:5pt,bottom:7pt),stroke:(bottom:.5pt),ko(committee.at(i,default:[]))),ko([(인)]))
      v(7mm)
    }
  })
  v(1fr)
  c(ko(g("approval_date",d:g("submission_date",d:g("graduation")))),size:14pt)
  v(17mm)
  c(ko([국립한밭대학교 #school-ko]))
  v(7mm)
  next()
  set page(numbering:"i",footer:context align(center,[#text("-") #counter(page).display("i") #text("-")]))
  counter(page).update(1)
  set text(font:latin-serif,lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},size:fs)
  set heading(numbering:none)
  show heading: set text(size:14pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:fs+lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:11pt)
  show heading.where(level:5):set text(size:11pt)
  show heading.where(level:6):set text(size:11pt)
  let h(t,listed:true)={
    show heading:it=>block(width:100%,align(center,it))
    heading(numbering:none,level:1,outlined:listed,t)
  }
  h(ko([목    차]),listed:false)
  v(6mm)
  outline(title:none,indent:1em)
  context{
    let tab=figure.where(kind:table)
    let fig=figure.where(kind:image)
    if query(tab).len()>0 or query(fig).len()>0{
      next()
      if query(tab).len()>0{h(ko([표 목 차]));v(6mm);outline(title:none,target:tab)}
      if query(fig).len()>0{v(10mm);h(ko([그 림 목 차]));v(6mm);outline(title:none,target:fig)}
    }
  }
  if has("symbols"){next();h(ko([기호 및 약어 설명]));v(6mm);s("symbols")}
  if has("abstract"){
    next();h(ko([국 문 요 약]),listed:true)
    v(12mm)
    if title-ko!=""{c(ko(title-ko),size:14pt)}
    if author-ko!=""{v(10mm);c(ko([논문제출자 #author-ko]),size:12pt)}
    if advisor!=""{v(3mm);c(ko([지 도 교 수 #advisor]),size:12pt)}
    v(12mm)
    ko(s("abstract"))
  }
  next()
  set page(margin:(top:35mm,bottom:25mm,left:25mm,right:20mm),numbering:"1",footer:context align(center,[#text("-") #counter(page).display("1") #text("-")]))
  counter(page).update(1)
  set table(align:left+top)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure.where(kind:table):set figure(supplement:ko([표]))
  show figure.where(kind:image):set figure(supplement:ko([그림]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[식]})
  show footnote.entry:set text(size: fs - 1pt)
  let hn(..ns)={let a=ns.pos();numbering(if a.len()==1{"I."}else if a.len()==2{"1."}else if a.len()==3{"(1)"}else if a.len()==4{"1)"}else if a.len()==5{"a."}else{"(a)"},a.last(default:1))}
  show ref: it => {
    let target = it.element
    if target != none and target.func() == heading and target.numbering not in (none, "A.1") and it.form == "normal" and it.supplement == auto {
      let nums = counter(heading).at(target.location())
      let label = if nums.len() == 1 { numbering("I.",nums.first()) } else {
        nums.enumerate().map(((i,n)) => numbering(if i==0 {"I."} else if i==1 {"1."} else if i==2 {"(1)"} else if i==3 {"1)"} else if i==4 {"a."} else {"(a)"},n)).join(" ")
      }
      link(it.target,label.trim(".",at:end))
    } else { it }
  }
  {
    set heading(numbering:hn,supplement:if en{[Section]}else{[절]})
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    slots.body
  }
  if has("bibliography"){
    next();h(ko([참 고 문 헌]));v(6mm)
    let entries=slots.at("bib_entries",default:())
    if entries.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if manual!=none{manual;parbreak()}
      let rows=()
      for (i,e) in entries.enumerate(){rows.push(e+(label:[#(i+1).]))}
      oni-bib-default(mode:"hanging",entries:rows,hanging-indent:1em)
    }else{render-bib(slots.bibliography,hanging-indent:1em)}
  }
  if has("abstract-en"){
    next();h([ABSTRACT]);v(8mm)
    if title-en!=""{c(title-en,size:14pt)}
    if author-en!=""{v(8mm);c(author-en,size:12pt)}
    v(8mm)
    if g("department_en")!=""{c(if g("department_en").starts-with("Department of") or g("department_en").starts-with("Dept.") {g("department_en")} else {[Dept. of #g("department_en")]},size:11pt);v(3mm)}
    c(school-en,size:11pt);v(3mm)
    c([Hanbat National University],size:11pt)
    if advisor-en!=""{v(3mm);c([Advisor: #advisor-en],size:11pt)}
    v(8mm)
    set text(lang:"en",region:"US",font:latin-serif)
    s("abstract-en")
  }
  if has("appendix"){
    next();h(ko([부 록]));counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if en{[Appendix]}else{[부록]})
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
}
