#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
  set page(paper:"a4",margin:(x:55.3pt,top:62.35pt,bottom:62.35pt),columns:2,numbering:"1",number-align:center+bottom)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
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
    if ok(correspondence){[通讯作者：#correspondence]},
  ).filter(x=>x!=none)}
  set footnote(numbering:n=>str(calc.max(1,n - int(notes.len()>0))))
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front={
    row(meta.title,font:zh-strong,size:22pt,pitch:29pt,weight:"bold",where:center,sticky:true)
    row(authors-line(),font:zh-kai,size:12pt,pitch:18pt,where:center,sticky:true)
    if ok(unit-line()){row(unit-line(),size:7.5pt,pitch:12pt,where:center)}
    if ok(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘 要：]#s("abstract")],size:9pt,pitch:14pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:14pt)}
    if ok(g("classification")){row([中图分类号：#g("classification")],size:9pt,pitch:14pt)}
    row(g("title_en"),font:latin-serif,size:14pt,pitch:20pt,weight:"bold",where:center,above:6pt,sticky:true)
    row(authors-line(en:true),font:latin-serif,size:10pt,pitch:15pt,where:center,sticky:true)
    if ok(unit-line(en:true)){row(unit-line(en:true),font:latin-serif,size:8pt,pitch:12pt,where:center)}
    if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt,pitch:14pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:14pt)}
  }
  place(top,scope:"parent",float:true,clearance:8pt,front)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if ok(s("appendix")){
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
  if named and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    row([参考文献],font:zh-strong,weight:"bold",size:12pt,pitch:18pt,above:6pt,sticky:true)
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and ok(l.last()))
    if tr.len()>0 and slots.bib_entries.len()>0{
      let entries=slots.bib_entries.map(e=>{
        let v=tr.find(l=>l.first()==e.key)
        if e.lang=="zh" and v!=none{e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v.last())])}
        e
      })
      set text(size:9pt)
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:4pt,hanging-indent:16pt)
      oni-bib-default(entries:entries,leading:4pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:16pt,entry-spacing:4pt)}
  }
}
