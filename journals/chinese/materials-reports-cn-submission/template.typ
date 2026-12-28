#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let blind = meta.is_blind
  let authors = if blind { () } else {meta.authors}
  let cn = latin-serif + zh-serif
  let g(k) = {let x = meta.at(k,default:""); if x==none{""}else{x}}
  let s(k) = slots.at(k,default:[])
  let has(k) = s(k) not in (none,[])
  let corr = g("corresponding_author").split("；")
  let all = authors.map(a=>a.affiliation_list).flatten()
  let keys = all.map(u=>u.name).filter(x=>x!="").dedup()
  let row(c, fs:10.5pt,pitch:16pt,font:cn,weight:"regular",where:left,above:0pt,below:0pt) = if c not in (none,[], "") {
    block(width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
      align(where,c)
    })
  }
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>keys.position(k=>u.name==k)).filter(x=>x!=none).map(x=>str(x+1)).dedup()
    if n!="" and n!=none {[#n#if ix.len()>0 {super(ix.join(","))}#if a.name in corr {super("*")}]}
  }).filter(x=>x!=none).join(if en{[, ]}else{[，]})
  let units(en:false) = keys.enumerate().map(((i,k))=>{
    let u=all.find(t=>t.name==k and (not en or t.at("name_en",default:"")!=""))
    if u!=none {
      let n=u.at(if en{"name_en"}else{"name"},default:"")
      if n not in (none,""){[#(i+1). #n]}
    }
  }).filter(x=>x!=none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,top:27mm,bottom:26mm),header:none,footer:none,numbering:none)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,fs:18pt,pitch:24pt,font:cn,weight:"bold",where:center,below:9pt)
  if authors.len()>0 {
    row(names(),fs:12pt,pitch:18pt,font:zh-fangsong,where:center,below:6pt)
    for u in units(){row(u)}
  }
  if has("abstract"){row([#strong[摘要：]#s("abstract")],pitch:18pt,above:6pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词　]#meta.keywords_list.join("　")],pitch:18pt)}
  if not blind and (g("corresponding_author")!="" or g("correspondence")!=""){
    row([通信作者：#g("corresponding_author")#if g("corresponding_author")!="" and g("correspondence")!=""{[，]}#g("correspondence")],pitch:18pt)
  }
  if g("classification")!="" or g("document_code")!=""{
    row([#if g("classification")!=""{[中图分类号：#g("classification")#h(1em)]}#if g("document_code")!=""{[文献标识码：#g("document_code")]}],pitch:18pt)
  }
  if not blind and g("funding")!=""{row([基金项目：#g("funding")],pitch:18pt)}
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 {
    row(g("title_en"),fs:18pt,pitch:22pt,font:latin-serif,weight:"bold",where:center,above:12pt,below:7pt)
    if authors.len()>0 {
      row(emph(names(en:true)),fs:12pt,pitch:18pt,font:latin-serif,where:center,below:5pt)
      for u in units(en:true){row(u,pitch:14pt,font:latin-serif)}
    }
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],pitch:14pt,font:latin-serif+zh-serif,above:6pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],pitch:14pt,font:latin-serif)}
  }
  let body=slots.body
  let first=body.fields().at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let zero=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos();if zero and n.len()>0{n.at(0)=n.first()-1};n.map(str).join(".")
  })
  show heading:set text(font:cn,size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(sticky:true,above:7pt,below:5.5pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  // English captions are passed in the toolkit's extra block. For tables, put
  // that translation above the native table rather than below it.
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set figure.caption(separator:h(.5em))
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:none,
        table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table): f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table {f}
    else{
      let tail=bits.slice(1).join()
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #n #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{x};tail}
      block(width:100%,sticky:true,above:16pt,below:f.gap,{
        f.caption
        row(translation,font:latin-serif,pitch:15.6pt,where:center)
      })
      set align(center)
      show block:set block(breakable:true)
      t
      note
      v(16pt,weak:true)
    }
  }
  // Put translated figure titles in the same atomic figure/caption run.
  // Read the toolkit's translation block through the figure body, and put
  // both actual caption blocks below the unchanged image/subfigure panel.
  show figure.where(kind:image): set figure.caption(position:top)
  show figure.where(kind:image): f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or bits.len() < 2 {f}
    else {
      let image-body=bits.first()
      let tail=bits.slice(1).join()
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig. #n #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{x};tail}
      block(width:100%,above:16pt,below:16pt,breakable:false,align(center,{
        image-body
        v(f.gap)
        f.caption
        row(translation,font:latin-serif,pitch:15.6pt,where:center)
        note
      }))
    }
  }
  body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has("appendix"){ render-appendix(s("appendix")) }
  if not blind and has("acknowledgements"){row([#strong[致谢：]#s("acknowledgements")],above:8pt)}
  if slots.bib_entries.len()>0 or has("bibliography"){
    block(sticky:true,row([参考文献],fs:12pt,weight:"bold",above:8pt,below:4pt))
    if slots.bib_entries.len()>0{
      let manual=slots.at("bib_manual", default: none);if manual not in (none,[],[ ]){render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:14pt)}
      set text(font:cn,size:7.5pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      let translations=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and x.last()!="")
      let plain(c)={
        if c.func()==text {c.text}
        else if "children" in c.fields(){c.children.map(plain).join("")}
        else if "body" in c.fields(){plain(c.body)}
        else {""}
      }
      // Keep the CSL display:block Chinese counterpart in normal document flow
      // rather than inside a forced paragraph. In the absence of imported
      // original-author/title data, do not print a year-only translation.
      for e in slots.bib_entries {
        let parts=e.body.fields().at("children",default:(e.body,))
        let rest=if e.label==none and parts.len()>=2 {parts.slice(2)}else{parts}
        let counterpart=rest.find(x=>x.func()==block)
        let own=translations.find(x=>x.first()==e.key)
        let content=if e.lang=="zh" and counterpart!=none {
          let english=rest.filter(x=>x.func()!=block).join()
          if own!=none{
            [#own.last()#if not own.last().contains("(in Chinese)") {[ (in Chinese)]}]
            parbreak()
          }else if plain(english).match(regex("^[A-Za-z][A-Za-z .'-]{2,}"))!=none {english;parbreak()}
          counterpart.body
        }else{rest.join()}
        let n=if e.label==none {str(e.index)}else{e.label}
        [#block(width:100%,breakable:false,grid(columns:(14pt,1fr),align:left+top,n,content))#if e.target!=none {label(e.target)}]
      }
    }else{render-bib(s("bibliography"),size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:14pt)}
  }
  if not blind and has("biography"){
    v(8pt,weak:true)
    row(s("biography"),pitch:16pt)
  }
}
