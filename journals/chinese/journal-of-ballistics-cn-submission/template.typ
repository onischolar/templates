#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let named = not meta.is_blind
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
    if get("advisor_info") != "" { [#text(font: zh-sans, weight: "bold")[导师简介：]#get("advisor_info")] },
    if get("first_author_info") != "" { [#text(font: zh-sans, weight: "bold")[作者简介：]#get("first_author_info")] },
  ).filter(n => n != none)
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper: "a4", margin: (x: 20mm, top: 25mm, bottom: 25mm), numbering: "1", number-align: center+bottom, footer-descent: 35%)
  set text(font: zh-serif, size:10.5pt, lang:"zh", top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:2em, justify:true, leading:5pt, spacing:5pt)
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:5pt, below:5pt, sticky:true)
  show heading.where(level:1): set text(font:zh-sans, size:12pt, weight:"bold")
  show heading.where(level:2): set text(font:zh-sans, size:10.5pt, weight:"bold")
  show heading.where(level:3): set text(font:zh-kai, size:10.5pt, weight:"regular")
  show heading.where(level:4): set heading(numbering:none)
  show heading.where(level:4): set text(font:zh-kai, size:10.5pt)
  show heading.where(level:5): set heading(numbering:none)
  set math.equation(numbering:"(1)", supplement:[式])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt, leading:4pt, spacing:4pt, justify:false)
  show figure.caption:set text(font:zh-serif, size:9pt, weight:"regular")
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:it=>block(width:100%,align(center,it))
  // Bilingual captions retain the native figure counter; table translation precedes the grid.
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align {
      let first=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if first.starts-with("("){b}else{context block(width:100%,align(center,text(size:9pt,lang:"en")[Fig. #f.caption.counter.display(f.numbering) #b.body]))}
    }else{b}
    f
  }
  show figure.where(kind:table):f=>{
    let c=f.body.at("children",default:())
    if f.caption!=none and c.len()==2 and c.first().func()==table{
      let n=context f.caption.counter.display(f.numbering)
      block(breakable:true,{
        f.caption
        {set figure.caption(position:top);show block.where(above:.35em):b=>if b.body.func()!=align {block(width:100%,sticky:true,above:2pt,align(center,text(size:9pt,lang:"en")[Table #n #b.body]))};c.last()}
        c.first()
        {set figure.caption(position:top);show block.where(above:.35em):b=>if b.body.func()==align {b};c.last()}
      })
    }else{f}
  }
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
  align(center,plain(text(font:zh-sans,size:17pt,weight:"bold",meta.title)))
  if named and authors.len()>0 {
    align(center,plain([#text(font:zh-kai,size:12pt,author-list().join[， ])#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}]))
    if notes.len()>0 {counter(footnote).update(0)}
    let us=unit-list()
    if us.len()>0 {align(center,plain(text(size:9pt,[(#us.join[； ])])))}
  }
  if "abstract" in slots {tag([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  if get("classification")!="" {tag([中图分类号：],get("classification"))}
  {
    set text(font:latin-serif+zh-serif,lang:"en")
    let en=author-list(en:true)
    let eu=unit-list(en:true)
    if get("title_en")!="" or (named and en.len()>0) {
      if get("title_en")!="" {align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
      if named and en.len()>0 {align(center,plain(text(size:11pt,en.join(", "))))}
      if named and eu.len()>0 {align(center,plain(text(size:9pt,[(#eu.join[; ])])))}
    }
    if "abstract-en" in slots {tag([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  slots.body
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography not in (none,[]) or slots.at("bib_entries",default:()).len()>0{
    {
      show heading.where(level:1):set text(size:10.5pt)
      heading(numbering:none,level:1)[参考文献]
    }
    render-bib(slots.bibliography,size:8pt,leading:4pt,entry-spacing:4pt,hanging-indent:2em)
  }
  if "appendix" in slots {{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
