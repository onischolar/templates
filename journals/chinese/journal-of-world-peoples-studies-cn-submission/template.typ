#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let authors=meta.authors
  let allunits=authors.map(a=>a.affiliation_list).flatten()
  let names=allunits.map(u=>u.name).filter(n=>n!="").dedup()
  let unit-list(a,en:false)=a.affiliation_list.map(u=>if en {u.at("name_en",default:"")}else{u.name}).filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:28mm),numbering:"1",number-align:right+bottom,footer-descent:40%)
  set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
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
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    let n=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(if it.level==1{center}else{left},text(font:if it.level<=2{zh-sans}else{zh-serif},size:if it.level==1{13pt}else{12pt},weight:if it.level<=2{"bold"}else{"regular"},[#n#it.body]))
  })
  let foot=counter(footnote)
  let star(_)= text("*")
  
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:latin-serif+zh-serif,size:9pt)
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
  show figure:f=>{
    show block.where(above:.35em):b=>if b.body.func()==align{
      block(width:100%,above:.36em,inset:(left:2em),b.body)
    }else{b}
    f
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(position:top,separator:h(1em))
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set block(sticky:true)
  show figure.caption:c=>block(width:100%,sticky:true,align(center,c))
  set table(stroke:none,inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not hd.children.any(c=>c.func()==table.hline){
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.9pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1))
    }else{t}
  }
  let titlenote=(get("funding"),get("title_note")).filter(x=>x!="").join("；")
  align(center,plain([#text(font:zh-serif,size:20pt,weight:"bold",meta.title)#if named and titlenote not in (none,"",[]){footnote(numbering:star,titlenote)}]))

  if named and authors.len()>0{align(center,plain(text(font:zh-kai,size:14pt,authors.map(a=>a.name).join("　"))))}
  {
    set text(font:zh-fangsong,size:12pt)
    if "abstract" in slots{
      block(width:100%,inset:(x:1em,y:0pt),[ #text(font:zh-sans,weight:"bold")[内容提要]#h(1em)#slots.abstract ])
    }
    if meta.keywords_list.len()>0{
      block(width:100%,inset:(x:1em,y:0pt),[ #text(font:zh-sans,weight:"bold")[关 键 词]#h(1em)#meta.keywords_list.join("　") ])
    }
  }
  if named{
    let info=if get("author_bio")!=""{get("author_bio")}else{authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")}
    if info not in (none,"",[]){plain(text(size:10.5pt,[#text(font:zh-sans)[作者简介：]#info]))}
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
  let manual=slots.at("bib_manual", default: none)
  if manual not in (none,[],[ ]){heading(numbering:none)[参考文献];render-bib(manual,size:10.5pt,leading:4pt,entry-spacing:4pt)}
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(6pt)
    set text(font:latin-serif+zh-serif,size:12pt,lang:"en")
    block(width:100%,sticky:true,{
      if get("title_en")!=""{align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
      if named{
        let ens=authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")
        if ens.len()>0{align(center,plain(text(size:12pt,ens.join(", "))))}
      }
    })
    if "abstract-en" in slots{plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")])}
  }
  if named and get("contact")!=""{plain(text(size:10.5pt,[通信信息：#get("contact")]))}
}
