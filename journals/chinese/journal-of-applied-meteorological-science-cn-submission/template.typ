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
    let ids = a.affiliation_list.map(u => names.position(n => n == u.name)).filter(n => n != none).dedup()
    let marks = if names.len() > 1 { ids.map(n => str(n + 1) + ")").join(",") } else { "" }
    let symbols = if a.at("corresponding", default: false) { "*" } else { "" }
    [#who#if marks + symbols != "" { super(marks + symbols) }]
  })
  let unit-list(en: false) = units.enumerate().map(((i,u)) => {
    let who = if en { u.at("name_en", default: "") } else { u.name }
    if who != "" { [#if names.len() > 1 { super(str(i+1)+")") }#[(#who)]] }
  }).filter(u => u != none)
  let plain(c) = block({ set par(first-line-indent: 0pt,justify:false); c })
  let tag(k,c) = plain([#text(font: zh-sans, weight: "bold", k)#c])
  let notes = (
    if get("funding") != "" { [#text(font: zh-sans, weight: "bold")[资助项目：]#get("funding")] },
    if get("corresponding_info") != "" { [#text("*") 通信作者，邮箱：#get("corresponding_info")] },
  ).filter(n => n != none)
  set document(title:meta.title, author:if named{authors.map(a=>a.name)}else{()})
  set page(paper: "a4", margin: (x: 23mm, top: 25mm, bottom: 27mm), numbering: "1", number-align: center+bottom, footer-descent: 35%)
  set text(font: zh-serif, size:10.5pt, lang:"zh", top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true), justify:true, leading:10pt, spacing:10pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),number-clearance:8pt)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:10pt, below:10pt, sticky:true)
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
  // Native figure parts keep bilingual captions, wide layout, notes and continuation together.
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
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
  align(center,plain(text(font:zh-sans,size:20pt,weight:"bold",meta.title)))
  if named and authors.len()>0 {
    align(center,plain([#text(font:zh-fangsong,size:14pt,author-list().join[， ])#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}]))
    if notes.len()>0 {counter(footnote).update(0)}
    let us=unit-list()
    if us.len()>0 {align(center,plain(text(size:9pt,us.join(linebreak()))))}
  }
  if "abstract" in slots {
    align(center,plain(text(font:zh-sans,weight:"bold")[摘　要]))
    block(width:100%,inset:(x:1em),slots.abstract)
  }
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  {
    show heading.where(level:1, numbering:"1.1.1"):it=>if it.body in ([引言],[Introduction]) {heading(numbering:none,it.body);counter(heading).update(0)}else{it}
    slots.body
  }
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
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
  if get("data_link")!="" {plain([共享数据：#get("data_link")])}
  if slots.bibliography not in (none,[]) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,level:2)[参考文献]
    render-bib(slots.bibliography,size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:2em)
  }
  {
    set text(font:latin-serif+zh-serif,lang:"en")
    let en=author-list(en:true)
    let eu=unit-list(en:true)
    if get("title_en")!="" or (named and en.len()>0) {
      if get("title_en")!="" {align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
      if named and en.len()>0 {align(center,plain(text(size:11pt,en.join(", "))))}
      if named and eu.len()>0 {align(center,plain(text(size:9pt,eu.join(linebreak()))))}
    }
    if "abstract-en" in slots {
      align(center,plain(text(weight:"bold")[Abstract]))
      slots.at("abstract-en")
    }
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
}

