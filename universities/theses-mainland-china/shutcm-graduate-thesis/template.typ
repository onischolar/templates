#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let blind = meta.is_blind
  let private(k) = if blind { "" } else { g(k) }
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let degree = g("degree", d: "master")
  let doc = degree == "doctor"
  let cover-title = (if doc { "博士" } else { "硕士" }) + "学位论文"
  let layout = (paper: "a4", margin:(left:35mm,right:25mm,top:28mm,bottom:25mm), numbering:none)
  let main(l) = query(<shutcm-main>).any(x => x.location().page() <= l.page())
  let folio(l) = {
    let n = counter(page).at(l).first()
    if main(l) { str(n) } else { numbering("I", n) }
  }
  let centred(x, size: 18pt, family: zh-serif, weight: "bold") = align(center, block(width: 100%, {
    set text(font: family, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    x
  }))
  let nums(..args) = {
    let d = args.pos()
    if d.len() == 1 { [第 #d.first() 章] } else { numbering("1.1", ..d) }
  }
  let hprefix(hd) = if hd.numbering == none { [] } else {
    [#numbering(hd.numbering, ..counter(heading).at(hd.location()))#h(1em)]
  }
  set document(title: meta.title, author: names)
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  if not blind and g("cover_pdf") != "" {
    oni-embed-pdf-pages(g("cover_pdf"), pages: (1,))
  } else {
    page(..layout, header: none, footer: none, {
      set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
      set text(font: zh-fangsong, size: 16pt)
      v(12mm)
      if not blind { centred([上海中医药大学], size: 22pt, family: zh-sans) }
      v(9mm); centred(cover-title, size: 22pt, family: zh-sans); v(14mm)
      centred(meta.title, size: 26pt, family: zh-sans)
      if g("title_en") != "" { v(8pt); centred(g("title_en"), size: 26pt, family: latin-sans) }
      v(1fr)
      let fields = (
        ([作者姓名：], names.join("、")), ([学　　号：], private("student_id")),
        ([指导教师：], private("supervisor")), ([申请学位：], g("degree_name")),
        ([学科专业：], g("major")), ([专业代码：], g("major_code")),
        ([答辩日期：], private("defense_date")),
      )
      align(center, grid(columns:(35mm,85mm), row-gutter: 8pt, align:left+horizon,
        ..fields.map(((k,value)) => (k,block(width:100%,inset:(bottom:2pt),
          stroke:(bottom:.45pt),value))).flatten()))
      if private("date") != "" { v(14pt); centred(private("date"), size:16pt, family:zh-fangsong, weight:"regular") }
      v(8mm)
    })
  }
  if not blind {
    for k in ("declaration_pdf", "committee_pdf") {
      if g(k) != "" { oni-embed-pdf-pages(g(k), pages: range(1, int(g(k+"_pages", d:1))+1)) }
    }
  }
  let footer() = context centred(folio(here()), size: 12pt, family: latin-serif, weight: "regular")
  set page(..layout, header:none, footer: footer(), footer-descent: 2mm)
  counter(page).update(1)
  set heading(numbering: nums)
  show heading: hd => context {
    let lv = hd.level
    let sz = (16pt, 14pt, 13pt, 12pt).at(lv - 1, default: 12pt)
    block(width: 100%, above: if lv <= 2 {24pt} else {12pt}, below: if lv==1 {18pt} else {6pt}, sticky: true,
      if lv == 1 { centred([#hprefix(hd)#hd.body], size: sz, family: zh-sans) } else {
        set par(first-line-indent: 0pt, justify: false)
        text(font: zh-sans,size: sz, weight: "bold")[#hprefix(hd)#hd.body]
      })
  }
  let title(x, entry: true,source:none) = preserve-heading(source,heading(x, numbering: none, outlined: entry))
  if "abstract" in slots or "abstract-en" in slots {
    title([目录], entry: false)
    context for hd in query(heading).filter(x => x.outlined and x.level <= 3) {
      block(above: if hd.level == 1 {6pt} else {0pt},
        link(hd.location(), pad(left: (hd.level - 1) * 1em, {
          set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
          text(font: if hd.level==1 {zh-sans} else {zh-serif})[#hprefix(hd)#hd.body#box(width:1fr,repeat[.])#folio(hd.location())]
        })))
    }
    pagebreak(weak: true)
  }
  if "abstract" in slots {
    centred(meta.title, size:16pt, family:zh-sans); v(18pt)
    title([摘要], entry:false); slots.abstract
    if meta.keywords_list.len()>0 { block({set par(first-line-indent:0pt); [关键词：#meta.keywords_list.join("；")]}) }
    pagebreak(weak:true)
  }
  if "abstract-en" in slots {
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt,leading:5pt,spacing:22pt)
    if g("title_en")!="" { centred(g("title_en"),size:16pt,family:latin-sans);v(18pt) }
    centred([Abstract],size:16pt,family:latin-sans);v(18pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0 { block[Key Words: #meta.keywords_en_list.join("; ")] }
    pagebreak(weak:true)
  }
  if "symbols" in slots { title([符号与缩略语对照表],entry:false); slots.symbols; pagebreak(weak:true) }
  counter(page).update(1)
  [#metadata(none)<shutcm-main>]
  counter(heading).update(0)
  let levelone(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let roots = heading.where(level:1)
  let appendix(l)=query(<shutcm-app>).filter(m=>m.location().page() <= l.page()).at(-1,default:none)
  let group(l) = {
    let app=appendix(l)
    if app!=none { app.value } else {
      let h=query(roots).filter(k=>k.numbering!=none and k.location().page()<=l.page()).at(-1,default:none)
      if h==none{1}else{counter(heading).at(h.location()).first()}
    }
  }
  let object-number(sel,n)=context {
    let items=query(sel)
    let entry=items.at(n - 1,default:none)
    if entry==none{[1.#n]} else {
      let id=group(entry.location())
      [#id.#(items.slice(0,n).filter(e=>group(e.location())==id).len())]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  show figure.where(kind:image): set figure(supplement:[图],numbering:n=>object-number(fs,n))
  show figure.where(kind:table): set figure(supplement:[表],numbering:n=>object-number(ts,n))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): item=>{
    show table: it=>{
      let head=it.children.at(0,default:none)
      if head!=none and head.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:it.columns,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:.8pt))
      }else{it}
    }
    item
  }
  set table(stroke:none)
  show figure.caption: set align(center)
  show figure.caption: set text(size:11pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:[　])
  set math.equation(numbering:n=>[（#object-number(eq,n)）],number-align:end)
  if "introduction" in slots { let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[引言]}; slots.introduction; pagebreak(weak:true) }
  {
    show heading.where(level: 1): hd => {
      if hd.numbering != none { pagebreak(weak: true) }
      hd
    }
    slots.body
  }
  if "conclusion" in slots { pagebreak(weak:true); {
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[结论与展望] }; section-content
  } }
  if "innovations" in slots { pagebreak(weak:true); title([创新点]); slots.innovations }
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true); title([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:8.5pt,hanging-indent:2em)
  }
  if not blind and "acknowledgements" in slots {pagebreak(weak:true);title([致谢]);slots.acknowledgements}
  let app(n, label, source:none) = {
    pagebreak(weak:true)
    let id=numbering("A",n)
    [#metadata(id)<shutcm-app>]
    title(if label==[]{[附录 #id]}else{[附录 #id　#label]},source:source)
  }
  let n=0
  if "appendix" in slots {
    let xs=nodes(slots.appendix)
    let first=xs.position(levelone)
    if first==none{n+=1;app(n,[])}
    else if first>0{let intro=xs.slice(0,first);let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()};xs=anchor+(xs.at(first),)+intro+xs.slice(first + 1)}
    for x in xs { if levelone(x) { n+=1;app(n,x.body,source:x) } else { x } }
  }
  if "literature-review" in slots { n+=1;app(n,[文献综述]);slots.at("literature-review") }
  if not blind {
    if "resume" in slots { n+=1;app(n,[个人简历]);slots.resume }
    if "publications" in slots { n+=1;app(n,[在学期间取得的学术成果]);slots.publications }
  }
}
