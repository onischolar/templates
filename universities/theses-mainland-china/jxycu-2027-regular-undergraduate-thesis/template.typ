#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = { let v = meta.at(k, default: ""); if v == none { "" } else { v } }
  let s(k) = slots.at(k, default: [])
  let title = m("title")
  let blind = m("is_blind") == true
  let pitch = 25pt
  let leading = pitch - 12pt
  let humanities = m("heading_style") == "文科"
  let sans(body, size: 16pt, bold: true) = text(font: zh-sans, size: size, weight: if bold { "bold" } else { "regular" }, body)
  let noindent(body) = { set par(first-line-indent: 0pt, justify: false); body }
  let br() = pagebreak(weak: true)
  let note-prefix = "jxycu-endnote-"
  let signature(key) = if m(key) != "" { image("/" + m(key).trim("/", at:start)) }

  set document(title: title, author: if blind or m("author") == "" { () } else { (m("author"),) })
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 0.9em, bottom-edge: -0.1em)
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: (amount: 2em, all: true))
  set list(indent: 2em)
  set enum(indent: 2em)
  set page(paper: "a4", margin: (x: 30mm, top: 36mm, bottom: 25mm), header: none, footer: none)
  show raw.where(block: true): oni-raw-block
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => none
  show footnote: n => context {
    let i = query(footnote).position(x => x.location() == n.location())
    if i != none { super(link(label(note-prefix + str(i + 1)), numbering("①", i + 1))) }
  }
  let top-line(span, title, space: 54pt, post: 37pt) = {
    v(space, weak: false)
    align(center, noindent(span(title)))
    v(post, weak: false)
  }
  let inch(k, content, bold: false) = {
    set text(font: if bold { zh-sans } else { zh-kai }, size: if bold { 16pt } else { 14pt })
    set par(justify: false, first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
    block(width: 100%, align(center, [#content]))
  }
  if not blind {
    page(margin: (left: 38mm, right: 38mm, top: 0pt, bottom: 0pt),
      background: place(top + left, image("assets/front.jpg", width: 210mm)))[
      #set par(spacing: 0pt, leading: 0pt)
      #v(438pt)
      #let rows = (([论文题目], title), ([学　　院], m("school")), ([专　　业], m("major")),
        ([年　　级], m("grade")), ([姓　　名], m("author")), ([学　　号], m("student_id")),
        ([指导教师], m("supervisor")), ([校外导师], m("external_supervisor")))
      #let ruled(i, value) = block(width:100%, inset:(bottom:1.8pt), stroke:(bottom:0.65pt),
        inch(i, if value == "" { sym.zws } else { value }, bold:i==0))
      #let cover-row(i, field, value, min-height) = context grid(columns: (5.1em, 1fr), column-gutter: 0.45em,
        align: (left + top, center + top),
        block(height: min-height, noindent(sans(field, size: 14pt, bold:true))),
        if i >= 6 {
          grid(columns:(1.1fr, 4.1em, 1fr), column-gutter:0.3em,
            ruled(i,value), noindent(sans([职#h(0.65em)称],size:14pt)), ruled(i,m(if i==6 {"supervisor_rank"} else {"external_supervisor_rank"})))
        } else if i==0 {
          block[ #ruled(i,value)
            #if measure(block(width:210mm-76mm-5.55em,inch(i,value))).height < 25pt [#v(20pt)#line(length:100%,stroke:0.65pt)]
          ]
        } else { ruled(i,value) })
      #context {
        let available = 210mm - 76mm - 5.95em
        let extra = rows.enumerate().map(((i,r)) => calc.max(0pt, measure(block(width: available, inch(i,r.at(1),bold:i==0))).height - 30pt)).sum()
        let min-height = calc.max(24pt, 33.6pt - extra / 7)
        for (i,r) in rows.enumerate() { cover-row(i,r.first(),r.last(),if i == 0 { min-height + 34pt } else { min-height }) }
      }
      #v(1fr)
      #align(center, noindent(text(font: zh-kai, size: 14pt, [（#m("year") 年 #m("month") 月）])))
      #v(10pt)
      #align(center, noindent(text(font: zh-sans, size: 14pt)[宜春学院教务处制]))
      #v(29pt)
    ]
  }

  set page(numbering: "I", number-align: center, footer-descent: 6.5mm,
    footer: context align(center, noindent(text(size: 10.5pt, counter(page).display()))))
  counter(page).update(1)
  let decl(body) = {
    set text(size: 14pt, top-edge: 0.9em, bottom-edge: -0.1em)
    set par(leading: 24.6pt, spacing: 24.6pt, first-line-indent: (amount: 21pt, all: true))
    body
  }
  if not blind {
    align(center, noindent(text(size:14pt, weight:"bold")[宜 春 学 院]))
    v(12.5pt)
    align(center, noindent(text(size:18pt, weight:"bold")[学士学位论文原创性申明]))
    v(32pt)
    decl([本人郑重申明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式表明。本人完全意识到本申明的法律责任，其后果由本人承担。])
    v(43pt)
    noindent(text(size:14pt)[#h(262pt)作者签名：#signature("originality_signature")])
    v(36pt)
    noindent(text(size:14pt)[#h(262pt)日期：#m("originality_date")])
    br()
    align(center, noindent(text(size:18pt, weight:"bold")[学位论文版权使用授权书]))
    v(32pt)
    decl([本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权宜春学院可以将本论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。])
    v(33pt)
    noindent(text(size:14pt)[作者签名：#signature("authorization_author") #h(99pt) 日期：#m("authorization_author_date")])
    v(37pt)
    noindent(text(size:14pt)[导师签名：#signature("authorization_supervisor") #h(99pt) 日期：#m("authorization_supervisor_date")])
    br()
  }
  let abstract(k, fallback, title, span, key, keylabel, kspan) = {
    let body = slots.at(k, default: m(fallback))
    if body not in ("", [], none) {
      top-line(span, title, space: 36pt, post: 36pt)
      body
      if m(key) != "" {
        let words = m(key)
        let separator = if k == "abstract" { "；" } else { "; " }
        if ";" not in words and "；" not in words { words = words.split(", ").join(separator) }
        v(pitch)
        noindent(kspan(keylabel) + words)
      }
      br()
    }
  }
  abstract("abstract", "abstract", [摘#h(2em)要], sans, "keywords", [关键词：], x=>sans(x,size:12pt))
  abstract("abstract-en", "abstract_en", [Abstract], x=>text(font:latin-serif,size:16pt,x),
    "keywords_en", [Key words: ], x=>text(font:latin-serif,weight:"bold",x))

  show outline.entry: set par(first-line-indent: 0pt, justify: false)
  if m("toc") != false {
    top-line(sans, [目#h(2em)录])
    outline(title: none, depth: 3, indent: 1em)
    br()
  }
  if "symbols" in slots and s("symbols") != [] {
    top-line(sans,[主要符号])
    s("symbols")
    br()
  }

  let style(..ns) = {
    let vals = ns.pos()
    let level = vals.len()
    let n = vals.last()
    if level > 3 { if level == 4 { numbering("（1）", n) } else { numbering("a）", n) } }
    else if not humanities { vals.map(str).join(".") }
    else if level == 1 { numbering("一、", n) }
    else if level == 2 { numbering("（一）", n) }
    else { str(n) }
  }
  set heading(numbering: style)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 0.2em, spacing: 0.2em)
  show heading: set text(font: zh-sans, weight: "bold", size: 12pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 21pt, below: 21pt)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set block(above: 33pt, below: 33pt)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): it => {
    br()
    v(54pt, weak: false)
    align(center, it)
    v(37pt, weak: false)
  }
  set figure(gap: 0.5em)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(spacing: 0.5 * pitch)
  show figure.caption: set text(size: 12pt, font: zh-sans)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show table: it => {
    let h=it.children.at(0,default:none)
    if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
      table(columns:it.columns,align:it.align,inset:it.inset,stroke:none,
        table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),
        ..it.children.slice(1),table.hline(stroke:1.5pt))
    }else{it}
  }
  set table(stroke: (x,y)=>(top:if y==0 {1.5pt} else {none},bottom:if y==0 {1pt} else {none}),
    columns: (1fr,), inset: (x:0.5em,y:0.35em), align: center + horizon)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  show math.equation.where(block: true): set block(spacing:0.5*pitch)
  set math.equation(number-align: right+horizon)
  set page(numbering: "1")
  counter(page).update(1)
  let chapters(doc, appendix:false) = {
    let lead = if appendix { "附录" } else { "" }
    let compose(items) = if items.len() > 0 { context {
      let n = counter(heading).get().first()
      let num(k) = if appendix{numbering("A-1",n,k)}else{str(n)+"-"+str(k)}
      show figure.where(kind:image): set figure(supplement:[图],numbering:num)
      show figure.where(kind:table): set figure(supplement:[表],numbering:num)
      set math.equation(numbering:k=>[(#num(k))],supplement:[式])
      items.join()
    }}
    let items = ()
    if appendix { counter(heading).update(0) }
    set heading(numbering:if appendix { (..ns)=>if ns.pos().len()==1{"附录 "+numbering("A",ns.pos().first())+" "}else{numbering("A.1",..ns.pos())} } else { style })
    let all=if doc.func()==[].func(){doc.children}else{(doc,)}
    let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
    let k=all.position(root)
    let all=if appendix {
      if k==none {(heading([]),)+all}
      else if k>0 {
        let pre=all.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(all.at(k),)+pre+all.slice(k+1)
      }else{all}
    }else{all}
    for el in all {
      if root(el) {
        compose(items)
        items=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        el
      } else {items.push(el)}
    }
    compose(items)
  }
  chapters(s("body"))
  let section(title, content) = { heading(numbering:none,title);content }
  if s("bibliography") not in ([], none) {
    section([参考文献], noindent(render-bib(s("bibliography"), size:12pt, entry-spacing:leading)))
  }
  if s("appendix") not in ([], none) {
    chapters(s("appendix"),appendix:true)
  }
  if not blind and s("acknowledgements") not in ([], none) { section([致#h(2em)谢], s("acknowledgements")) }
  context {
    let notes = query(footnote)
    if notes.len() > 0 {
      section([注释], {
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
        for (i,n) in notes.enumerate() {
          [#metadata(none)#label(note-prefix+str(i+1))#link(n.location(),numbering("①",i+1))#h(0.5em)#n.body]
          parbreak()
        }
      })
    }
  }
  if not blind {
    page(margin: 0pt, numbering: none, header: none, footer: none,
      background:place(top+left,image("assets/back.jpg",width:210mm,height:297mm,fit:"stretch")))[#sym.zws]
  }
}
