#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(ok).dedup()
  let names(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(ok).join(if en{", "}else{"　"})
  let addresses=units.map(u=>{
    let people=authors.filter(a=>u in a.affiliation_list.map(x=>x.name)).map(a=>a.name).filter(ok)
    [#u#if units.len()>1 and people.len()>0{[(#people.join("、"))]}]
  }).join("；")
  let row(c,size:9.8pt,pitch:18.6pt,font:zh-kai,weight:"regular",pos:left,above:0pt,below:0pt,indent:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:indent,leading:calc.max(1pt,pitch - size),spacing:calc.max(1pt,pitch - size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:21.8mm,top:28mm,bottom:24mm),columns:2,numbering:none,
    footer:context{
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},text(font:latin-serif,size:10.3pt,str(n)))
    })
  set columns(gutter:16pt)
  let size=10.3pt
  let lead=18.36pt - size
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let foot=counter(footnote)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-kai,size:8.6pt,top-edge:8.6pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.7pt,spacing:5.7pt)
  let front={
    row([中共中央党校（国家行政学院）学报],font:zh-kai,size:13.1pt,pitch:16pt,pos:center)
    row([Journal of the CCPS (CAG)],font:latin-serif,size:8.4pt,pitch:11pt,pos:center)
    line(length:100%,stroke:.5pt)
    row(meta.title,font:zh-serif,size:21.6pt,pitch:26.4pt,pos:center,above:28pt,below:15pt,sticky:true)
    row(names(),size:13.5pt,pitch:20pt,font:zh-kai,pos:center,below:8pt,sticky:true)
    row(addresses,size:9.8pt,pitch:15pt,font:zh-serif,pos:center,below:10pt)
    pad(x:14pt,{
      if ok(s("abstract")){row([#text(font:zh-strong)[[摘要]] #s("abstract")],indent:2em)}
      if meta.keywords_list.len()>0{row([#text(font:zh-strong)[[关键词]] #meta.keywords_list.join("；")],indent:2em)}
      if ok(g("clc")){row([#text(font:zh-strong)[[中图分类号]] #g("clc")#h(2em)#text(font:zh-strong)[[文献标识码]] A],indent:2em)}
      if not blind and ok(g("doi")){row([DOI：#g("doi")],indent:2em)}
    })
  }
  place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,front))
  let notes={
    if not blind{
      if ok(g("funding")){row([#text(font:zh-strong)[[基金项目]] #g("funding")],size:8.6pt,pitch:14.3pt,indent:2em)}
      if ok(g("bio")){row([#text(font:zh-strong)[[作者简介]] #g("bio")],size:8.6pt,pitch:14.3pt,indent:2em)}
      let es=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
      let contact=if ok(g("contact")){g("contact")}else{es}
      if ok(contact){row([#text(font:zh-strong)[[联系方式]] #contact],size:8.6pt,pitch:14.3pt,indent:2em)}
    }
  }
  if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
    line(length:100%,stroke:.5pt)
    notes
  }))}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{numbering("一、",nums.last())}
    else if nums.len()==2{numbering("（一）",nums.last())}
    else if nums.len()==3{numbering("1.",nums.last())}
    else{numbering("（1）",nums.last())}
  })
  show heading:set text(font:zh-kai,size:10.3pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:11.8pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.3pt,weight:"regular")
  show heading:set par(first-line-indent:2em,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8.1pt,below:8.1pt,sticky:true)
  show heading.where(level:1):set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none)[#h(0pt)#it.body]
  }else{it}
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(font:zh-serif,size:8pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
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
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")) or ok(g("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set page(columns:1)
    if ok(s("bibliography")){
      row([[参考文献]],size:8.8pt,pitch:16.6pt,font:zh-strong,above:12pt,below:5pt,sticky:true)
      {
        set text(size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:7.8pt,spacing:7.8pt,justify:false)
        render-bib(s("bibliography"),size:8.8pt,leading:7.8pt,hanging-indent:0pt)
      }
    }
    row(g("title_en"),size:13.7pt,pitch:21.8pt,font:latin-serif,weight:"bold",pos:center,above:16pt,below:6pt,sticky:true)
    row(names(en:true),size:11.8pt,pitch:17pt,font:latin-serif,pos:center,below:6pt,sticky:true)
    if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],size:8.8pt,pitch:16.6pt,font:latin-serif,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],size:8.8pt,pitch:16.6pt,font:latin-serif,indent:2em)}
  }
}
