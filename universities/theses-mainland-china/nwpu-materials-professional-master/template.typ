#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let g(k, default: "") = meta.at(k, default: default)
  let personal(k) = if meta.is_blind { "" } else { g(k) }
  let author = if meta.is_blind { "" } else { meta.authors.map(a => a.name).join("、") }
  let hei = latin-serif.slice(0,5) + zh-sans.slice(3)
  let margins = (x: 25mm, y: 25.4mm)
  let print-mode = g("duplex_print") == true
  let fixed = "西北工业大学硕士学位论文"
  let title(s, size, font: zh-serif, weight: "regular") = align(center, text(font: font, size: size, weight: weight, s))
  let fresh() = pagebreak(weak: true, to: if print-mode { "odd" } else { none })
  let separate(p) = page(paper: "a4", margin: margins, header: none, footer: none, p)
  let mark(x) = place(top + left,{show heading: hide;heading(numbering: none, outlined: false, bookmarked: true,x)})
  set document(title: meta.title, author: if meta.is_blind { () } else { meta.authors.map(a => a.name) })
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 0.8em, bottom-edge: 0pt)
  set par(leading: 10.4pt, spacing: 10.4pt, justify: true, first-line-indent: (amount: 2em, all: true))
  let names(en: false, outer:false) = {
    let a = personal(if en { "adviser_in_en" } else { "adviser_in" })
    let b = personal(if en { "adviser_out_en" } else { "adviser_out" })
    if a != "" and b != "" { if outer and (a.len()>20 or b.len()>20){grid(columns:1,align:left+top,row-gutter:2pt,a,b)}else{grid(columns: (1fr,1fr), column-gutter: 1em, a,b)} }
    else if a != "" { a } else { b }
  }
  let cover-body = {
    mark([外封面])
    set par(justify: false, first-line-indent: 0pt)
    align(right,context {
      let fields=("10699",g("classification"),g("secret",default:"公开"),personal("student_id"))
      let w=calc.min(70mm,calc.max(22mm,..fields.map(x=>measure(text(size:10.5pt,x)).width+4.6pt)))
      let cell(x)=text(size:10.5pt,if measure(text(size:10.5pt,x)).width>w - 4.6pt{x.clusters().chunks(10).map(cs=>cs.join()).join(sym.zws)}else{x})
      table(columns:(25mm,w),stroke:.6pt,align:center,inset:(x:2.3pt,top:2.3pt,bottom:6.3pt),
        text(size:10.5pt)[学校代码],cell(fields.at(0)),text(size:10.5pt)[分类号],cell(fields.at(1)),
        text(size:10.5pt)[密级],cell(fields.at(2)),text(size:10.5pt)[学号],cell(fields.at(3)))
    })
    let long-cover=(personal("adviser_in").len()>20 and personal("adviser_out").len()>20) or (g("major").len()+personal("school").len()+meta.title.len()>150)
    if long-cover{v(219pt);v(1fr)}else{v(253pt)}
    grid(columns:(24mm,1fr),column-gutter:6pt,align:left+top,[题　目],align(left,block(width:100%,{
      text(meta.title,size:22pt,font:hei,weight:"bold")
      if g("subtitle")!=""{parbreak();text(g("subtitle"),size:16pt,font:hei)}
      line(length:100%,stroke:.7pt)
    })))
    v(24pt); align(center,text(size:16pt)[作　者　#author])
    v(if long-cover{0.15fr}else{1fr})
    align(center,block(width:126mm,text(size:16pt,grid(columns:(36mm,1fr),align:left+top,row-gutter:8pt,
      [专业领域], g("major"), [指导教师], names(outer:true), [培养单位], personal("school"), [申请日期], personal("application_date")))))
    v(20pt)
  }
  if personal("cover") != "" { oni-embed-pdf-pages(personal("cover"), pages:range(1,calc.max(1,calc.floor(g("cover_pages", default:1)))+1)) }
  else if not meta.is_blind{
    page(paper:"a4",margin:margins,header:none,footer:none,background:image("assets/cover.png",width:210mm,height:297mm,fit:"stretch"),cover-body)
  }else{
    separate({v(45mm);title([西北工业大学硕士学位论文],22pt,font:hei,weight:"bold");v(35pt);title(meta.title,22pt,font:hei,weight:"bold")})
  }
  separate({
    mark([中文题名页]); set par(first-line-indent: 0pt, justify: false, leading: 10pt)
    v(27mm); title([西 北 工 业 大 学], 22pt); v(8pt); title([硕 士 学 位 论 文], 22pt)
    v(1fr)
    align(center, block(width: 142mm, text(size: 16pt, grid(columns: (33mm, 1fr), row-gutter: 16pt,
      [题　　目：], meta.title, [专业领域：], g("major"), [作　　者：], author, [指导教师：], names(),
      ..(if personal("adviser_co") != "" { ([合作导师：], personal("adviser_co")) } else { () })))))
    v(1fr); title(personal("application_date"), 16pt, font: latin-serif); v(20mm)
  })
  if g("title_en") != "" or "abstract-en" in slots { separate({
    mark([English Title Page]); set text(font: latin-serif, size: 15pt, lang: "en")
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
    v(25mm); align(center, {
      text(size: 16pt)[Title: #g("title_en")]; v(25pt)
      [By]; linebreak(); personal("author_en"); v(18pt)
      [Under the Supervision of Professor]; linebreak(); names(en: true)
      if personal("adviser_co_en") != "" { v(12pt); [Co-supervisor: #personal("adviser_co_en")] }
      v(28pt); [A Dissertation Submitted to]; linebreak()
      [Northwestern Polytechnical University]; linebreak()
      [In Partial Fulfillment of The Requirement]; linebreak()
      [For The Degree of]; linebreak(); g("degree_en")
      v(32pt); [Xi’an P. R. China]; linebreak(); personal("exam_date_en")
    })
  }) }
  if personal("committee") != "" { oni-embed-pdf-pages(personal("committee"), pages:range(1,calc.max(1,calc.floor(g("committee_pages", default:1)))+1)) }
  let header-row(label) = align(center, {
    text(font: zh-serif,size:9pt,label); v(2pt)
    line(length: 100%, stroke: 1.25pt); v(0.75pt); line(length: 100%, stroke: 0.45pt)
  })
  let running(format) = context {
    let p = here().page()
    let tags = query(<nwpu-heading>).filter(x => x.location().page() <= p)
    let endtags = query(<nwpu-end>).filter(x => x.location().page() < p)
    if tags.len() > 0 and (endtags.len()==0 or tags.last().location().page() > endtags.last().location().page()) {
      let starts = query(<nwpu-arabic-start>).filter(x => x.location().page() <= p)
      let n = if format == "1" and starts.len() > 0 { p - starts.first().location().page() + 1 } else { counter(page).get().first() }
      header-row(if calc.odd(n) {tags.last().value} else {fixed})
    }
  }
  let folio(f) = context {
    let p = here().page()
    if query(<nwpu-end>).all(x => x.location().page() >= p) {
      align(center,text(font:latin-serif,size:9pt,counter(page).display(f)))
    }
  }
  let tag(label) = [#metadata(label) <nwpu-heading>]
  let stop-section() = [#metadata(none) <nwpu-end>]
  show heading: set text(font: hei, size: 12pt)
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 10pt, below: 5.6pt, sticky: true)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 22pt, below: 12pt)
  show heading.where(level: 2): set text(size: 14pt)
  let section(label, content, front: false) = {
    if front { pagebreak(weak: true) } else { fresh() }
    tag(label)
    heading(numbering: none, outlined: true, label); content
  }
  set page(paper: "a4", margin:margins, header-ascent: 4.8mm, footer-descent: 3mm, numbering: "I", header: running("I"), footer: folio("I"))
  counter(page).update(1)
  let keywords(label, words, sep, font: hei) = if words.len()>0 {
    v(20pt); text(font:font,label); h(0.4em); words.join(sep)
  }
  if "abstract" in slots { section([摘要], { slots.abstract; keywords([关键词：],meta.keywords_list,"；") }, front:true) }
  if "abstract-en" in slots {
    show heading: set text(font:latin-serif,weight:"bold")
    set text(font:latin-serif,lang:"en")
    section([Abstract], {slots.at("abstract-en");keywords([Keywords:],meta.keywords_en_list,"; ",font:latin-serif)}, front:true)
  }
  show outline.entry: set par(first-line-indent:0pt,leading:10.4pt)
  pagebreak(weak:true)
  tag([目录])
  heading(numbering:none,outlined:false,[目录])
  show outline.entry: it => link(it.element.location(),it.indented(it.prefix(),[
    #it.body()#h(0.4em)#box(width:1fr,repeat([…]))#h(0.4em)#it.page()
  ]))
  outline(title:none,depth:3,indent:n => (n - 1)*2em)
  fresh()
  set page(numbering:"1",header:running("1"),footer:folio("1"))
  counter(page).update(1); counter(heading).update(0)
  [#metadata(none) <nwpu-arabic-start>]
  let as-str(c) = if c.func()==text { c.at("text",default:"") }
    else { c.at("children",default:()).fold("",(a,b)=>a+as-str(b)) }
  let caption-data(c) = g("caption_details",default:(:)).at(as-str(c),default:(:))
  let citation(c) = {
    let v=caption-data(c).at("source",default:"")
    if v!="" { super(v) }
  }
  show figure.caption: c => {
    let source=caption-data(c.body).at("source",default:"")
    if source=="" { c }
    else { align(center,[#if c.numbering!=none { [#c.supplement#context c.counter.display(c.numbering)#h(0.5em)] }#c.body#citation(c.body)]) }
  }
  show figure: fig => {
    fig
    if fig.caption != none {
      for (i, n) in caption-data(fig.caption.body).at("notes",default:()).enumerate() {
        block(above:4pt,below:1pt,text(font:zh-serif,size:10.5pt)[附注#numbering("a",i+1)：#n])
      }
    }
  }
  show figure.where(kind:image): fig => {
    let d=if fig.caption==none {(:)}else{caption-data(fig.caption.body)}
    let profile=d.at("size",default:"")
    if profile!="" {
      let w=("small":66.7mm,"medium":90mm,"large":135mm).at(profile,default:66.7mm)
      align(center,block(width:w,fig))
    } else { fig }
  }
  show figure.caption: set align(center)
  show figure.caption: set text(font:zh-serif,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:0.25em)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt)
  set table(stroke:none,align:center+horizon)
  show figure.where(kind:table): fig => {
    show table: t => {
      let h=t.children.first()
      if t.children.any(x => x.func()==table.hline) { t }
      else if h.func()==table.header and fig.numbering!=none {
        let repeated=context if here().page()>fig.location().page() {block(width:100%,inset:(bottom:5pt),{
          let n=counter(figure.where(kind:table)).at(fig.location()).first()
          title([表#numbering(fig.numbering,n)（续）],10.5pt)
        })}
        let cols=range(t.columns.len()).map(_ => 1fr)
        table(columns:cols,align:t.align,table.header(table.cell(colspan:cols.len(),inset:0pt,repeated),
          table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      } else { t }
    }; fig
  }
  let render(doc, app:false) = {
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let main(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
    let put(s,i)={
      let n(x)=numbering(if app {"A-1"}else{"1-1"},i,x)
      show figure.where(kind:image):set figure(numbering:n,supplement:[图])
      show figure.where(kind:table):set figure(numbering:n,supplement:[表])
      set math.equation(numbering:x => [(#n(x))],supplement:[式])
      set heading(numbering:(..args)=>numbering(if app {"A.1"}else{"1.1"},i,..args.pos().slice(1)))
      s.join()
    }
    if app{
      let k=items.position(main)
      if k!=none{
        let last=items.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
        let at=if last!=none and items.at(last).func()==(context []).func(){last}else{k}
        items=items.slice(at,k)+(items.at(k),)+items.slice(0,at)+items.slice(k+1)
      }
    }
    let i=0;let part=()
    if app and not items.any(main) { i=1;counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);tag([附录A]);heading(numbering:none,[附录A]) }
    for x in items {
      if main(x){
        put(part,calc.max(i,1));part=();i+=1
        if i>1 {fresh()}
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        let label=if app{[附录#numbering("A",i)　#x.body]}else{[第#i#[]章　#x.body]}
        tag(label);labeled(heading(numbering:none,label),target:x.at("label",default:none))
        counter(heading).update((i,0))
      }else{part.push(x)}
    }
    put(part,calc.max(i,1))
  }
  render(slots.body)
  if slots.bibliography != none and slots.bibliography != [] { section([参考文献],render-bib(slots.bibliography,size:12pt,leading:10.4pt,entry-spacing:10.4pt)) }
  if "appendix" in slots {fresh();counter(heading).update(0);render(slots.appendix,app:true)}
  if not meta.is_blind {
    if "acknowledgements" in slots { section([致谢],slots.acknowledgements) }
    if "publications" in slots { section([在学期间取得的学术成果和参加科研情况],slots.publications) }
  }
  stop-section()
  if personal("declarations") != "" {oni-embed-pdf-pages(personal("declarations"),pages:range(1,calc.max(1,calc.floor(g("declaration_pages",default:1)))+1))}
  else if not meta.is_blind{page(paper:"a4",margin:0pt,header:none,footer:none,image("assets/declarations.pdf",width:210mm,height:297mm,fit:"stretch"))}
  if personal("back") != "" {oni-embed-pdf-pages(personal("back"),pages:range(1,calc.max(1,calc.floor(g("back_pages",default:1)))+1))}
  else if not meta.is_blind{page(paper:"a4",margin:0pt,header:none,footer:none,image("assets/back.jpg",width:210mm,height:297mm,fit:"stretch"))}
}
