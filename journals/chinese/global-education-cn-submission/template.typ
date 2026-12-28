#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(idx)
    if ok(n){[#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(ok).join(if en{", "}else{[ #h(.6em)]})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:185mm,height:260mm,margin:(x:83pt,top:63pt,bottom:76pt),footer:context{align(center,text(font:zh-serif,size:10.5pt,[—#counter(page).display()—]))},footer-descent:10pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.4pt,spacing:5.4pt,justify:true)
  show link:set text(fill:black)
  set heading(numbering:(..ns)=>{
    let vs=ns.pos();let n=vs.last()
    if vs.len()==1{numbering("一",n)+"、"}
    else if vs.len()==2{"（"+numbering("一",n)+"）"}
    else if vs.len()==3{str(n)+"."}else{"（"+str(n)+"）"}
  })
  show heading:h=>context {
    let label=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.depth==1{16pt}else{4pt},below:if h.depth==1{16pt}else{4pt},{
      set par(first-line-indent:0pt,justify:false,leading:5.4pt)
      pad(left:21pt,
      text(font:if h.depth<=2{zh-strong}else{zh-serif},size:if h.depth==1{12pt}else{10.5pt},[#label#h.body]))
    })
  }
  set math.equation(numbering:"(1)")
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6.5pt,below:6.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let star(_)="*"
  set footnote(numbering:n=>str(n - if named and ok(get("funding")){1}else{0}))
  v(63pt)
  row([#meta.title#if named and ok(get("funding")){footnote(numbering:star,get("funding"))}],fs:19.7pt,pitch:26pt,font:zh-strong,at:center,below:16pt)
  row(names(),fs:11.7pt,pitch:18pt,font:zh-strong,at:center,below:30pt)
  if ok(sl("abstract")){row([#text(font:zh-strong)[摘要]#h(1em)#sl("abstract")],fs:8.8pt,pitch:14.4pt,font:zh-kai)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("；")],fs:8.8pt,pitch:14.4pt,font:zh-kai)}
  if named and (ok(get("author_bio")) or units.len()>0){
    row([#text(font:zh-strong)[作者简介]#h(1em)#names() / #addresses()#if ok(get("author_bio")){[；#get("author_bio")]}],fs:8.8pt,pitch:14.4pt,font:zh-kai)
  }
  v(14pt)
  sl("body")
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
    app
  }
  if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,above:20pt,{
      line(length:50%,stroke:.4pt)
      row([参考文献：],fs:8pt,pitch:13.2pt,font:zh-strong)
    })
    render-bib(sl("bibliography"),size:7.8pt,leading:5.3pt)
  }
  if ok(get("title_en")){block(sticky:true,row(get("title_en"),fs:13.2pt,pitch:19pt,font:latin-serif,weight:"bold",at:center,above:30pt,below:16pt))}
  if ok(names(en:true)){row(names(en:true),fs:10.5pt,pitch:16pt,font:latin-serif,at:center)}
  if ok(addresses(en:true)){row(addresses(en:true),fs:8.8pt,pitch:14.1pt,font:latin-serif,at:center,below:16pt)}
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:8.8pt,pitch:14.1pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:8.8pt,pitch:14.1pt,font:latin-serif)}
}
