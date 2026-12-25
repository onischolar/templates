#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let private(k) = if meta.is_blind { "" } else { get(k) }
  let hide-name = meta.is_blind and get("suppress_brand") == true
  let author = if meta.is_blind { "" } else { meta.authors.map(a => a.name).join("、") }
  let school = if hide-name { "" } else { "北京航空航天大学" }; let print-ed = get("print_edition") == true
  let humanities = get("humanities") == true
  let hei = latin-serif.slice(0, 5) + zh-sans.slice(3); let thesis = "博士学位论文"
  let results = "攻读博士学位期间取得的研究成果"
  let flatten(c) = if c.func() == text { c.at("text", default: "") } else {
    c.at("children", default: ()).fold("", (prefix, child) => prefix + flatten(child))
  }
  let mark(title, listed: false) = place(top + left, { show heading: hide; heading(numbering: none, outlined: listed, bookmarked: true, title) })
  let center-text(body, size, font: hei, weight: "regular") = align(center, text(font: font, size: size, weight: weight, body))
  let front(body, top: 25mm, bottom: 25mm) = {
    page(paper: "a4", margin: (x: 25mm, top: top, bottom: bottom), header: none, footer: none, body)
    if print-ed { page(paper: "a4", margin: 0pt, header: none, footer: none, []) }
  }
  let mount(path, pages, front-matter: false) = for n in pages {
    page(margin: 0pt, header: none, footer: none, image("/" + path, page: n, width: 100%, height: 100%))
    if front-matter and print-ed { page(margin: 0pt, header: none, footer: none, []) }
  }
  let identifiers() = {
    let no = private("student_id")
    set text(size: 10.5pt, font: hei, weight: "bold")
    set par(leading: 5.25pt)
    let row(k, v) = if v != "" or meta.is_blind { [#box(width: 5em)[#k]：#v] } else { [] }
    v(2.5pt); row([中图分类号], get("clc")); parbreak()
    v(5pt); row([论 文 编 号], if no != "" { if no.starts-with("10006") { no } else { "10006" + no } }); parbreak()
    v(5pt); if get("security") != "" { row([密　　　级], get("security") + if get("security_until") != "" { "★" + get("security_until") } else { "" }) }
  }
  set document(title: meta.title, author: if meta.is_blind { () } else { meta.authors.map(a => a.name) })
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 8.4pt, spacing: 8.4pt, first-line-indent: (amount: 2em, all: true))
  if private("cover_pdf") != "" { mount(private("cover_pdf"), get("cover_pages", default: (1,)), front-matter: true) }
  else { front(context {
    mark([中文封面]); set par(first-line-indent: 0pt, justify: false); set block(spacing: 0pt)
    block(height: 35mm, identifiers())
    if school != "" and get("preprinted_cover") != true { align(center, image("assets/wordmark.png", width: 63mm)) }
    else { v(10.55mm) }
    v(4.45mm)
    if get("preprinted_cover") != true or meta.is_blind { align(center, image("assets/academic-doctor-degree-title.png", width: 90mm)) }
    else { v(15.24mm) }
    let print-title(s) = text(font: zh-serif, size: 32pt, weight: "bold", s)
    let long = measure(print-title(meta.title), width: 160mm).height > 32pt
    v(96pt); align(center, { set par(leading: 22.4pt); print-title(meta.title)
      if get("subtitle") != "" { linebreak(); print-title([——#get("subtitle")]) }
    })
    v(if long or get("subtitle") != "" { 48pt } else { 96pt })
    pad(left: 8 * 14pt, {
      set text(font: hei, size: 14pt); set par(leading: 9.8pt, spacing: 9.8pt)
      for (label, value) in (("作者姓名", author), ("学科专业", get("discipline")), ("指导教师", private("supervisor")),
        ("副指导教师", private("co_supervisor")), ("校外合作指导教师", private("external_supervisor")), ("培养学院", private("school"))) {
        if value != "" or (meta.is_blind and ("作者姓名", "指导教师").contains(label)) { block(above: 2.5pt, below: 2.5pt)[#label：#value] }
      }
    })
  }) }
  if get("title_en") != "" or "abstract-en" in slots { front({
    mark([English Cover]); set text(font: latin-serif, lang: "en")
    set par(first-line-indent: 0pt, justify: false, leading: 0.2em)
    if get("title_en") != "" { center-text(get("title_en"), 18pt, font: latin-serif, weight: "bold") }
    v(57pt); center-text([Doctor of Philosophy], 14pt, font: latin-serif); v(114pt)
    let advisers = ("supervisor_en", "co_supervisor_en", "external_supervisor_en").map(private)
    pad(left: 40mm, text(size: 15pt, weight: "bold", {
      [Candidate: #private("author_en")]; parbreak(); v(15pt)
      [Supervisor: #advisers.first()]
      for a in advisers.slice(1).filter(x => x != "") { linebreak(); [Supervisor: #a] }
    }))
    v(calc.max(0, 10 - advisers.slice(1).filter(x => x != "").len()) * 15pt)
    if private("school_en") != "" { center-text(private("school_en"), 15pt, font: latin-serif) }
  }, top: 65mm, bottom: 30mm) }
  front({
    mark([题名页]); set par(first-line-indent: 0pt, justify: false)
    identifiers(); v(44pt); center-text([博士　　学位　　论文], 18pt); v(32pt)
    center-text(meta.title, 24pt, weight: "bold")
    if get("subtitle") != "" { center-text([——#get("subtitle")], 24pt, weight: "bold") }
    v(30pt)
    let row(a, b, c: "", d: "") = ([#a：#b], if c != "" { [#c：#d] } else { [] })
    grid(columns: (20em, 1fr), row-gutter: 9.6pt,
      ..row("作者姓名", author, c: "申请学位类别", d: get("degree_zh")),
      ..row("指导教师姓名", private("supervisor"), c: "职称", d: private("supervisor_title")),
      ..row("学科专业", get("discipline"), c: "研究方向", d: get("research")),
      ..row("一级学科", get("primary_discipline"), c: "学科方向", d: get("track")),
      ..row("学习时间", private("study_from"), c: "至", d: private("study_to")),
      ..row("论文提交日期", private("submission_date"), c: "论文答辩日期", d: private("defence_date")),
      ..row("学位授予单位", school, c: "论文授予日期", d: private("degree_date")))
  })
  if private("statement_pdf") != "" { mount(private("statement_pdf"), get("statement_pages", default: (1,)), front-matter: true) }
  else {
    let declaration(title, slot) = {
      center-text(title, 16pt); v(18pt)
      if not meta.is_blind {
        set text(font:zh-serif,size:12pt); set par(leading:8.4pt,spacing:8.4pt,first-line-indent:(amount:24pt,all:true))
        if slots.at(slot,default:[])!=[]{slots.at(slot)}
        else if slot=="declaration"{
          [本人郑重声明：所呈交的论文是本人在指导教师指导下独立进行研究工作所取得的成果，论文中有关资料和数据是实事求是的。尽我所知，除文中已经加以标注和致谢外，本论文不包含其他人已经发表或撰写的研究成果，也不包含本人或他人为获得北京航空航天大学或其它教育机构的学位或学历证书而使用过的材料。与我一同工作的同志对研究所做的任何贡献均已在论文中作出了明确的说明。]
          parbreak();[若有不实之处，本人愿意承担相关法律责任。]
          v(12pt);align(right,[学位论文作者签名：　　　　　　　日期：　　年　月　日])
        }else{
          [本人完全同意北京航空航天大学有权使用本学位论文（包括但不限于其印刷版和电子版），使用方式包括但不限于：保留学位论文，按规定向国家有关部门（机构）送交学位论文，以学术交流为目的赠送和交换学位论文，允许学位论文被查阅、借阅和复印，将学位论文的全部或部分内容编入有关数据库进行检索，采用影印、缩印或其他复制手段保存学位论文。]
          parbreak();[保密学位论文在解密后的使用授权同上。]
          v(12pt);align(right,[学位论文作者签名：　　　　　　　日期：　　年　月　日]); v(6pt);align(right,[指导教师签名：　　　　　　　　　日期：　　年　月　日])
        }
      }
    }
    front({
      mark([独创性声明和使用授权书])
      declaration([关于学位论文的独创性声明], "declaration"); v(32pt)
      declaration([学位论文使用授权书], "authorization")
    })
  }
  show heading: set text(font: hei, weight: "regular")
  show heading: set par(justify: false, first-line-indent: 0pt, leading: 0.2em)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading: set block(above: 0.5em, below: 0.5em, sticky: true)
  show link: it => {
    show regex("\\[[0-9]+(?::[0-9]+(?:[-–][0-9]+)?)?\\]"): hit => {
      let raw = hit.text
      let m = raw.match(regex("^\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]$"))
      super(text(font: latin-serif, if m == none { raw } else { "[" + m.captures.first() + "]" + m.captures.last() }))
    }
    it
  }
  set footnote(numbering: n => context {
    let q = query(footnote)
    if n > 0 and n <= q.len() {
      let p = q.at(n - 1).location().page()
      numbering("①", q.slice(0, n).filter(x => x.location().page() == p).len())
    } else { numbering("①", n) }
  })
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(leading: 1.8pt, spacing: 1.8pt, hanging-indent: 1.5em, first-line-indent: 0pt, justify: true)
  set footnote.entry(indent: 0pt, gap: 0.5em)
  let section(title, body, listed: true) = {
    pagebreak(weak: true); heading(numbering: none, outlined: listed, bookmarked: true, title); body
  }
  let folio(n) = context align(center, text(font: latin-serif, size: 10.5pt, counter(page).display(n)))
  set page(paper: "a4", margin: 25mm, header: none, numbering: "I", footer: folio("I"), header-ascent: 10mm, footer-descent: 10mm)
  counter(page).update(1)
  let abstract-section(title, slot, keys, label, en: false) = if slot in slots {
    set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
    show heading: set text(font: if en { latin-serif } else { hei }, weight: "bold")
    section(title, {
      v(20.75pt); if en { set par(first-line-indent: 0pt, spacing: 13.4pt); slots.at(slot) } else { slots.at(slot) }
      if keys.len() > 0 {
        set par(first-line-indent: 0pt); text(font: if en { latin-serif } else { hei })[#strong(label)#keys.join(if en { ", " } else { "，" })]
      }
    }, listed: false)
  }
  abstract-section([摘　　要], "abstract", meta.keywords_list, [关键词：])
  abstract-section([Abstract], "abstract-en", meta.keywords_en_list.map(k => upper(k.first()) + k.slice(1)), [Keywords: ], en: true)
  show outline.entry: set par(first-line-indent: 0pt, leading: 8.4pt)
  show outline.entry: it => {
    let lvl = it.level
    let face = if lvl == 1 { hei } else { zh-serif }
    let size = if lvl >= 3 { 10.5pt } else { 12pt }
    if lvl == 1 { v(6pt) }
    link(it.element.location(), it.indented(it.prefix(), [
      #text(font: face, size: size, it.body())#h(0.4em)#box(width: 1fr, text(size: 12pt, it.fill))#h(0.4em)#text(size: 12pt, it.page())
    ]))
  }
  {
    show heading.where(level: 1): set text(size: 18pt, weight: "bold")
    section([目　　录], outline(title: none, depth: 3, indent: n => (n - 1) * 12pt), listed: false)
  }
  let lof(kind) = outline(title: none, target: figure.where(kind: kind), indent: 0pt)
  let lists = get("illustration_lists")
  if lists == "combined" { section([插图和附表清单], { lof(image); lof(table) }, listed: false) }
  if lists == "separate" or lists == "figures" { section([插图清单], lof(image), listed: false) }
  if lists == "separate" or lists == "tables" { section([附表清单], lof(table), listed: false) }
  for (k, title) in (("symbols", [主要符号表]), ("abbreviations", [缩略语说明])) {
    if k in slots { section(title, slots.at(k), listed: false) }
  }
  pagebreak(weak: true, to: if print-ed { "odd" } else { none })
  let section-name(h) = if h.numbering == none { h.body } else { numbering(h.numbering, ..counter(heading).at(h.location())) + h.body }
  let running = context {
    let p = here().page()
    let start = query(<buaa-body>).first().location().page()
    let roots = query(heading.where(level: 1)).filter(h => h.location().page() >= start and h.location().page() <= p)
    let label = if roots.len() > 0 {
      let h = roots.last()
      if flatten(h.body).match(regex("^(第.+章|[一二三四五六七八九十]+、)")) != none and calc.odd(counter(page).get().first()) { school + thesis } else { section-name(h) }
    } else { school + thesis }
    align(center, text(font: zh-serif, size: 9pt, label))
  }
  set page(numbering: "1", footer: folio("1"), header: running)
  counter(page).update(1); counter(heading).update(0)
  [#metadata(none) <buaa-body>]
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show figure.caption: set align(center); set figure.caption(separator: h(0.5em))
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.2em)
  show figure.caption.where(kind: table): set block(above: 12pt, below: 6pt)
  show figure.caption.where(kind: image): set block(above: 6pt, below: 12pt)
  let detail(c) = get("caption_details", default: (:)).at(flatten(c), default: (:))
  show figure.caption: it => block(width:100%,sticky:it.position==top, {
    it
    let en = detail(it.body).at("en", default: "")
    if en != "" and it.numbering != none {
      linebreak()
      text(font: latin-serif)[#if it.kind == table [Table] else [Fig.] #context it.counter.display(it.numbering)#h(0.5em)#en]
    }
  })
  set table(stroke: none, inset: (y: 3pt, x: 4pt), align: center + horizon)
  show table: set text(font: zh-serif, size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 2.1pt)
  show figure.where(kind: table): item => {
    show table: t => {
      let h = t.children.first()
      let already = t.children.any(x => x.func() == table.hline)
      if already { t }
      else if h.func() == table.header and item.caption != none and item.numbering != none {
        let continuation = context {
          if here().page() != item.location().page() {
            let n = counter(figure.where(kind: table)).at(item.location()).first()
            block(width:100%,inset:(bottom:5pt),center-text([表#numbering(item.numbering, n) #item.caption.body（续）], 10.5pt, font: zh-serif, weight: "bold"))
          }
        }
        table(columns: t.columns, align: t.align,
          table.header(table.cell(colspan: t.columns.len(), inset: 0pt, continuation), table.hline(stroke: 1.5pt), ..h.children, table.hline(stroke: 1pt)),
          ..t.children.slice(1), table.hline(stroke: 1.5pt))
      } else { table(columns: t.columns, align: t.align, table.hline(stroke: 1.5pt), ..t.children, table.hline(stroke: 1.5pt)) }
    }; item
  }
  show figure: it => {
    it
    if it.caption != none {
      let d = detail(it.caption.body)
      for (i, note) in d.at("notes", default: ()).enumerate() { block(above: 6pt, below: 12pt, text(size: 10.5pt)[附注#numbering("a", i + 1)：#note]) }
      if "source" in d { block(above: 6pt, below: 12pt, text(size: 9pt)[资料来源：#d.source]) }
    }
  }
  show math.equation: set text(size: 12pt)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  show math.equation.where(block: true): set align(left) if get("equation_indent") == true
  show math.equation.where(block: true): set block(inset: (left: 24pt)) if get("equation_indent") == true
  let original-heading(x,body,level:none,numbering:none)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-depth=fields.remove("depth",default:none)
    let old-body=fields.remove("body")
    fields.insert("level",if level==none{x.depth}else{level})
    fields.insert("numbering",numbering)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  let render(doc, appendix: false) = {
    let nodes = if doc.func() == [].func() { doc.children } else { (doc,) }
    let chapter(x) = x.func() == heading and x.at("depth", default: 1) == 1 and x.at("outlined", default: true);
      if appendix and nodes.any(chapter){let k=nodes.position(chapter);
      let p=nodes.slice(0,k);let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);
      let a=if j==none{()}else{(p.at(j),)};let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};
      nodes=a+(nodes.at(k),)+intro+nodes.slice(k+1)}
    let piece(content, i) = {
      let n(x) = if appendix { numbering("A.1", i, x) } else { numbering("1.1", i, x) }
      show figure.where(kind: image): set figure(numbering: n, supplement: [图])
      show figure.where(kind: table): set figure(numbering: n, supplement: [表])
      set math.equation(numbering: x => if appendix { [(#numbering("A1", i, x))] } else { [(#n(x))] }, supplement: [式])
      set heading(numbering: (..args) => {
        let ns = args.pos()
        if not humanities or appendix { [#numbering(if appendix { "A.1" } else { "1.1" }, i, ..ns.slice(1))　] }
        else if ns.len() == 2 { [（#numbering("一", ns.last())）] }
        else if ns.len() == 3 { [#ns.last()、] } else { [（#ns.last()）] }
      })
      content.join()
    }
    let i = 0; let pending = ()
    let reset() = { counter(figure.where(kind: image)).update(0); counter(figure.where(kind: table)).update(0); counter(math.equation).update(0) }
    if appendix and not nodes.any(chapter) { heading(numbering: none, [附录A]); i = 1; reset() }
    for x in nodes {
      if chapter(x) {
        piece(pending, calc.max(1, i)); pending = (); i += 1
        pagebreak(weak: true); reset()
        original-heading(x, if appendix { [附录#numbering("A", i)　#x.body] }
          else if humanities { [#numbering("一", i)、#x.body] } else { [第#numbering("一", i)章　#x.body] })
      } else { pending.push(x) }
    }
    piece(pending, calc.max(1, i))
  }
  render(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 7.6pt, entry-spacing: 3pt, hanging-indent: 2em))
  }
  if "appendix" in slots { pagebreak(weak: true); counter(heading).update(0); render(slots.appendix, appendix: true) }
  if not meta.is_blind {
    if "publications" in slots or "research-projects" in slots or get("no_results") == true {
      section(results, {
        if get("no_results") == true { [无] }
        else {
          if "publications" in slots { heading(level: 2, numbering: none, outlined: false, [攻读博士学位期间取得的创新成果]); slots.publications }
          if "research-projects" in slots { heading(level: 2, numbering: none, outlined: false, [攻读博士学位期间参与的主要科研工作]); slots.at("research-projects") }
        }
      })
    }
    for (k, title) in (("acknowledgements", [致谢]), ("biography", [作者简介])) {
      if k in slots { section(title, slots.at(k)) }
    }
    if private("decision_pdf") != "" { mount(private("decision_pdf"), get("decision_pages", default: (1,))) }
    if "other-materials" in slots { section([其他材料], slots.at("other-materials")) }
  } else if "blind_publications" in meta {
    section(results, {
      for e in meta.blind_publications {
        par(e.at("journal", default: "") + "　" + str(e.at("year", default: "")) + "　" + str(e.at("volume", default: "")) + "(" + str(e.at("issue", default: "")) + ")　作者排序：" + str(e.at("rank", default: "")))
      }
    })
  }
}
