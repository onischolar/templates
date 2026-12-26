#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ], "")
  let english = m("language") == "english"
  let doctor = m("degree") == "doctor"
  let report = m("degree") == "report"
  let degree = if doctor { "박사" } else { "석사" }
  let work-ko = if report { "석사학위연구보고서" } else { degree + "학위논문" }
  let work-en = if doctor { "Ph.D. Dissertation" } else if report { "Master’s Research Report" } else { "Master’s Thesis" }
  let title = m("title")
  let name = if meta.is_blind { "" } else { meta.authors.map(a=>a.name).first(default:"") }
  let privacy(k) = if meta.is_blind { "" } else { m(k) }
  let dept = m("department")
  let date = m("grant_date")
  let advisor = (privacy("supervisor"), privacy("cosupervisor")).filter(has).join(" • ")
  let school = if english { [Graduate School#linebreak()Kyungnam University] } else { [경남대학교 대학원] }
  let a4 = m("edition") == "a4"
  let dims = if a4 { (width:210mm,height:297mm) } else { (width:190mm,height:260mm) }
  let border = if a4 { (top:35mm,bottom:30mm,x:40mm) } else { (top:30mm,bottom:30mm,x:30mm) }
  let fsize = 10.5pt
  let line-gap = if english and m("line_spacing") == "onehalf" { 5.25pt } else { 10.5pt }
  let body-font = ("신명조",) + (if english { latin-serif } else { zh-serif })
  set document(title:title, author:if name=="" { () } else {(name,)})
  set text(font:body-font,size:fsize,lang:if english {"en"} else {"ko"},region:if english {"US"} else {"KR"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:line-gap,spacing:line-gap)
  let c(x,z:17pt,bold:true) = if has(x) {
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
      align(center,text(size:z,weight:if bold {"bold"} else {"regular"},x))
    })
  }
  let r(x) = if has(x) { block(width:100%,align(right,{set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:3pt);x})) }
  let cover(submit:false) = page(..dims,margin:(top:30mm,bottom:30mm,x:28mm),numbering:none,header:none,footer:none,{
    if not english or not submit { c(if english {work-en} else {work-ko},z:15pt) }
    v(1fr)
    c(title,z:20pt)
    if not english and has(m("title_en")) { v(10mm);c(m("title_en"),z:12pt) }
    v(1fr)
    if submit {
      if has(advisor) {c(if english {[Thesis Supervisor #advisor]} else {[지도교수 #advisor]});v(8mm)}
      c(if english {
        [#if doctor {[A Dissertation]} else if report {[A Research Report]} else {[A Thesis]} submitted to the Graduate School of Kyungnam University in partial fulfillment of the requirements for the degree of#linebreak()#m("degree_field")]
      } else { [#if report {[이 연구보고서를]} else {[이 논문을]} #m("degree_field") #work-ko#[]으로 제출함] },z:if english {15pt} else {17pt})
      v(1fr)
      c(date,z:15pt)
      v(7mm)
      c(school)
      c(dept)
      c(name)
    } else {
      c(name)
      v(35mm)
      c(school)
      v(8mm)
      c(date)
    }
  })
  cover()
  if not english { page(..dims,margin:0pt,header:none,footer:none,numbering:none,[]) }
  cover()
  cover(submit:true)
  if name!="" or has(dept) {
    page(..dims,margin:(top:50mm,bottom:40mm,x:30mm),header:none,footer:none,numbering:none,{
      c(if english { [This certifies that the #work-en#linebreak()of #name#linebreak()is approved.] } else { [#name 의 #work-ko#[]을 인준함] },z:20pt)
      v(1fr)
      let n = (if doctor {5} else {3}) + (if privacy("cosupervisor")!="" {1} else {0})
      let members = if has(privacy("committee")) { privacy("committee").split("\n") } else { () }
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
      set text(size:14pt,weight:"bold")
      for i in range(n) {
        grid(columns:(42mm,1fr),column-gutter:6pt,align:left+bottom,
          if english {if i==0 {[Committee Chair]} else {[Committee]}} else {if i==0 {[심사위원장]} else {[심사위원]}},
          block(width:100%,{v(5mm);line(length:100%,stroke:.5pt);members.at(i,default:"")}))
        if i < n - 1 {v(5mm)}
      }
      v(1fr)
      c(date,z:15pt)
      v(7mm)
      c(school)
    })
  }
  let words = if english { (toc:[Table of Contents],fig:[List of Figures],tab:[List of Tables],bib:[References],app:[Appendix],ack:[Acknowledgements]) } else { (toc:[목차],fig:[그림목차],tab:[표목차],bib:[참고문헌],app:[부록],ack:[감사의 글]) }
  let combine(a,b) = if has(a) { if has(b) and a!=b { a+parbreak()+b } else {a} } else {b}
  let main-abs=combine(s("abstract"),s(if english {"abstract-en"} else {"abstract-ko"}))
  let alt-abs=s(if english {"abstract-ko"} else {"abstract-en"})
  let nodes(x) = if x.has("children") {x.children} else {(x,)}
  let body-h = nodes(slots.body).any(x=>x.func()==heading)
  let numbered-page = if a4 {15mm} else {30mm}
  let title-page(t,b,list:false) = {
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:16pt,align(center,text(size:16pt,weight:"bold",h.body)))
    heading(t,numbering:none,outlined:list)
    b
    pagebreak(weak:true)
  }
  let summary(con,lang-en:false,main:true) = {
    set text(lang:if lang-en {"en"} else {"ko"},region:if lang-en {"US"} else {"KR"})
    set par(first-line-indent:(amount:2em,all:true),justify:true,leading:line-gap,spacing:line-gap)
    let lbl = if lang-en {[ABSTRACT]} else {[국문요약]}
    show heading:h=>block(width:100%,above:0pt,below:16pt,sticky:true,align(left,text(size:12pt,weight:"bold",h.body)))
    heading(lbl,numbering:none,outlined:true)
    c(if main {title} else if lang-en {m("title_en")} else {m("title_ko")},z:16pt)
    v(8mm)
    r(if main {name} else {privacy("author_translation")})
    r(if main {dept} else {m("department_translation")})
    let adv=if main {advisor} else {privacy("supervisor_translation")}
    if has(adv) {r(if lang-en {[Advisor #adv]} else {[지도교수 #adv]})}
    v(12mm)
    con
    let k = if lang-en {if english {(meta.keywords_list+meta.keywords_en_list).dedup()} else {meta.keywords_en_list}} else {if english {()} else {meta.keywords_list}}
    if k.len()>0 { parbreak();[#if lang-en {[Keywords:]} else {[주제어:]} #k.join(", ")] }
  }
  set page(..dims,margin:border,numbering:none,header:none,footer:none)
  if not meta.is_blind and has(s("acknowledgements")) { title-page(words.ack,s("acknowledgements")) }
  if body-h or has(main-abs) {
    set page(..dims,margin:border,numbering:"- i -",number-align:center+bottom,footer-descent:50%,footer:context align(center,counter(page).display("- i -")))
    counter(page).update(1)
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body() #h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #context {
        let q=query(<kn-main>).first(default:none)
        numbering(if q!=none and it.element.location().page()>=q.location().page() {"1"} else {"i"},..counter(page).at(it.element.location()))
      }
    ]))
    if body-h {
      title-page(words.toc,outline(title:none,depth:4,indent:1em))
      context if query(figure.where(kind:table)).any(f=>f.outlined) { title-page(words.tab,outline(title:none,target:figure.where(kind:table))) }
      context if query(figure.where(kind:image)).any(f=>f.outlined) { title-page(words.fig,outline(title:none,target:figure.where(kind:image))) }
    }
    if has(main-abs) { summary(main-abs,lang-en:english);pagebreak(weak:true) }
  }
  set page(..dims,margin:border,numbering:"- 1 -",number-align:center+bottom,footer-descent:50%,header:none,footer:context align(center,counter(page).display("- 1 -")))
  counter(page).update(1)
  [#metadata(none)<kn-main>]
  set heading(supplement:if english {[Section]} else {[절]},numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {if english {[Chapter #n.first().]} else {numbering("I.",n.first())}}
    else if n.len()==2 {numbering("1.",n.last())}
    else if n.len()==3 {numbering("1)",n.last())}
    else if n.len()==4 {numbering("(1)",n.last())}
    else {numbering("1.",..n)}
  })
  show heading: it=>{
    set text(size:(16pt,13pt,11.5pt).at(it.level - 1,default:11.5pt),weight:"bold")
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:5pt)
    block(width:100%,sticky:true,above:if it.level==1 {0pt} else {line-gap+5pt},below:line-gap,align(if it.level==1 {center} else {left},it))
  }
  show heading.where(level:1):it=>{if it.numbering!=none {pagebreak(weak:true)};it}
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:"(1)",supplement:if english {[Equation]} else {[식]})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has(s("bibliography")) {
    pagebreak(weak:true)
    heading(words.bib,numbering:none)
    let entries=slots.at("bib_entries",default:())
    let manual=s("bib_manual")
    if has(manual) {manual}
    if entries.len()>0 {
      let arranged=entries.sorted(key:e=> if e.lang=="ko" {0} else if e.lang in ("zh","ja") {1} else {2})
      oni-bib-default(mode:"hanging",entries:arranged,hanging-indent:4em)
    }
  }
  if has(s("appendix")) {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {[#words.app #numbering("A",n.first())]} else {numbering("A.1",..n)}
    })
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1) { heading(words.app,numbering:none) }
    s("appendix")
  }
  if has(alt-abs) {pagebreak(weak:true);summary(alt-abs,lang-en:not english,main:false)}
}
