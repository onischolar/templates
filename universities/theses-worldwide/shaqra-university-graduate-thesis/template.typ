#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default:"")
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none, "", [], [ ], ())
  let ar = m("language") != "english"
  let doctor = m("degree") == "doctor"
  let trans(a,e) = if ar {a} else {e}
  let priv(k) = if meta.is_blind {""} else {m(k)}
  let name = if meta.is_blind {""} else {meta.authors.map(a=>a.name).first(default:"")}
  let fs=trans(16pt,12pt)
  let hs=trans(18pt,14pt)
  let lead=trans(8pt,12pt)
  let fonts(a)=if a {("Traditional Arabic",)+latin-serif} else {("Times New Roman",)+latin-serif}
  let paper=(paper:"a4",margin:(top:24.5mm,bottom:24.5mm,left:trans(24.5mm,35mm),right:trans(35mm,24.5mm)))
  let degree=if doctor {trans("الدكتوراه","Doctor of Philosophy")} else {trans("الماجستير","Master’s degree")}
  set document(title:m("title"),author:if name=="" {()} else {(name,)})
  set text(font:fonts(ar),size:fs,lang:trans("ar","en"),dir:trans(rtl,ltr),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1em,all:true),leading:lead,spacing:lead)
  let c(x,z:fs,bold:false) = if has(x) {
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
      align(center,text(size:z,weight:if bold {"bold"} else {"regular"},x))
    })
  }
  page(..paper,header:none,footer:none,numbering:none,{
    c(trans([المملكة العربية السعودية],[Kingdom of Saudi Arabia]),bold:true)
    c(trans([وزارة التعليم],[Ministry of Education]))
    c(trans([جامعة شقراء],[Shaqra University]),z:hs,bold:true)
    c(trans([عمادة الدراسات العليا],[Deanship of Graduate Studies]))
    v(1fr)
    c(m("title"),z:hs,bold:true)
    v(18mm)
    c(if ar {
      [قدمت هذه الرسالة استكمالاً لمتطلبات الحصول على درجة #degree #if has(m("specialty")){[في #m("specialty")]}]
    } else {
      [This #if doctor {[dissertation]} else {[thesis]} is submitted in partial fulfillment of the requirements for the degree of #degree #if has(m("specialty")){[in #m("specialty")]}]
    })
    v(1fr)
    c(name,bold:true)
    if has(priv("supervisor")) {
      v(8mm)
      c(trans([إشراف #priv("supervisor")],[Supervisor: #priv("supervisor")]))
    }
    if has(priv("cosupervisor")) {
      v(4mm)
      c(trans([المشرف المشارك: #priv("cosupervisor")],[Co-supervisor: #priv("cosupervisor")]))
    }
    v(1fr)
    c(str(m("year")))
  })
  if not meta.is_blind and has(s("authorization")) {
    page(..paper,numbering:none,header:none,footer:none,s("authorization"))
  }
  if not meta.is_blind and has(priv("committee")) {
    page(..paper,numbering:none,header:none,footer:none,{
      c(trans([قرار لجنة المناقشة],[Decision of the Examination Committee]),z:hs,bold:true)
      v(15mm)
      c(m("title"),bold:true)
      c(name)
      v(20mm)
      if has(priv("committee")) {
        for person in priv("committee").split("\n") {
          if has(person) {
            grid(columns:(1fr,40mm),column-gutter:8mm,align:trans(right,left)+bottom,
              person,block(width:100%,{v(10mm);line(length:100%,stroke:.5pt)}))
            v(8mm)
          }
        }
      }
    })
  }
  if not meta.is_blind and has(s("approval")) {
    page(..paper,numbering:none,header:none,footer:none,s("approval"))
  }
  let abc(n) = {
    let letters=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let idx=calc.rem(n - 1,letters.len())
    letters.at(idx)*(calc.quo(n - 1,letters.len())+1)
  }
  let pnum=if ar {abc} else {"i"}
  let combine(a,b)=if has(a) {if has(b) and a!=b {a+parbreak()+b} else {a}} else {b}
  let primary=combine(s("abstract"),s(if ar {"abstract-ar"} else {"abstract-en"}))
  let translated=s(if ar {"abstract-en"} else {"abstract-ar"})
  let title-page(t,b,listed:false)={
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:hs,weight:"bold",h.body)))
    heading(t,numbering:none,outlined:listed)
    b
    pagebreak(weak:true)
  }
  let summary(con,a:ar,main:true)={
    let z=if a {16pt} else {12pt}
    set text(font:fonts(a),size:z,lang:if a {"ar"} else {"en"},dir:if a {rtl} else {ltr},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:1em,all:true),justify:true,leading:if a {8pt} else {12pt},spacing:if a {8pt} else {12pt})
    c(if main {m("title")} else if a {m("title_ar")} else {m("title_en")},z:if a {18pt} else {14pt},bold:true)
    v(8mm)
    c(if main {name} else {priv("author_translation")},z:z)
    c(if main {priv("supervisor")} else {priv("supervisor_translation")},z:z)
    c(if main {priv("cosupervisor")} else {priv("cosupervisor_translation")},z:z)
    v(8mm)
    c(if a {[ملخص]} else {[ABSTRACT]},z:if a {18pt} else {14pt},bold:true)
    v(8mm)
    con
    let kw=if a {if ar {meta.keywords_list} else {if has(m("keywords_ar")) {m("keywords_ar").split(",")} else {()}}} else {if ar {meta.keywords_en_list} else {(meta.keywords_list+meta.keywords_en_list).dedup()}}
    if kw.len()>0 {parbreak();[#if a {[الكلمات المفتاحية:]} else {[Keywords:]} #kw.join(", ")]}
    pagebreak(weak:true)
  }
  let nodes(x)=if x.has("children") {x.children} else {(x,)}
  let full= (
    has(primary) or has(translated) or nodes(slots.body).any(x=>x.func()==heading)
    or has(s("abstract"))
    or has(s("abstract-en"))
    or has(s("abstract-ar"))
    or has(s("bibliography"))
    or has(s("appendix"))
    or has(s("index"))
    or (not meta.is_blind and (has(s("dedication")) or has(s("acknowledgements"))))
  )
  if full {
    set page(..paper,numbering:pnum,number-align:center+bottom,header:none,footer:context align(center,counter(page).display(pnum)))
    counter(page).update(1)
    align(center+horizon,text(font:fonts(true),lang:"ar",dir:rtl,size:24pt,[بسم الله الرحمن الرحيم]))
    pagebreak(weak:true)
    if has(primary) {summary(primary)}
    if has(translated) {summary(translated,a:not ar,main:false)}
    if not meta.is_blind and has(s("dedication")) {
      title-page(trans([الإهداء],[DEDICATION]),s("dedication"))
    }
    if not meta.is_blind and has(s("acknowledgements")) {
      title-page(trans([الشكر والتقدير],[ACKNOWLEDGEMENTS]),s("acknowledgements"))
    }
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body() #h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #context {
        let b=query(<su-main>).first(default:none)
        numbering(if b!=none and it.element.location().page()>=b.location().page() {"1"} else {pnum},..counter(page).at(it.element.location()))
      }
    ]))
    if nodes(slots.body).any(x=>x.func()==heading) {title-page(trans([فهرس المحتويات],[TABLE OF CONTENTS]),outline(title:none,depth:4,indent:1em))}
    context if query(figure.where(kind:table)).any(f=>f.outlined) {
      title-page(trans([فهرس الجداول],[LIST OF TABLES]),outline(title:none,target:figure.where(kind:table)))
    }
    context if query(figure.where(kind:image)).any(f=>f.outlined) {
      title-page(trans([فهرس الأشكال],[LIST OF FIGURES]),outline(title:none,target:figure.where(kind:image)))
    }
    if has(s("verses")) {title-page(trans([فهرس الآيات والأحاديث],[LIST OF VERSES AND HADITHS]),s("verses"))}
  }
  set page(..paper,numbering:"1",number-align:center+bottom,header:none,footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  [#metadata(none)<su-main>]
  set heading(numbering:"1.1",supplement:trans([فصل],[Chapter]))
  show heading:it=>{
    set text(size:if it.level==1 {hs} else {fs},weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    block(width:100%,sticky:true,above:if it.level==1 {0pt} else {lead+3pt},below:lead,align(if it.level==1 {center} else {trans(right,left)},it))
  }
  show heading.where(level:1):it=>{if it.numbering!=none {pagebreak(weak:true)};it}
  set figure(numbering:"1",gap:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show table:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:table):it=>{pagebreak(weak:true);it;pagebreak(weak:true)}
  show figure.where(kind:image):it=>{pagebreak(weak:true);it;pagebreak(weak:true)}
  set math.equation(numbering:"(1)",supplement:trans([معادلة],[Equation]))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  slots.body
  if has(s("bibliography")) {
    pagebreak(weak:true)
    heading(trans([المصادر والمراجع],[REFERENCES]),numbering:none)
    render-bib(s("bibliography"),size:fs,leading:3pt,entry-spacing:lead)
  }
  if has(s("appendix")) {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 { [#trans([ملحق],[Appendix]) #numbering("A",n.first())] } else {numbering("A.1",..n)}
    })
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1) {heading(trans([الملاحق],[APPENDICES]),numbering:none)}
    s("appendix")
  }
  if has(s("index")) {pagebreak(weak:true);heading(trans([الفهارس],[INDEX]),numbering:none);s("index")}
}
