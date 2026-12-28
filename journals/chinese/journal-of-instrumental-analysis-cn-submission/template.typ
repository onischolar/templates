#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>ok(u.name))
  let units=all.dedup(key:u=>u.name)
  let idx(u)=str(units.position(v=>v.name==u)+1)
  let translated(u)=all.find(x=>x.name==u.name and ok(x.at("name_en",default:none)))
  let authors-line(en:false)=authors.filter(a=>not en or ok(a.at("name_en",default:none))).map(a=>{
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>units.any(u=>u.name==x)).dedup().map(idx)
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }).join(if en{", "}else{"，"})
  let unit-line(en:false)=units.filter(u=>not en or translated(u)!=none).map(u=>[
    #if units.len()>1{[#idx(u.name). ]}#if en{translated(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let row(c,size:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:none,sticky:false)=if ok(c){
    block(width:100%,sticky:sticky,above:above,below:if below==none{pitch - size}else{below},align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
      c
    }))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  let correspondence={
    if ok(g("corresponding")){g("corresponding")}
    else{authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if ok(a.at("email",default:none)){[，#a.email]}]).join("；")}
  }
  let notes=if not named{()}else{(
    if ok(g("funding")){[基金项目：#g("funding")]},
    if ok(g("author_bio")){[第一作者简介：#g("author_bio")]},
    if ok(correspondence){[\*通讯作者：#correspondence]},
  ).filter(x=>x!=none)}
  set footnote(numbering:n=>str(calc.max(1,n - int(notes.len()>0))))
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,font:zh-strong,size:18pt,pitch:24pt,weight:"bold",where:center,sticky:true)
  row(authors-line(),size:12pt,pitch:18pt,where:center,sticky:true)
  if ok(unit-line()){row(unit-line(),where:center)}
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  row(g("title_en"),font:latin-serif,size:14pt,pitch:20pt,weight:"bold",where:center,above:6pt,sticky:true)
  row(authors-line(en:true),font:latin-serif,where:center,sticky:true)
  if ok(unit-line(en:true)){row(unit-line(en:true),font:latin-serif,where:center)}
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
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
  if ok(s("appendix")){ render-appendix(s("appendix")) }
  if ok(g("ethics")){row([#strong[伦理声明：]#g("ethics")])}
  if named and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    row([参考文献：],font:zh-strong,weight:"bold",size:12pt,pitch:18pt,above:6pt,sticky:true)
    let ov=g("reference_text").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and ok(l.last()))
    if ov.len()>0 and slots.bib_entries.len()>0{
      let entries=slots.bib_entries.map(e=>{
        let o=ov.find(l=>l.first()==e.key)
        if o!=none{e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        e
      })
      set text(size:10.5pt)
      render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:5pt,hanging-indent:18pt)
      oni-bib-default(entries:entries,leading:5pt)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:18pt,entry-spacing:5pt)}
  }
}
