#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let blind = meta.is_blind
  let private(k) = if blind { "" } else { g(k) }
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let layout = (paper:"a4",margin:(left:30mm,right:30mm,top:35mm,bottom:25mm),numbering:none)
  let main(l) = query(<usst-main>).any(x => x.location().page() <= l.page())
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
    if d.len() == 1 { [第#numbering("一",d.first())章] } else { numbering("1.1", ..d) }
  }
  let hprefix(hd) = if hd.numbering == none { [] } else {
    [#numbering(hd.numbering, ..counter(heading).at(hd.location()))#h(1em)]
  }
  set document(title: meta.title, author: names)
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  let leaf(c)=page(..layout,header:none,footer:none,c)
  leaf({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    [中图分类号：]; block(above:5pt,g("classification"))
    v(31mm); centred(meta.title,size:22pt,family:zh-sans)
    v(17mm); centred(g("major"),size:16pt)
    centred(g("study_mode"),size:16pt,weight:"regular")
    v(14mm); centred(names.join("、"),size:16pt,weight:"regular")
    centred(private("supervisor"),size:16pt,weight:"regular")
  })
  leaf({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(right,grid(columns:(auto,26mm),row-gutter:6pt,
      [学校代码：],if blind{[]}else{[10252]},[学　　号：],private("student_id")))
    v(30mm)
    centred(if blind{[硕士学位论文]}else{[上海理工大学硕士学位论文]},size:22pt,family:zh-sans)
    v(12mm); centred(meta.title,size:22pt,family:zh-sans)
    v(1fr)
    let fields=(([姓　　名],names.join("、")),([系　　别],private("school")),
      ([学位类别/领域],g("major")),([研究方向],g("research")),([指导教师],private("supervisor")))
    align(center,grid(columns:(36mm,85mm),row-gutter:8pt,align:left+horizon,
      ..fields.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),v))).flatten()))
    if private("date")!=""{v(15pt);centred([学位论文完成日期　#private("date")],size:14pt,weight:"regular")}
    v(6mm)
  })
  if g("title_en") != "" {
    leaf({
      set text(font:latin-serif,lang:"en")
      v(16mm); centred(upper(g("title_en")),size:18pt,family:latin-serif)
      v(16mm)
      if not blind {
        centred([by],size:13pt,family:latin-serif,weight:"regular")
        centred(g("author_en",d:names.join(", ")),size:13pt,family:latin-serif,weight:"regular")
      }
      v(21mm)
      centred(if blind{[A Thesis Submitted in Partial Fulfillment of the Requirements for the Degree of Master]}else{
        [A Thesis Submitted to University of Shanghai for Science & Technology in Partial Fulfillment of the Requirements for the Degree of Master]
      },size:13pt,family:latin-serif,weight:"regular")
      v(1fr)
      if not blind {
        if g("supervisor_en")!="" {
          centred([Under the Supervision of],size:13pt,family:latin-serif,weight:"regular")
          centred(g("supervisor_en"),size:13pt,family:latin-serif,weight:"regular")
        }
        v(18mm); centred([University of Shanghai for Science & Technology],size:13pt,family:latin-serif,weight:"regular")
        centred(g("date_en"),size:13pt,family:latin-serif,weight:"regular")
      }
    })
  }
  if not blind and g("declaration_pdf")!="" {
    oni-embed-pdf-pages(g("declaration_pdf"),pages:range(1,int(g("declaration_pages",d:2))+1))
  }
  let footer() = context centred(folio(here()), size: 10.5pt, family: latin-serif, weight: "regular")
  let band() = context {
    let l=here()
    let last=query(heading.where(level:1)).filter(x=>x.location().page()<=l.page()).at(-1,default:none)
    let m=query(<usst-main>).at(0,default:none)
    let first=query(<usst-front>).at(0,default:none)
    let anchor=if m!=none and m.location().page()<=l.page(){m}else{first}
    if anchor!=none and last!=none {
      let odd=calc.odd(l.page() - anchor.location().page() + 1)
      let text=if odd{[#hprefix(last)#last.body]}else if blind{[硕士学位论文]}else{[上海理工大学硕士学位论文]}
      centred(text,size:10.5pt,weight:"regular")
    }
  }
  set page(..layout,header:band(),header-ascent:13.5mm,footer:footer(),footer-descent:2mm)
  counter(page).update(1)
  [#metadata(none)<usst-front>]
  set heading(numbering: nums)
  show heading: hd => context {
    let lv = hd.level
    let sz = (18pt, 14pt, 12pt, 12pt).at(lv - 1, default: 12pt)
    block(width: 100%, above: if lv <= 2 {24pt} else {12pt}, below: if lv==1 {18pt} else {6pt}, sticky: true,
      if lv == 1 { centred([#hprefix(hd)#hd.body], size: sz, family: zh-sans) } else {
        set par(first-line-indent: 0pt, justify: false)
        set par(leading: 20pt - sz, spacing: 20pt - sz)
        text(font: zh-serif,size: sz, weight: "bold")[#hprefix(hd)#hd.body]
      })
  }
  let title(x, entry: true) = heading(x, numbering: none, outlined: entry)
  if "abstract" in slots {
    title([摘要],entry:false); slots.abstract
    if meta.keywords_list.len()>0{block({set par(first-line-indent:0pt);text(font:zh-serif,size:14pt,weight:"bold")[关键词：#meta.keywords_list.join("　")]})}
    pagebreak(weak:true)
  }
  if "abstract-en" in slots {
    set text(font:latin-serif,lang:"en")
    show heading: h => block(width:100%,above:24pt,below:18pt,sticky:true,centred(h.body,size:18pt,family:latin-serif))
    title([ABSTRACT],entry:false);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{block({set par(first-line-indent:0pt);text(font:latin-serif,size:14pt,weight:"bold")[Key Word: #meta.keywords_en_list.join(", ")]})}
    pagebreak(weak:true)
  }
  if "abstract" in slots or "abstract-en" in slots {
    title([目录],entry:false)
    context for hd in query(heading).filter(x=>x.outlined and x.level <= 3) {
      block(link(hd.location(),pad(left:(hd.level - 1)*1em,{
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        [#hprefix(hd)#hd.body#box(width:1fr,repeat[.])#folio(hd.location())]
      })))
    }
    pagebreak(weak:true)
  }
  counter(page).update(1)
  [#metadata(none)<usst-main>]
  counter(heading).update(0)
  let levelone(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let roots = heading.where(level:1)
  let appendix(l)=query(<usst-app>).filter(m=>m.location().page() <= l.page()).at(-1,default:none)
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
  show figure.caption: set text(size:12pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:[　])
  show figure.where(kind:image): set figure(gap:6pt)
  show figure.where(kind:table): set figure(gap:6pt)
  show figure.where(kind:image): set block(above:6pt,below:12pt)
  show figure.where(kind:table): set block(above:12pt,below:6pt)
  show table.cell: set text(size:10.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show math.equation.where(block:true): set block(above:6pt,below:6pt)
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
    if not section-titled { heading[结论] }; section-content
  } }
  if "symbols" in slots { pagebreak(weak:true);title([符号表]);slots.symbols }
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true); title([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:4pt,entry-spacing:7pt,hanging-indent:2em)
  }
  let app(n, label, old:none) = {
    pagebreak(weak:true)
    let id=numbering("A",n)
    [#metadata(id)<usst-app>]
    tagged-h(old,title(if label==[]{[附录 #id]}else{[附录 #id　#label]}))
  }
  let n=0
  if "appendix" in slots {
    let xs=nodes(slots.appendix);
      let k=xs.position(levelone);
      if k!=none{let p=xs.slice(0,k);
      let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);
      let a=if j==none{()}else{(p.at(j),)};
      let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};
      xs=a+(xs.at(k),)+intro+xs.slice(k+1)}
    if not xs.any(levelone){n+=1;app(n,[])}
    for x in xs { if levelone(x) { n+=1;app(n,x.body,old:x) } else { x } }
  }
  if not blind {
    if "publications" in slots {
      pagebreak(weak:true);title([在读期间公开发表的论文和承担科研项目及取得成果]);slots.publications
    }
    if "acknowledgements" in slots { pagebreak(weak:true);title([致谢]);slots.acknowledgements }
  }
}
