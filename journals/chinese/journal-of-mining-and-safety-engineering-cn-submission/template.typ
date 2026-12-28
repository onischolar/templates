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
  let en-unit(n)={
    let x=records.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if x!=none{x.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    let nums=idx.join(",")
    let mark=nums
    [#n#if has(mark){super(mark)}]
  }
  let centered(c,font:zh-serif,size:10.5pt,style:"normal",weight:"regular",pitch:16pt,above:0pt,below:auto)={
    block(width:100%,sticky:true,above:above,below:if below==auto {calc.max(pitch - size,0pt)}else{below},{
      set text(font:font,size:size,style:style,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(pitch - size,0pt),spacing:calc.max(pitch - size,0pt))
      align(center,c)
    })
  }
  let paragraph(c,font:zh-serif,size:10.5pt,pitch:16pt,weight:"regular")={
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(pitch - size,0pt),spacing:calc.max(pitch - size,0pt),justify:true)
    c
    parbreak()
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:30mm,bottom:20mm),
    header-ascent:22pt,header:line(length:100%,stroke:.45pt),footer:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let dates=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if has(g("editor")){[责任编辑：#g("editor")]}else{[]}
  ).filter(has)
  let notes=(
    if dates.len()>0{dates.join([　])}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("first_author")){[作者简介：#g("first_author")]}else{[]},
    if named and has(g("correspondence")){[通信作者：#g("correspondence")]}else{[]}
  ).filter(has)
  v(8pt)
  if has(g("article_number")){paragraph([#text(font:zh-strong)[文章编号：]#g("article_number")],size:10.5pt)}
  centered(meta.title,size:22pt,weight:"regular",pitch:28pt,above:28pt,below:20pt)
  if au.len()>0{centered(au.map(a=>author(a)).join("，"),font:zh-fangsong,size:14pt,pitch:19pt)}
  if units.len()>0{centered([( #units.enumerate().map(((i,u))=>[#(i+1). #u]).join("；") )],size:10.5pt,pitch:15pt)}
  pad(x:21pt,{
    if has(s("abstract")){paragraph([摘要：#s("abstract")],font:zh-kai)}
    if meta.keywords_list.len()>0{paragraph([关键词：#meta.keywords_list.join("；")],font:zh-kai)}
    let marks=(
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("document_code")){[文献标识码：#g("document_code")]}else{[]},
      if has(g("doi")){[DOI：#g("doi")]}else{[]}
    ).filter(has)
    if marks.len()>0{paragraph(marks.join([　]),font:zh-kai)}
  })
  if has(g("title_en")){centered(g("title_en"),font:latin-serif,size:22pt,weight:"regular",above:24pt,below:12pt,pitch:28pt)}
  let eng=au.filter(a=>has(a.at("name_en",default:none)))
  if eng.len()>0{centered(eng.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:14pt,pitch:19pt)}
  let english-units=units.enumerate().filter(((i,u))=>has(en-unit(u)))
  if english-units.len()>0{
    centered([( #english-units.map(((i,u))=>[#(i+1). #en-unit(u)]).join("; ") )],
      font:latin-serif,size:10.5pt,pitch:15pt)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:10pt,{
      line(length:30%,stroke:.5pt)
      for v in notes{paragraph(v,size:7.5pt,pitch:12pt)}
    })
  }
  pad(x:21pt,{
    if has(s("abstract-en")){paragraph([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  })
  v(12pt)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt,weight:"regular")
  show heading.where(level:2):set text(weight:"regular")
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular")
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
        bilingual(f,tail,[Table])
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
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
    app
  }
  if named and has(s("acknowledgements")){paragraph([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")){
    block(sticky:true,width:100%,above:8pt,below:5.5pt,align(left,[参考文献：]))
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
      if has(manual){render-bib(manual,size:9pt,leading:5pt)}
      render-bib(oni-bib-default(entries:entries),size:9pt,leading:5pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:5pt)}
  }
}
