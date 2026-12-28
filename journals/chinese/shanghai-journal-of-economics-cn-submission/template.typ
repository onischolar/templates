#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:""))
    .filter(ok).join(if en{", "}else{"　"})
  let addresses(en:false)=units.filter(u=>not en or translated(u)!=none).map(u=>{
    let people=authors.filter(a=>u in a.affiliation_list.map(it=>it.name))
      .map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(ok)
    [#if en{translated(u).name_en}else{u}#if units.len()>1 and people.len()>0{[(#people.join(if en{", "}else{"、"}))]}]
  }).join(if en{"; "}else{"；"})
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,indent:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:indent,leading:calc.max(1pt,pitch - size),spacing:calc.max(1pt,pitch - size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:24mm),numbering:"1")
  let size=11pt
  let pitch=17pt
  let lead=pitch - size
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let foot=counter(footnote)
  let star(_)=text("*")
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(font:zh-serif,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  let byline-note={
    if not blind{
      if ok(g("received")){[收稿日期：#g("received")。 ]}
      if ok(g("funding")){[基金项目：#g("funding")。 ]}
      if ok(g("author_bio")){[作者简介：#g("author_bio")。 ]}
    }
  }
  row(meta.title,size:18pt,pitch:25pt,font:zh-strong,pos:center,above:12pt,below:7pt,sticky:true)
  if authors.len()>0{
    row([#names()#if ok(byline-note){footnote(numbering:star,byline-note)}],
      size:12pt,pitch:17pt,font:zh-kai,pos:center,above:7pt,below:4pt)
    if ok(addresses()){row([（#addresses()）],size:10pt,pitch:15pt,font:zh-serif,pos:center,below:10pt)}
  }
  if ok(s("abstract")){row([#text(font:zh-strong)[内容摘要：]#s("abstract")],size:10.5pt,pitch:16pt,font:zh-serif)}
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")],size:10.5pt,pitch:16pt,font:zh-serif)
  }
  let marks=(
    if ok(g("classification")){[中图分类号：#g("classification")]},
    if ok(g("document_code")){[文献标识码：#g("document_code")]},
    if ok(g("article_number")){[文章编号：#g("article_number")]},
  ).filter(ok)
  if marks.len()>0{row(marks.join(h(1em)),size:9pt,pitch:14pt,font:zh-serif)}
  if ok(g("doi")){row([DOI: #g("doi")],size:9pt,pitch:14pt,font:zh-serif)}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{numbering("一、",nums.last())}
    else if nums.len()==2{numbering("（一）",nums.last())}
    else if nums.len()==3{numbering("1.",nums.last())}
    else{numbering("（1）",nums.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:12pt,below:8pt)
  show heading.where(level:2):it=>pad(left:2em,it)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10.3pt)
  show heading.where(level:3):it=>pad(left:2em,it)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(kind:table):f=>context{
    let no=numbering(f.numbering,..f.counter.at(f.location()))
    block(width:100%,sticky:true,grid(columns:(4em,1fr,4em),align:left,
      pad(left:2em,[表#no]),align(center,f.body),[]))
  }
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(font:zh-serif,size:7.8pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if ok(s("body")){s("body")}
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
  if not blind and ok(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:6pt)}
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if entries.len()>0 or ok(manual){
    row([参考文献：],size:12pt,pitch:17pt,font:zh-strong,above:14pt,below:7pt,sticky:true)
    {
      set text(font:zh-serif,size:10pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if ok(manual){manual}
      let exact=g("reference_entries").split("\n").map(x=>x.split("｜"))
        .filter(x=>x.len()==2 and ok(x.last()))
      for (i,e) in (if entries.any(e=>e.label!=none){entries}else{entries.sorted(key:e=>e.order)}).enumerate(){
        let item=exact.find(x=>x.first()==e.key)
        let body=if item==none{e.body}else{text(item.last())}
        [#block(width:100%,grid(columns:(24pt,1fr),align:left+top,if e.label!=none{e.label}else{[#(i+1).]},body))#if e.target!=none{label(e.target)}]
      }
    }
  }
  row(g("title_en"),size:12pt,pitch:17pt,font:latin-serif,weight:"bold",pos:center,above:15pt,below:5pt,sticky:true)
  row(names(en:true),size:10pt,pitch:15pt,font:latin-serif,pos:center,sticky:true)
  row(addresses(en:true),size:9pt,pitch:13.5pt,font:latin-serif,pos:center,below:5pt)
  if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,pitch:14.2pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:9pt,pitch:14.2pt,font:latin-serif)}
}
