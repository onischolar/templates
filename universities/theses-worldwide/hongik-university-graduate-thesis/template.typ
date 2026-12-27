#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x in(none,""){d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in(none,[],[ ])
  let en=g("body_language",d:"ko")=="en"
  let phd=g("degree_type",d:"masters")=="doctorate"
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.first(default:"")
  let author-ko=if named{g("author_ko",d:author)}else{""}
  let author-en=if named{g("author_en",d:author)}else{""}
  let advisor=if named{g("advisor")}else{""}
  let advisor-en=if named{g("advisor_en",d:advisor)}else{""}
  let co=if named{g("co_advisor")}else{""}
  let co-en=if named{g("co_advisor_en",d:co)}else{""}
  let committee=if named{g("committee").split("\n").filter(x=>x!="")}else{()}
  let degree=if phd{"박사"}else{"석사"}
  let kind=if phd{"Dissertation"}else{"Thesis"}
  let degree-en=g("degree_field",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
  let school-ko=g("school_ko",d:"대학원")
  let school-en=g("school_en",d:"Graduate School")
  let title-ko=if en{g("title_ko")}else{meta.title}
  let title-en=if en{meta.title}else{g("title_en")}
  let fs=11pt
  let lead=if en{fs*.15}else{fs*if g("line_spacing",d:"200")=="220"{1.2}else{1}}
  let para-space=if en{8pt}else{lead}
  let next()=pagebreak(weak:true)
  let ko(t)=oni-passage("ko",t)
  let english(t)={set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US");t}
  let c(t,size:16pt,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set text(size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,t)
  })
  let titles(size:22pt,subsize:16pt,paired:false)={
    if en{c(english(meta.title),size:size)}else{c(ko(meta.title),size:size)}
    if g("subtitle")!=""{v(4mm);c(if en{english([#text("-") #g("subtitle") #text("-")])}else{ko([#text("-") #g("subtitle") #text("-")])},size:subsize)}
    if paired and title-en!=""{
      v(5mm)
      c(english(title-en),size:16pt)
      if g("subtitle_en")!=""{v(3mm);c(english([#text("-") #g("subtitle_en") #text("-")]),size:14pt)}
    }
  }
  let affiliation-ko(size:16pt)={
    c(ko([홍익대학교 #school-ko]),size:size)
    if g("department")!=""{v(4mm);c(ko([#g("department") #g("major")]),size:14pt)}
    if author-ko!=""{v(4mm);c(ko(author-ko),size:16pt)}
  }
  let cover()={
    if not en{
      align(left,ko(text(size:14pt,[#degree 학위논문])))
      v(25mm)
      titles(paired:true)
      v(1fr)
      affiliation-ko()
      v(22mm)
      c(ko(g("graduation")),size:14pt)
    }else{
      v(12mm)
      titles()
      v(1fr)
      c(author-en)
      v(19mm)
      c([Hongik University],size:14pt)
      v(6mm)
      c(g("graduation"),size:14pt)
    }
    v(5mm)
  }
  set document(title:meta.title,author:names)
  set page(width:190mm,height:260mm,margin:(top:25mm,bottom:30mm,x:25mm),header:none,footer:none,numbering:none)
  set text(font:if en{("Times New Roman",)+latin-serif}else{latin-serif},lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},size:fs,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:not en),leading:lead,spacing:para-space,justify:true)
  cover()
  next()
  cover()
  next()
  if not en{
    v(10mm);titles(paired:true)
    v(15mm)
    if advisor!=""{c(ko([지도교수 #advisor]),size:14pt)}
    if co!=""{v(5pt);c(ko([지도교수 #co]),size:14pt)}
    v(1fr)
    c(ko([이 논문을 #degree 학위 논문으로 제출함.]),size:16pt)
    v(12mm)
    c(ko(g("submission_date")),size:14pt)
    v(1fr)
    affiliation-ko(size:14pt)
    v(6mm)
  }else{
    v(10mm);titles(size:20pt,subsize:14pt)
    v(1fr)
    c([#author-en#if g("previous_degrees")!=""{[, #g("previous_degrees")]}],size:16pt)
    v(8mm)
    c(upper(kind),size:16pt)
    v(7mm)
    c([Presented to the Faculty of the #school-en of #linebreak() Hongik University #linebreak() In Partial Fulfillment of #linebreak() the Requirements #linebreak() for the Degree of],size:12pt)
    v(8mm)
    c(upper(degree-en),size:16pt)
    v(8mm)
    c([Hongik University],size:14pt)
    v(9mm)
    c(g("submission_date"),size:14pt)
    v(5mm)
  }
  next()
  let reviewers=(if phd{5}else{3})+if co!="" or co-en!=""{1}else{0}
  if not en{
    v(15mm)
    c(ko([#author-ko 의 #degree 학위 논문을 인준함]),size:22pt)
    v(24mm)
    c(ko([심 사 위 원]),size:16pt)
    v(10mm)
    align(center,block(width:120mm,{
      set text(size:16pt)
      set par(first-line-indent:0pt,leading:4pt,justify:false)
      for i in range(reviewers){
        grid(columns:(36mm,1fr,13mm),column-gutter:3mm,align:left+horizon,
          ko(if i==0{[심사위원장]}else{[심사위원]}),
          box(width:100%,inset:(top:6pt,bottom:7pt),stroke:(bottom:.5pt),ko(committee.at(i,default:[]))),ko([(인)]))
        v(7mm)
      }
    }))
    v(1fr)
    c(ko([홍익대학교 #school-ko]),size:16pt)
    v(9mm)
  }else{
    v(6mm);titles(size:22pt,subsize:16pt)
    v(12mm)
    c([Approved by #linebreak() #kind Committee],size:14pt)
    v(10mm)
    let others=committee
    let members=([Supervising Professor, #advisor-en],)+if co-en!=""{([Supervising Professor, #co-en],)}else{()}
    members+=others
    align(center,block(width:105mm,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:4pt,justify:false)
      for i in range(reviewers){
        v(7mm)
        line(length:100%,stroke:(paint:black,thickness:.6pt,dash:"dashed"))
        v(2pt)
        align(left,members.at(i,default:[]))
      }
    }))
  }
  next()
  set page(margin:(top:if en{25.4mm}else{35mm},bottom:if en{25.4mm}else{30mm},x:if en{25.4mm}else{30mm}),numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:7mm)
  counter(page).update(1)
  set heading(numbering:none)
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:fs+lead,below:if en{6pt}else{lead},sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:11pt)
  show heading.where(level:5):set text(size:11pt)
  show heading.where(level:6):set text(size:11pt)
  let h(t,listed:true)={show heading:it=>block(width:100%,align(center,it));heading(numbering:none,level:1,outlined:listed,t)}
  if has("abstract"){
    h(ko([국문초록]));v(6pt)
    ko(s("abstract"));next()
  }
  h(if en{[Table of Contents]}else{[목 차]},listed:false)
  outline(title:none,indent:1em)
  context{
    let tab=figure.where(kind:table)
    let fig=figure.where(kind:image)
    if query(tab).len()>0{next();h(if en{[List of Tables]}else{[표 목 차]});outline(title:none,target:tab)}
    if query(fig).len()>0{next();h(if en{[List of Figures]}else{[그 림 목 차]});outline(title:none,target:fig)}
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  set table(align:left+top)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[표]})
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[그림]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:set text(size:9.5pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[식]})
  let hn(..ns)={
    let a=ns.pos()
    let n=a.last(default:1)
    if a.len()==5 and not en{
      let letters=("가","나","다","라","마","바","사","아","자","차","카","타","파","하")
      letters.at(n - 1,default:str(n))+"."
    }else{numbering(if a.len()==1{"I."}else if a.len()==2{"1."}else if a.len()==3{"1)"}else if a.len()==4{"(1)"}else if a.len()==5{"a."}else{"(a)"},n)}
  }
  show ref:it=>{
    let target=it.element
    if target!=none and target.func()==heading and target.numbering not in(none,"A.1") and it.form=="normal" and it.supplement==auto{
      let nums=counter(heading).at(target.location())
      let words=range(nums.len()).map(i=>hn(..nums.slice(0,i+1))).join(" ")
      link(it.target,words.trim(".",at:end))
    }else{it}
  }
  {
    set heading(numbering:hn,supplement:if en{[Section]}else{[절]})
    show heading.where(level:1):it=>block(width:100%,align(center,it))
    slots.body
  }
  if has("figures"){next();h(if en{[Plates]}else{[도판]});s("figures")}
  if has("bibliography"){next();h(if en{[References]}else{[참고문헌]});render-bib(slots.bibliography,hanging-indent:1em)}
  if has("index"){next();h(if en{[Index]}else{[색인]});s("index")}
  if has("appendix"){
    next();h(if en{[Appendices]}else{[부 록]});counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if en{[Appendix]}else{[부록]})
    s("appendix")
  }
  if has("abstract-en"){
    next();h([ABSTRACT]);v(10mm)
    if title-en!=""{c(english(title-en),size:14pt)}
    v(12mm)
    if author-en!=""{c(english(author-en),size:12pt);v(3mm)}
    if g("major_en")!=""{c(english([#g("major_en") Major]),size:11pt);v(3mm)}
    if g("department_en")!=""{c(english(if g("department_en").starts-with("Department of"){g("department_en")}else{[Department of #g("department_en")]}),size:11pt);v(3mm)}
    c(english([The #school-en]),size:11pt);v(3mm)
    c([Hongik University],size:11pt)
    v(10mm)
    set par(first-line-indent:(amount:1em,all:false),spacing:8pt,leading:fs*.15,justify:true)
    english(s("abstract-en"))
  }
}
