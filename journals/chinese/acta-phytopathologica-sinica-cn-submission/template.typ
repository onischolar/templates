#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let brief = get("article_kind") == "brief"
  let authors = meta.authors
  let allunits = authors.map(a => a.affiliation_list).flatten()
  let names = allunits.map(u => u.name).filter(n => n != "").dedup()
  let units = names.map(n => allunits.find(u => u.name == n))
  let author-list(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => {
    let who = if en { a.name_en } else { a.name }
    if en and a.name.match(regex("^[\\p{Han}·]+$")) != none {
      let p = who.split(" ")
      if p.len() > 1 { who = upper(p.first()) + " " + p.slice(1).join(" ") }
    }
    let ids = a.affiliation_list.map(u => names.position(n => n == u.name)).filter(n => n != none).dedup()
    let marks = if names.len() > 1 { ids.map(n => str(n + 1)).join(",") } else { "" }
    let symbols = (if a.at("corresponding", default: false) { "*" } else { "" }) + (if a.at("equal_contribution", default: false) { "#" } else { "" })
    [#who#if marks + symbols != "" { super(marks + symbols) }]
  })
  let unit-list(en: false) = units.enumerate().map(((i,u)) => {
    let who = if en { u.at("name_en", default: "") } else { u.name }
    if who != "" { [#if names.len() > 1 { super(str(i+1)) }#who] }
  }).filter(u => u != none)
  let plain(c) = block({ set par(first-line-indent: 0pt); c })
  let tag(k,c) = plain([#text(font: zh-sans, weight: "bold", k)#c])
  let notes = (
    if get("funding") != "" { [#text(font: zh-sans, weight: "bold")[基金项目：]#get("funding")] },
    if get("corresponding_info") != "" { [#text(font: zh-sans, weight: "bold")[通讯作者：]#get("corresponding_info")] },
    if get("first_author_info") != "" { [#text(font: zh-sans, weight: "bold")[第一作者：]#get("first_author_info")] },
  ).filter(n => n != none)
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper: "a4", margin: (x: 20mm, top: 25mm, bottom: 25mm), numbering: "1", number-align: center+bottom, footer-descent: 35%)
  set text(font: zh-serif, size:10.5pt, lang:"zh", top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:2em, justify:true, leading:9.5pt, spacing:9.5pt)
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:9.5pt, below:9.5pt, sticky:true)
  show heading.where(level:1): set text(font:zh-sans, size:12pt, weight:"bold")
  show heading.where(level:2): set text(font:zh-sans, size:10.5pt, weight:"bold")
  show heading.where(level:3): set text(font:zh-kai, size:10.5pt, weight:"regular")
  show heading.where(level:4): set heading(numbering:none)
  show heading.where(level:4): set text(font:zh-kai, size:10.5pt)
  show heading.where(level:5): set heading(numbering:none)
  set math.equation(numbering:"(1)", supplement:[式])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  // English captions follow the journal guide; Chinese prose uses Chinese references.
  show ref: r => context {
    let e = r.element
    if e != none and e.func() == figure and e.kind in (image, table) and e.numbering != none {
      let n = numbering(e.numbering, ..counter(figure.where(kind:e.kind)).at(e.location()))
      link(e.location(), if e.kind == table { [表~#n] } else { [图~#n] })
    } else { r }
  }
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt, leading:4pt, spacing:4pt, justify:false)
  show figure.caption:set text(font:zh-serif, size:10.5pt, weight:"bold")
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:it=>block(width:100%,align(center,it))
  set table(stroke:none, inset:(x:4pt,y:3pt), align:left+top)
  show table:set text(font:zh-serif, size:9pt)
  show table:set par(first-line-indent:0pt, leading:4pt, spacing:4pt)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not hd.children.any(c=>c.func()==table.hline){
      table(columns:t.columns, align:t.align, inset:t.inset, table.header(table.hline(stroke:.8pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1))
    }else{t}
  }
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt, leading:3pt, spacing:3pt)
  align(center,plain(text(font:zh-sans,size:22pt,weight:"bold",meta.title)))
  if named and authors.len()>0 {
    align(center,plain([#text(font:zh-kai,size:14pt,author-list().join[， ])#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}]))
    if notes.len()>0 {counter(footnote).update(0)}
    let us=unit-list()
    if us.len()>0 {align(center,plain(text(size:7.5pt,[(#us.join[； ])])))}
  }
  if not brief {
    if "abstract" in slots {tag([摘要：],slots.abstract)}
    if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  }
  {
    set text(font:latin-serif+zh-serif,lang:"en")
    let en=author-list(en:true)
    let eu=unit-list(en:true)
    if get("title_en")!="" or (named and en.len()>0) {
      plain([#if get("title_en")!="" {text(font:zh-sans,size:12pt,weight:"bold",get("title_en"))} #if named and en.len()>0 { en.join(", ") } #if named and eu.len()>0 {text(size:9pt,[(#eu.join[; ])])}])
    }
    if "abstract-en" in slots {tag([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  if get("classification")!="" or get("document_code")!="" {
    plain(text(size:9pt,[
      #if get("classification")!="" { [#text(font:zh-sans,weight:"bold")[中图分类号：]#get("classification")] }
      #if get("document_code")!="" { [#h(1em)#text(font:zh-sans,weight:"bold")[文献标识码：]#get("document_code")] }
    ]))
  }
  let prose(doc)={
    let items=if doc.has("children"){doc.children}else{(doc,)}
    let i=0
    while i < items.len(){
      let item=items.at(i)
      let h3=item.func()==heading and item.depth==3
      if h3 or (brief and item.func()==heading){
        let j=i+1
        if j < items.len() and items.at(j).func()==parbreak {j += 1}
        let first=items.at(j,default:none)
        if first!=none and first.func() not in (heading,figure,list,enum,table,math.equation,parbreak) {
          let p=()
          while j < items.len() and items.at(j).func() not in (parbreak,heading,figure,list,enum,table,math.equation){
            p.push(items.at(j))
            j += 1
          }
          block({
            set par(first-line-indent:0pt)
            if brief {set heading(numbering:none)}
            show heading:it=>context {
              set text(font:zh-kai,size:10.5pt,weight:"regular")
              [#if not brief and it.numbering!=none {counter(heading).display(it.numbering);h(1em)}#it.body#h(1em)]
            }
            box(item)
            p.join()
          })
          i=j
        }else{
          if brief {show heading:it=>block(it.body); item} else {item}
          i += 1
        }
      }else{
        if brief {set heading(numbering:none)}
        item
        i += 1
      }
    }
  }
  prose(slots.body)
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography not in (none,[]) or slots.at("bib_entries",default:()).len()>0{
    {
      show heading.where(level:1):set text(size:10.5pt)
      heading(numbering:none,level:1)[参考文献]
    }
    render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:2em)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {render-appendix(slots.appendix, bare:{heading(numbering:none)[附录]})}
}
