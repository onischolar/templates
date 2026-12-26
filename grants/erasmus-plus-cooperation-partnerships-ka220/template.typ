#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let vmeta(k,default:"")={
    let v=meta.at(k,default:default)
    if v==none{default}else{str(v)}
  }
  let title=meta.at("title",default:"")
  let sector=vmeta("sector",default:"hed")
  let fields=(hed:"higher education",sch:"school education",vet:"vocational education and training",adu:"adult education",you:"youth")
  let action=[Cooperation partnerships in #fields.at(sector,default:"higher education") (KA220-#upper(sector))]
  let field=fields.at(sector,default:"higher education")
  let year=vmeta("call_year",default:"2027")
  let round=vmeta("round",default:"Round 1")
  let blind=meta.at("is_blind",default:false)
  let any-content=("abstract","summary-objectives","summary-implementation","summary-results","project-summary-en","summary-objectives-en","summary-implementation-en","summary-results-en","partnership-composition","budget","grant-distribution","applicant-organisation","partner-organisations","priorities-topics","project-description","needs-analysis","partnership-arrangements","impact-dissemination","work-package-overview","project-management","work-packages","activities","activity-description","body","appendix","bibliography","bib_manual").any(k=>has(s(k)))
  let blue=rgb("#315b88")
  let light=rgb("#2f7bbb")
  show:oni-academic-defaults.with(table-align:left)
  set document(title:if has(title){title}else{[Cooperation partnerships]})
  let header={
    set text(size:8pt,font:("Arial",)+latin-sans,fill:rgb("#666666"))
    set par(leading:1pt,spacing:0pt,justify:false)
    grid(columns:(auto,1fr),gutter:8pt,align:left+top,
      text(size:13pt,weight:"bold",fill:blue)[Erasmus+],
      align(right,{
        [Call #year#if has(round){[ — #round]}]
        parbreak()
        action
        let info=()
        if vmeta("form_id")!="" {info.push([Form ID: #vmeta("form_id")])}
        if vmeta("deadline")!="" {info.push([Deadline (Brussels Time): #vmeta("deadline")])}
        if info.len()>0 {parbreak();info.join([ #h(3pt) ])}
      }))
    v(3pt)
    line(length:100%,stroke:.5pt+rgb("#999999"))
  }
  let footer={
    set text(font:("Arial",)+latin-sans,size:9pt,fill:rgb("#777777"))
    grid(columns:(1fr,1fr),align:left+top,[EN],align(right,context counter(page).display("1 / 1",both:true)))
  }
  set page(paper:"a4",margin:(left:12mm,right:12mm,top:17mm,bottom:17mm),header:header,footer:footer,header-ascent:28%)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(width:100%,above:14pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:13pt,fill:white)
  show heading.where(level:1):set block(fill:blue,inset:(x:5pt,y:3pt),above:8pt,below:6pt)
  show heading.where(level:2):set text(size:11pt,fill:white)
  show heading.where(level:2):set block(fill:light,inset:(x:5pt,y:3pt))
  set table(stroke:.5pt+rgb("#c7c7c7"),align:left+top,inset:4pt)
  set figure(gap:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  let kv(label,value)=if has(value) {
    grid(columns:(48%,1fr),gutter:4pt,align:left+top,block(width:100%,fill:rgb("#d9d9d9"),inset:4pt,label),block(width:100%,inset:4pt,value))
    v(3pt)
  }
  heading(numbering:none,outlined:false,[Application])
  kv([Programme],[Erasmus+])
  kv([Action Type],action)
  kv([Call],year)
  kv([Round],round)
  if has(title){kv([Project title],title)}
  if any-content {
    pagebreak(weak:true)
    heading(numbering:none,outlined:false,[Table of contents])
    show outline.entry:set text(fill:black,size:10pt,weight:"regular")
    show outline.entry:set block(above:2pt,below:2pt,fill:none,inset:0pt)
    outline(title:none,depth:2)
    pagebreak(weak:true)
    let major(label)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,label)
    }
    let sub(label,key)=if has(s(key)){
      heading(level:2,numbering:none,label)
      s(key)
    }
    let data(label,key)=if has(s(key)){
      heading(level:2,numbering:none,label)
      {set table(fill:(x,y)=>if y==0 {rgb("#d9d9d9")}else{none});s(key)}
    }
    heading(numbering:none,[Context])
    kv([Field],field)
    kv([Project title],title)
    kv([Project start date],vmeta("start_date"))
    kv([Project duration (months)],vmeta("duration"))
    kv([Project end date],vmeta("end_date"))
    kv([National Agency],vmeta("agency"))
    kv([Language used in the form],vmeta("application_language"))
    kv([Project lump sum (EUR)],vmeta("lump_sum"))
    let sumkeys=("abstract","summary-objectives","summary-implementation","summary-results","project-summary-en","summary-objectives-en","summary-implementation-en","summary-results-en")
    if sumkeys.any(k=>has(s(k))) {
      major([Project summary])
      let answer(label,k)=if has(s(k)){
        block(width:100%,fill:rgb("#d9d9d9"),inset:3pt,sticky:true,label)
        s(k)
      }
      if has(s("abstract")){s("abstract")}
      answer([Objectives],"summary-objectives")
      answer([Implementation],"summary-implementation")
      answer([Results],"summary-results")
      if ("project-summary-en","summary-objectives-en","summary-implementation-en","summary-results-en").any(k=>has(s(k))){
        heading(level:2,numbering:none,[English translation])
        if has(s("project-summary-en")) and s("project-summary-en")!=s("abstract"){s("project-summary-en")}
        answer([Objectives],"summary-objectives-en")
        answer([Implementation],"summary-implementation-en")
        answer([Results],"summary-results-en")
      }
    }
    if not blind and has(s("partnership-composition")){
      major([Partnership composition])
      s("partnership-composition")
    }
    if has(s("budget")) or has(s("grant-distribution")){
      major([Budget])
      data([Work packages],"budget")
      data([Distribution of the grant amount among participating organisations],"grant-distribution")
    }
    if not blind and (has(s("applicant-organisation")) or has(s("partner-organisations"))){
      major([Participating organisations])
      sub([Applicant organisation],"applicant-organisation")
      sub([Partner organisations],"partner-organisations")
    }
    if has(s("priorities-topics")) or has(s("project-description")) or has(s("needs-analysis")){
      major([Relevance of the project])
      sub([Priorities and topics],"priorities-topics")
      sub([Project description],"project-description")
      sub([Needs analysis],"needs-analysis")
    }
    if has(s("partnership-arrangements")){
      major([Partnership and cooperation arrangements])
      s("partnership-arrangements")
    }
    if has(s("impact-dissemination")){
      major([Impact and dissemination])
      s("impact-dissemination")
    }
    if has(s("work-package-overview")) or has(s("project-management")) or has(s("work-packages")) or has(s("activities")) or has(s("activity-description")) {
      major([Project design and implementation])
      data([Work packages],"work-package-overview")
      sub([WP1: Project management],"project-management")
      sub([Work package descriptions],"work-packages")
      if has(s("activities")){
        pagebreak(weak:true)
        page(paper:"a4",flipped:true,margin:12mm,header:header,footer:footer,[
          #heading(numbering:none,[Activities])
          #set table(fill:(x,y)=>if y==0 {rgb("#d9d9d9")}else{none})
          #s("activities")
        ])
      }
      if has(s("activity-description")){sub([Description of the activities],"activity-description")}
    }
    if has(s("body")){s("body")}
    if has(s("appendix")){major([Annexes]);s("appendix")}
    if has(s("bibliography")) or has(s("bib_manual")){
      major([References])
      if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
    }
  }
}
