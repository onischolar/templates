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
  let star(_)= text("*")
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:latin-serif+zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show link:l=>if l.dest in native{l.body}else{l}
    block(width:100%,[#h(2em)#link(loc,numbering(e.note.numbering, ..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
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
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(stroke:none,inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not hd.children.any(c=>c.func()==table.hline){
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.9pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1))
    }else{t}
  }
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  let titlenote=(people,get("author_bio"),get("funding"),get("funding_en"),get("contact")).filter(x=>x not in (none,"",[])).join("；")
  align(center,plain([#text(font:zh-sans,size:20pt,weight:"bold",meta.title)#if named and titlenote not in (none,"",[]){footnote(numbering:star,titlenote)}]))
  if named and titlenote not in (none,"",[]){counter(footnote).update(0)}
  if named and authors.len()>0{align(center,plain(text(font:zh-kai,size:14pt,authors.map(a=>a.name).join("　"))))}
  {
    set text(font:zh-fangsong,size:12pt)
    if "abstract" in slots{
      block(width:100%,inset:(x:1em,y:0pt),[ #text(font:zh-sans,weight:"bold")[摘　要]#h(1em)#slots.abstract ])
    }
    if meta.keywords_list.len()>0{
      block(width:100%,inset:(x:1em,y:0pt),[ #text(font:zh-sans,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　") ])
    }
  }
  v(6pt)
  {
    show link:l=>if l.dest in native{l.body}else{l}
    notes(slots.body)
    if named and "acknowledgements" in slots{heading(numbering:none)[致谢];notes(slots.acknowledgements)}
    if "appendix" in slots{
      let app-label = [附录]
      let app = slots.appendix
      let app-number(..args) = {
        let ns = args.pos()
        if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
      }
      let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
      set heading(numbering: app-number, supplement: app-label)
      counter(heading).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      show heading.where(level: 1): h => {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        h
      }
      show figure.where(kind: image): set figure(numbering: app-item-number)
      show figure.where(kind: table): set figure(numbering: app-item-number)
      show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
      let children = app.at("children", default: (app,))
      if not children.any(h => h.func() == heading and h.depth == 1) {
        heading(numbering: none, [#app-label A])
        counter(heading).update(1)
      }
      notes(app)
    }
  }
  // The publisher calls for footnotes, not an automatically generated bibliography.
  // Keep user-provided manuscript reference material rather than discarding it.
  let manual=(slots.at("bib_manual", default: none))
  if manual not in (none,[],[ ]){heading(numbering:none)[参考文献];render-bib(manual,size:10.5pt,leading:4pt,entry-spacing:4pt)}
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(6pt)
    set text(font:latin-serif+zh-serif,size:12pt,lang:"en")
    block(width:100%,sticky:true,{
      if get("title_en")!=""{align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
      if named{
        let ens=authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")
        if ens.len()>0{align(center,plain(text(size:12pt,ens.join(", "))))}
        let eu=authors.map(a=>unit-list(a,en:true)).flatten().dedup()
        if eu.len()>0{align(center,plain(text(size:10.5pt,eu.join("; "))))}
      }
    })
    if "abstract-en" in slots{block(sticky:meta.keywords_en_list.len()>0,plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")]))}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")])}
  }
}
