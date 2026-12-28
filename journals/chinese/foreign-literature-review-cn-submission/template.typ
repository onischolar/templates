#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit-list(a)=a.affiliation_list.map(u=>u.name).filter(ok).dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),
    footer:context{
      set text(font:zh-serif,size:9pt)
      align(center,[·#counter(page).display()·])
    },footer-descent:24pt)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
  let body=sl("body")
  let hs=body.at("children",default:(body,)).filter(x=>x.func()==heading and x.depth==1)
  let no-first=hs.len()>0 and hs.first().body in ([引言],[前言],[绪论],[Introduction])
  let last-title(h)=h.body in ([结论],[结语],[余论],[Conclusion])
  set heading(numbering:(..vs)=>{
    let ns=vs.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else{"（"+str(n)+"）"}
  })
  show heading:h=>context{
    let first=not (no-first and h.depth==1 and h.body==hs.first().body)
    let n=if h.numbering==none or not first or last-title(h){[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:22pt,below:10pt,sticky:true,{
      set par(first-line-indent:0pt,leading:6pt,justify:false)
      align(if h.depth==1{center}else{left},text(font:zh-strong,size:if h.depth==1{13pt}else{12pt},weight:"bold",[#if n!=[]{n;[ ]}#h.body]))
    })
  }
  let foot=counter(footnote)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let star(_)=text("*")
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    show link:l=>if l.dest in native{l.body}else{l}
    block(width:100%,[#h(2em)#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.7em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{b.body}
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
  show raw:set text(font:mono-stack)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set math.equation(numbering:"(1)",supplement:[式])
  show table.cell:set text(font:zh-serif,size:9.4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-strong,size:9.8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  set figure.caption(separator:h(.5em))
  block(width:100%,sticky:true,below:12pt,align(center,plain(text(font:zh-strong,size:18pt,[#meta.title#if named and ok(get("funding")){footnote(numbering:star,get("funding"))}]))))
  if authors.len()>0{
    block(width:100%,sticky:true,below:18pt,align(center,plain(text(font:zh-serif,size:12pt,authors.map(a=>a.name).join("　")))))
  }
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  if ok(sl("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,above:6pt,below:12pt,{
      set text(font:zh-serif,size:12pt)
      set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
      if ok(sl("abstract")){[#text(font:zh-strong)[内容提要]#h(1em)#sl("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("　")]}
    })
  }
  if ok(get("title_en")){
    block(width:100%,sticky:true,above:8pt,below:6pt,align(center,plain(text(font:latin-serif,size:14pt,weight:"bold",get("title_en")))))
  }
  if ok(sl("abstract-en")) or meta.keywords_en_list.len()>0{
    block(width:100%,below:12pt,{
      set text(font:latin-serif,size:12pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      if ok(sl("abstract-en")){[#strong[Abstract: ]#sl("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
    })
  }
  {
    show link:l=>if l.dest in native{l.body}else{l}
    let content-body=body
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([引言],[前言],[绪论],[Introduction],[结论],[结语],[余论],[Conclusion])}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);notes(item)}}else{notes(item)}
      }else{notes(item)}
    }
    if named and ok(sl("acknowledgements")){heading(numbering:none)[致谢];notes(sl("acknowledgements"))}
    if ok(sl("appendix")){
      let app-label = [附录]
      let app = sl("appendix")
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
  if named and (ok(people) or ok(get("author_bio")) or ok(get("contact"))){
    block(width:100%,above:18pt,{
      set text(font:zh-serif,size:12pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      [［作者简介］#people#if ok(get("author_bio")){if ok(people){[；]};get("author_bio")}]
      if ok(get("contact")){parbreak();[联系方式：#get("contact")]}
    })
  }
  let manual=slots.at("bib_manual",default:none)
  if ok(manual){heading(numbering:none)[参考文献];render-bib(manual,size:10pt,leading:5pt)}
}
