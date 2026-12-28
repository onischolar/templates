#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }).join(if en {[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 { [#(i+1). ] }#if en {enunit(u).name_en}else{u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c,size:10.5pt,font:zh-serif,pos:left,above:2pt,below:2pt,bold:false,inset:0pt)=block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set par(first-line-indent:0pt,leading:calc.max(3pt,16pt - size),justify:pos==left)
      align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(width:595.28pt,height:807.87pt,margin:(x:58.2pt,top:76pt,bottom:65pt),
    numbering:none,footer:none,header:context {
      let p=counter(page).get().first()
      set text(size:8.2pt,font:zh-serif)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(1fr,3fr,1fr),
        align(left,if calc.rem(p,2)==0 {str(p)}else{[]}),
        align(center,[地理科学进展]),
        align(right,if calc.rem(p,2)==1 {str(p)}else{[]}))
      v(2pt);line(length:100%,stroke:.5pt)
    })
  set page(..frame,columns:2)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.29pt,lang:"zh",top-edge:10.29pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.46pt,spacing:5.46pt,justify:true)
  show footnote.entry:set text(size:8.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  set footnote(numbering:n=>if n <= 20{numbering("①",n)}else{str(n)})
  set footnote.entry(indent:0pt,clearance:8pt,gap:3pt)
  let notes=if named {
    let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，E-mail：#a.email])
    (
      if has(g("received_date")) or has(g("revised_date")) {
        [(#if has(g("received_date")) {[收稿日期：#g("received_date")]}#if has(g("received_date")) and has(g("revised_date")){[；]}#if has(g("revised_date")) {[修订日期：#g("revised_date")]})]
      }else{none},
      if has(g("funding")) {[基金项目：#g("funding")]}else{none},
      if has(g("funding_en")) {[\[Foundation: #g("funding_en")\]]}else{none},
      if has(g("author_bio")) {[第一作者简介：#g("author_bio")]}else{none},
      if has(g("corresponding_details")) {[\*通信作者简介：#g("corresponding_details")]}
      else if corr.len()>0 {[\*通信作者简介：#corr.join([；])]}else{none},
    ).filter(has)
  }else{()}
  let front=block(width:100%,{
    
    row(meta.title,font:zh-strong,size:20.58pt,pos:center,bold:true,above:10pt,below:9pt)
    if authors.len()>0 {row(names(),font:zh-kai,size:12.7pt,pos:center,below:6pt)}
    if units.len()>0 {row([（#addresses()）],size:8.82pt,pos:center,below:5pt)}
    if has(s("abstract")) {row([#strong[摘　要：]#s("abstract")],size:8.82pt,inset:21pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:8.82pt,inset:21pt)}

  })
  place(top,scope:"parent",float:true,clearance:14pt,front)
  if notes.len()>0 or has(g("doi")) {
    place(bottom,scope:"parent",float:true,clearance:9pt,block(width:100%,{
      line(length:30%,stroke:.45pt)
      for note in notes {row(note,size:8.82pt,above:0pt,below:0pt)}
      if has(g("doi")){row([DOI: #g("doi")],size:8pt,above:0pt,below:0pt)}
    }))
  }
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:8pt,below:6pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show heading.where(level:1):set text(font:zh-serif,size:13.72pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.29pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.29pt,weight:"regular")
  show figure:set block(above:6pt,below:6pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.82pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:8.82pt)
  show table:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  set math.equation(numbering:"(1)",supplement:[式])
  slots.body
  if has(s("appendix")) {render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:8.82pt,leading:5.5pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    let tail=block(width:100%,{
      if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:13.72pt,pos:center,bold:true,above:12pt,below:7pt)}
      if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,size:9.7pt,pos:center)}
      if units.any(u=>enunit(u)!=none) {row([(#addresses(en:true))],font:latin-serif,size:8.2pt,pos:center)}
      if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.29pt,inset:0pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.29pt,inset:0pt)}
    })
    pagebreak(weak:true)
    set page(..frame,columns:1)
    tail
  }
  if has(s("other")) {s("other")}
}
