#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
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
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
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
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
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
  row(meta.title,font:zh-strong,size:18pt,pitch:24pt,weight:"bold",where:center,sticky:true)
  row(authors-line(),size:12pt,pitch:18pt,where:center,sticky:true)
  if ok(unit-line()){row(unit-line(),where:center)}
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if ok(s("abstract")){row([#strong[提要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  row(g("title_en"),font:latin-serif,size:14pt,pitch:20pt,weight:"bold",where:center,above:6pt,sticky:true)
  row(authors-line(en:true),font:latin-serif,where:center,sticky:true)
  if ok(unit-line(en:true)){row(unit-line(en:true),font:latin-serif,where:center)}
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if ok(g("highlights")){row([#strong[亮点：]#g("highlights")])}
  if ok(g("highlights_en")){row([#strong[Highlights:] #g("highlights_en")],font:latin-serif)}
  if named and ok(g("author_bio_en")){row([#strong[First author:] #g("author_bio_en")],font:latin-serif)}
  if named and ok(g("funding_en")){row([#strong[Fund support:] #g("funding_en")],font:latin-serif)}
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
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if named and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(slots.at("bib_manual",default:none)) or slots.bib_entries.len()>0 or ok(g("english_references")){
    row([References],font:latin-serif,weight:"bold",size:12pt,pitch:18pt,above:6pt,sticky:true)
    render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:5pt,hanging-indent:18pt)
    if slots.bib_entries.any(e=>e.label!=none){
      let filled=g("english_references").split("\n").map(line=>line.split("｜")).filter(line=>line.len()==2 and ok(line.last()))
      let numeric=slots.bib_entries.map(e=>{
        let item=filled.find(l=>l.first()==e.key)
        if item!=none{
          e.insert("body",if e.lang=="zh"{[#e.body#linebreak()#text(font:latin-serif,item.last())]}else{text(item.last())})
        }
        e
      })
      set text(size:10.5pt)
      oni-bib-default(mode:"hanging",entries:numeric,leading:5pt)
      let extras=filled.filter(l=>not numeric.any(e=>e.key==l.first()))
      oni-bib-default(mode:"hanging",entries:extras.map(l=>(body:text(l.last()),target:none,label:none)),leading:5pt)
    }else{
      let entries=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
      let en=entries.filter(e=>e.lang!="zh")
      let zh=entries.filter(e=>e.lang=="zh")
      let filled=g("english_references").split("\n").map(line=>line.split("｜")).filter(line=>line.len()==2 and ok(line.last()))
      if filled.len()>0{
        set text(font:latin-serif,size:10.5pt)
        for item in filled{
          let native=en.find(e=>e.key==item.first())
          if native!=none{
            native.insert("body",text(item.last()))
            oni-bib-default(mode:"hanging",entries:(native,),leading:5pt)
          }else{
            block(width:100%,above:5pt,below:5pt,{
              set par(first-line-indent:0pt,hanging-indent:18pt,leading:5pt,spacing:5pt,justify:false)
              par(text(item.last()))
            })
          }
        }
      }
      let remaining=en.filter(e=>not filled.any(l=>l.first()==e.key))
      if remaining.len()>0{
        set text(size:10.5pt)
        oni-bib-default(mode:"hanging",entries:remaining,leading:5pt)
      }
      if zh.len()>0{
        row([附中文参考文献],font:zh-strong,weight:"bold",size:12pt,pitch:18pt,above:6pt,sticky:true)
        set text(size:10.5pt)
        oni-bib-default(mode:"hanging",entries:zh,leading:5pt)
      }
    }
  }
}
