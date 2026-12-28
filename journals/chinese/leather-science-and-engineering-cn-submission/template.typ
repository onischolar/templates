#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let records=au.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let corresponding=if named{
    au.find(a=>a.at("corresponding",default:false))
  }else{none}
  let en-unit(n)={
    let x=records.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if x!=none{x.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    let nums=idx.join(",")
    let mark=nums+(if corresponding!=none and a==corresponding{"*"}else{""})
    [#n#if has(mark){super(mark)}]
  }
  let centered(c,font:zh-serif,size:10.5pt,style:"normal",weight:"regular",pitch:23.4pt,above:0pt,below:auto)={
    block(width:100%,sticky:true,above:above,below:if below==auto {pitch - size}else{below},{
      set text(font:font,size:size,style:style,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size)
      align(center,c)
    })
  }
  let paragraph(c,font:zh-serif,size:10.5pt,pitch:23.4pt,weight:"regular")={
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
    c
    parbreak()
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:87.85pt,top:72pt,bottom:72pt),
    footer-descent:32%,footer:context{
      let n=counter(page).get().first()
      if n>=1{
        set par(first-line-indent:0pt)
        align(center,text(font:latin-serif,size:9pt,[#n]))
      }
    })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  let dates=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if has(g("revised")){[修回日期：#g("revised")]}else{[]},
    if has(g("accepted")){[接受日期：#g("accepted")]}else{[]}
  ).filter(has)
  let notes=(
    if dates.len()>0{dates.join([　])}else{[]},
    if named and has(g("funding")){[#strong[基金项目：]#g("funding")]}else{[]},
    if named and has(g("first_author")){[#strong[第一作者简介：]#g("first_author")]}else{[]},
    if named and has(g("correspondence")){[#strong[\*通信作者：]#g("correspondence")]}else{[]}
  ).filter(has)
  if has(g("article_number")){paragraph([文章编号：#g("article_number")],size:9pt)}
  centered(meta.title,size:16pt,weight:"bold")
  if au.len()>0{centered(au.map(a=>author(a)).join("，"),size:12pt)}
  if units.len()>0{centered([( #units.enumerate().map(((i,u))=>[#(i+1). #u]).join("；") )],size:9pt)}
  if has(s("abstract")){paragraph([#strong[摘要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{paragraph([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  let marks=(
    if has(g("clc")){[#strong[中图分类号：]#g("clc")]}else{[]},
    if has(g("document_code")){[#strong[文献标志码：]#g("document_code")]}else{[]},
    []
  ).filter(has)
  if marks.len()>0{for m in marks{paragraph(m,size:9pt)}}
  if has(g("title_en")){centered(g("title_en"),font:latin-serif,size:16pt,weight:"regular",above:8pt,pitch:23.4pt)}
  let eng=au.filter(a=>has(a.at("name_en",default:none)))
  if eng.len()>0{centered(eng.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:12pt,style:"italic",pitch:23.4pt)}
  let english-units=units.enumerate().filter(((i,u))=>has(en-unit(u)))
  if english-units.len()>0{
    centered([( #english-units.map(((i,u))=>[#(i+1). #en-unit(u)]).join("; ") )],
      font:latin-serif,size:9pt,style:"italic",pitch:23.4pt)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:10pt,{
      for v in notes{paragraph(v,size:9pt,pitch:15.6pt)}
    })
  }
  if has(s("abstract-en")){paragraph([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt,pitch:23.4pt)}
  if meta.keywords_en_list.len()>0{paragraph([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:23.4pt)}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(weight:"bold")
  show heading:set block(sticky:true,above:12.9pt,below:12.9pt)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  let bilingual(f,tail,prefix)={
    let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
    show block:b=>if b.body.func()!=align {
      align(center,text(font:latin-serif,size:9pt,weight:"bold",[#prefix #n #b.body]))
    }
    tail
  }
  let annotations(tail)={
    show block:b=>if b.body.func()==align{b}
    tail
  }
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f}else if parts.len() < 2 {block(width:100%,sticky:true,align(center,f.body));f.caption}else{
      let tail=parts.slice(1).join()
      block(width:100%,sticky:true,above:8pt,below:6pt,align(center,parts.first()))
      f.caption
      bilingual(f,tail,[Fig.])
      annotations(tail)
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=parts.slice(1).join()
      block(width:100%,sticky:true,above:8pt,below:5pt,{
        f.caption
        bilingual(f,tail,[Tab.])
      })
      show block:set block(breakable:true)
      align(center,t)
      annotations(tail)
    }
  }
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1"):it=>if it.body in ([引言],[Introduction]){heading(numbering:none,it.body);counter(heading).update(0)}else{it}
    s("body")
  }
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")){paragraph([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    if (has(g("translated_refs")) or has(g("reference_text"))) and slots.bib_entries.len()>0{
      let tr=(:)
      for ln in g("translated_refs").split("\n"){
        let p=ln.split("=")
        if p.len()>1 and p.first()!=""{tr.insert(p.first(),p.slice(1).join("="))}
      }
      let corrections=g("reference_text").split("\n").map(ln=>ln.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let fix=corrections.find(p=>p.first()==e.key)
        if fix!=none{e.body=text(fix.last())}
        let trans=tr.at(e.key,default:none)
        if has(trans){e.body=[#e.body#linebreak()#text(font:latin-serif,trans)]}
        e
      })
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:9pt,leading:14.4pt)}
      render-bib(oni-bib-default(entries:entries),size:9pt,leading:14.4pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:14.4pt)}
  }
  if has(s("abstract-long-zh")) or has(s("abstract-long-en")){
    pagebreak(weak:true)
    if has(s("abstract-long-zh")){
      centered(meta.title,size:16pt,weight:"bold")
      heading(numbering:none)[中文结构化长摘要]
      set par(justify:false)
      s("abstract-long-zh")
    }
    if has(s("abstract-long-en")){
      if has(g("title_en")){centered(g("title_en"),font:latin-serif,size:16pt)}
      heading(numbering:none)[English structured long abstract]
      set par(justify:false)
      s("abstract-long-en")
    }
  }
}
