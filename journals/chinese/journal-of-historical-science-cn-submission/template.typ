#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=meta.authors
  let allunits=authors.map(a=>a.affiliation_list).flatten()
  let names=allunits.map(u=>u.name).filter(n=>n!="").dedup()
  let unit-list(a,en:false)=a.affiliation_list.map(u=>if en {u.at("name_en",default:"")}else{u.name}).filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:81.64pt,top:70pt,bottom:70pt),
    footer:context{
      set text(font:latin-serif,size:10.5pt)
      align(if calc.odd(here().page()){right}else{left},counter(page).display("1"))
    },
    footer-descent:32%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.5pt,spacing:7.5pt)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let num(..values)={
    let ns=values.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else if ns.len()==4{"（"+str(n)+"）"}
    else{circ(n)}
  }
  set heading(numbering:num)
  show heading:it=>block(width:100%,above:17.2pt,below:17.2pt,sticky:true,{
    set par(first-line-indent:0pt,leading:7.5pt,justify:false)
    let n=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(if it.level==1{center}else{left},text(font:if it.level==2{zh-kai}else{zh-serif},size:if it.level==1{14pt}else if it.level==2{12pt}else{12pt},weight:if it.level==1{"bold"}else{"regular"},[#n#it.body]))
  })
  let foot=counter(footnote)
  let star(_)= text("*")
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:10pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show link:l=>if l.dest in native{l.body}else{l}
    block(width:100%,[#h(2em)#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(stroke:none,inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  block(width:100%,below:16pt,sticky:true,align(center,plain(text(font:zh-serif,size:20pt,weight:"regular",meta.title))))
  if named and authors.len()>0{block(width:100%,below:9pt,sticky:true,align(center,plain(text(font:zh-kai,size:13.1pt,authors.map(a=>a.name).join("　")))))}
  if "abstract" in slots or meta.keywords_list.len()>0 or (named and (ok(people) or ok(get("author_bio")))){
    block(width:100%,above:18pt,below:14pt,{
      block(width:100%,inset:(x:10.5pt,y:3pt),{
        set text(font:zh-kai,size:10.5pt)
        set par(first-line-indent:0pt,leading:7.2pt,spacing:5pt,justify:true)
        if "abstract" in slots{[#text(font:zh-strong)[\[摘　要\]]#h(.8em)#slots.abstract];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:zh-strong)[\[关键词\]]#h(.8em)#meta.keywords_list.join("；")];parbreak()}
        if named and ok(get("funding")){[#text(font:zh-strong)[基金项目：]#get("funding")];parbreak()}
      })
      if ok(get("classification")) or ok(get("document_code")){plain([#if ok(get("classification")){[\[中图分类号\]#get("classification")]} #if ok(get("document_code")){[\[文献标识码\]#get("document_code")]}])}
    })
  }
  v(6pt)
  {
    show link:l=>if l.dest in native{l.body}else{l}
    notes(slots.body)
    if named and "acknowledgements" in slots{heading(numbering:none)[致谢];notes(slots.acknowledgements)}
    let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
      counter(heading).update(0)
      set heading(supplement: lab, numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      show heading.where(level: 1): h => if heading-style == none { h } else { context {
        let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
        heading-style(if n == [] { h.body } else { [#n #h.body] })
      }}
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
        flow(content)
      }
      if cuts.len() == 0 {
        heading(numbering: none)[#lab A]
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
    if "appendix" in slots{
      render-appendix(slots.appendix,flow:notes)
    }
  }
  // The publisher calls for footnotes, not an automatically generated bibliography.
  // Keep user-provided manuscript reference material rather than discarding it.
  let manual=(slots.at("bib_manual", default: none))
  if manual not in (none,[],[ ]){heading(numbering:none)[参考文献];render-bib(manual,size:10.5pt,leading:4pt,entry-spacing:4pt)}
  if named{
    if ok(people) or ok(get("author_bio")){
      block(width:100%,above:12pt,sticky:true,plain(text(size:10.5pt,[#text(font:zh-strong)[作者简介：]#people#if ok(get("author_bio")){[#if ok(people){[；]}#get("author_bio")]}])))
    }
    if ok(get("contact")){plain(text(size:10.5pt,[联系信息：#get("contact")]))}
  }
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(6pt)
    set text(font:latin-serif,size:10.5pt,lang:"en")
    block(width:100%,sticky:true,{
      if get("title_en")!=""{align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
      if named{
        let ens=authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")
        if ens.len()>0{align(center,plain(text(size:12pt,ens.join(", "),style:"italic")))}
        let eu=authors.map(a=>unit-list(a,en:true)).flatten().dedup()
        if eu.len()>0{align(center,plain(text(size:9.7pt,eu.join("; "))))}
      }
    })
    if "abstract-en" in slots{block(sticky:meta.keywords_en_list.len()>0,plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")]))}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")])}
  }
}
