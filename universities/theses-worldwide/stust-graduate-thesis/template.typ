#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ], "")
  let english = m("language") == "english"
  let doctorate = m("degree") == "doctoral"
  let physical = m("edition") == "print"
  let serial = m("object_numbering") == "serial"
  let face = if english { latin-serif } else { if m("chinese_font") == "ming" { zh-serif } else { zh-kai } }
  let local-title = if english { m("title_zh") } else { m("title") }
  let foreign-title = if english { m("title") } else { m("title_en") }
  let own-name = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let supervisor = if meta.is_blind { "" } else { m("supervisor") }
  let degree-label = if english { if doctorate { "Doctoral Dissertation" } else { "Master’s Thesis" } } else { if doctorate { "博士學位論文" } else { "碩士學位論文" } }
  let cover-font = if english { latin-serif } else { zh-kai }
  let paper = (paper: "a4", margin: (left: 35mm, right: 25mm, top: 25mm, bottom: 27.5mm))
  let figure-no(n, app: false) = {
    if serial { str(n) }
    else if app { numbering("A.1", counter(heading).get().first(), n) }
    else { numbering("1.1", counter(heading).get().first(), n) }
  }
  show: oni-academic-defaults.with(continued: (page, last) => {
    if page == 0 { return none }
    let t = query(selector(figure.where(kind: table)).before(here())).last(default: none)
    if t == none { return none }
    let n = counter(figure.where(kind: table)).at(t.location()).first()
    let app = query(selector(<stust-appendices>).before(t.location())).len() > 0
    let num = if serial { str(n) } else { numbering(if app { "A.1" } else { "1.1" }, counter(heading).at(t.location()).first(), n) }
    block(width:100%, below:6pt, align(center, if english { [Table #num (continued)] } else { [表#num（接前頁）] }))
  })
  set document(title: m("title"), author: if own-name == "" { () } else { (own-name,) })
  set text(font: face, lang: if english { "en" } else { "zh" }, region: if english { "US" } else { "TW" }, size:12pt, top-edge:1em, bottom-edge:0pt)
  set par(justify:true, first-line-indent:(amount:if english { 2.5em } else { 2em },all:true),leading:6pt,spacing:24pt)
  let center-row(value, size: 18pt, font:cover-font) = {
    if has(value) {
      block(width:100%,{
        set text(font:font,size:size,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:size*.5,spacing:0pt)
        align(center,value)
      })
    }
  }
  let cover() = page(..paper, numbering:none,header:none,footer:none,{
    v(if english { 0pt } else { 48pt })
    center-row(if english { "Southern Taiwan University of Science and Technology" } else { "南臺科技大學" },size:if english { 24pt } else { 36pt })
    v(12pt)
    center-row(m("department"),size:24pt)
    v(8pt)
    center-row(degree-label,size:24pt)
    v(1.05fr)
    center-row(m("title"),size:if english {22pt}else{24pt})
    if not english and has(foreign-title) {
      v(5pt)
      center-row(foreign-title,size:20pt,font:latin-serif)
    }
    v(1.65fr)
    if own-name != "" { center-row(if english { [Graduate Student: #own-name] } else { [研 究 生：#own-name] }) }
    v(.62fr)
    if supervisor != "" { center-row(if english { [Advisor: #supervisor] } else { [指導教授：#supervisor] }) }
    v(.62fr)
    if m("date") != "" { center-row(m("date")) }
    v(4pt)
  })
  cover()
  let nodes(x) = if x.has("children") { x.children } else { (x,) }
  let full = (
    has(s("abstract")) or has(s("abstract-en")) or has(s("abstract-zh")) or has(s("approval")) or has(slots.body)
    or has(s("bibliography"))
    or has(s("appendix"))
    or has(s("bib_manual"))
    or (not meta.is_blind and (has(s("acknowledgements")) or has(s("vita"))))
  )
  if full {
    if physical { page(..paper,numbering:none,header:none,footer:none,[]) }
    cover()
    if not meta.is_blind and has(s("approval")) {
      page(..paper,numbering:none,header:none,footer:none,{
        set text(font:if english { latin-serif } else { zh-kai },size:14pt)
        set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:10pt)
        s("approval")
      })
    } else if not meta.is_blind and own-name != "" {
      page(..paper,numbering:none,header:none,footer:none,{
        center-row(if english { "Thesis Verification Form" } else { [南臺科技大學 #if doctorate {[博士論文]}else{[碩士論文]}] },size:24pt)
        v(1fr)
        center-row(m("title"),size:18pt)
        v(1fr)
        [#if english {[Graduate Student: ]}else{[研究生：]}#own-name]
        v(16pt)
        if english { [This thesis was reviewed and the oral examination was passed.] } else { [本論文業經審查及口試合格特此證明] }
        v(22pt)
        if english { [Examination Committee] } else { [論文考試委員] }
        for n in range(3) {
          v(12pt)
          line(length:70%,stroke:.5pt)
        }
        for item in ((if english { "Advisor" } else { "指導教授" },supervisor),(if english { "Director" } else { "所　長" },"")) {
          v(12pt)
          grid(columns:(32mm,1fr),align:left+top,item.first(),block(width:100%,below:3pt,{item.last();v(18pt);line(length:100%,stroke:.5pt)}))
        }
        v(1fr)
        center-row(m("approval_date"),size:14pt)
      })
    }
    let page-num(n) = context {
      set text(font:latin-serif,size:12pt)
      set par(first-line-indent:0pt)
      align(center,counter(page).display(n))
    }
    set page(..paper,numbering:"i",footer:page-num("i"),footer-descent:10pt,header:none)
    counter(page).update(3)
    let front(t, value, listed:true,font:face) = {
      show heading: h=>block(width:100%,sticky:true,above:10pt,below:28pt,{
        set text(font:font,size:20pt,weight:"bold")
        set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
        align(center,h.body)
      })
      heading(t,numbering:none,outlined:listed)
      set text(font:font)
      value
      pagebreak(weak:true)
    }
    let ab-zh = if english { s("abstract-zh") } else { if has(s("abstract")) { s("abstract") } else { s("abstract-zh") } }
    let ab-en = if english { if has(s("abstract")) { s("abstract") } else { s("abstract-en") } } else { s("abstract-en") }
    let ab-cn() = {
      if has(ab-zh) {
        if english and local-title != "" { center-row(local-title,size:18pt,font:zh-kai);v(14pt) }
        front(if english {[Chinese Abstract]} else {[摘　　要]},{
        ab-zh
        if not english and meta.keywords_list.len()>0 { block(width:100%,{ set par(first-line-indent:0pt); [*關鍵字：*#meta.keywords_list.join("、")] }) }
      },font:if m("chinese_font") == "ming" {zh-serif}else{zh-kai}) }
    }
    let ab-foreign() = {
      if has(ab-en) {
        if not english and foreign-title != "" { center-row(foreign-title,size:18pt,font:latin-serif);v(14pt) }
        front([ABSTRACT],{
        ab-en
        let kw = if english {meta.keywords_list} else {meta.keywords_en_list}
        if kw.len()>0 { block(width:100%,{set par(first-line-indent:0pt);[*Keywords: *#kw.join(", ")]}) }
      },font:latin-serif) }
    }
    if english { ab-foreign();ab-cn() } else { ab-cn();ab-foreign() }
    if not meta.is_blind and has(s("acknowledgements")) {front(if english {[Acknowledgements]}else{[致　謝]},s("acknowledgements"))}
    if nodes(slots.body).any(x=>x.func()==heading) {
      show outline.entry: it => link(it.element.location(),it.indented(it.prefix(),[
        #if english and it.element.func()==heading and it.element.level==1 and it.element.numbering!=none { upper(it.body()) } else {it.body()} #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context {
          let main=query(<stust-main>).first(default:none)
          numbering(if main!=none and it.element.location().page()>=main.location().page(){"1"}else{"i"},..counter(page).at(it.element.location()))
        }
      ]))
      front(if english {[Table of Contents]}else{[目　　次]},{
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:10pt)
        outline(title:none,depth:3,indent:1em)
      },listed:false)
      context if query(figure.where(kind:table)).filter(f=>f.outlined).len()>2 {
        front(if english {[List of Tables]}else{[表目錄]},outline(title:none,target:figure.where(kind:table)))
      }
      context if query(figure.where(kind:image)).filter(f=>f.outlined).len()>2 {
        front(if english {[List of Figures]}else{[圖目錄]},outline(title:none,target:figure.where(kind:image)))
      }
    }
    set page(..paper,numbering:"1",footer:page-num("1"),footer-descent:10pt,header:none)
    counter(page).update(1)
    [#metadata(none)<stust-main>]
    let reset() = {
      if not serial {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      }
      counter(math.equation).update(0)
    }
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1 {
        if english{[Chapter #a.first()]}else{[第#numbering("一",a.first())章]}
      } else { numbering("1.1",..a) }
    })
    show heading: h=>{
      let size=if h.level==1{20pt}else if h.level==2{18pt}else if h.level==3{16pt}else{14pt}
      if h.level==1 {pagebreak(weak:true);reset()}
      set text(font:face,size:size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
      block(width:100%,sticky:true,above:if h.level==1{0pt}else if h.level==2{42pt}else{24pt},below:if h.level==1{27pt}else{6pt},{
        if h.level==1 and english and h.numbering!=none {
          context align(center,[#counter(heading).display(h.numbering) \ #upper(h.body)])
        } else if h.level==1 { align(center,h) } else { align(left,h) }
      })
    }
    set figure(numbering:n=>figure-no(n),gap:6pt)
    show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
    show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
    show figure.caption:set text(font:face,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    set table(align:left+top,inset:5pt)
    show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    show table.cell:set text(font:face,size:11pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if english{[Equation]}else{[式]})
    show math.equation.where(block:true):set block(above:6pt,below:6pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    slots.body
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(if english{[References]}else{[參考文獻]},numbering:none)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if slots.bib_entries.len()>0 {
        if has(s("bib_manual")){s("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt,entry-spacing:6pt)
      } else if has(s("bibliography")) {
        render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:6pt)
      } else {s("bib_manual")}
    }
    if has(s("appendix")) {
      [#metadata(none)<stust-appendices>]
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#if english{[Appendix]}else{[附錄]} #numbering("A",a.first())]}else{numbering("A.1",..a)}
      })
      set figure(numbering:n=>figure-no(n,app:true))
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
      s("appendix")
    }
    if has(s("vita")) {heading(if english{[Author Biography]}else{[作者簡介]},numbering:none);s("vita")}
  }
}
