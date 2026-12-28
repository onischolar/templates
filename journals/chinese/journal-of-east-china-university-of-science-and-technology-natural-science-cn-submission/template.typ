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
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-serif,size:9pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:8pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(if p.above{left}else{center},p.note)
    })}
    if p.above{p.words;caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:51.05pt,right:56.7pt,top:56.7pt,bottom:56.7pt),header-ascent:5pt,header:context {
    set text(font:zh-serif,size:8pt,top-edge:.8em,bottom-edge:.2em)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let p=counter(page).get().first()
    let journal=[华东理工大学学报（自然科学版）]
    let running=if p==1{journal+linebreak()+text(font:latin-serif,size:8pt)[Journal of East China University of Science and Technology]}
      else if calc.rem(p,2)==0{journal}
      else{[#if people.len()>0{[#people.first().name#if people.len()>1{[，等]}：]}#meta.title]}
    grid(columns:(2em,1fr,2em),align:(left,center,right),if p==1 or calc.rem(p,2)==0{str(p)},running,if p>1 and calc.rem(p,2)==1{str(p)})
    v(2pt)
    line(length:100%,stroke:.4pt)
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(15.75pt-size,4pt),spacing:calc.max(15.75pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")){info.push([收稿日期：#f("received")])}
    if has(f("funding")){info.push([#strong[基金项目：] #f("funding")])}
    if has(f("author_bio")){info.push([#strong[作者简介：] #f("author_bio")])}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){info.push([#strong[通信作者：]#contact])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote(numbering:"1")
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  let article=f("article_type")
  if article in ("communication","innovation"){
    row(if article=="communication"{[研究快报]}else{[工艺创新]},font:zh-strong,size:10.5pt,bold:true)
  }
  if has(f("doi")){row([DOI: #f("doi")],font:latin-serif,size:9pt,a:right)}
  row([#meta.title#first-note],size:16pt,font:zh-sans,bold:true,a:center,sticky:true,space:8pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],size:12pt,a:center,sticky:true)}
  row(authorline(),size:12pt,font:zh-kai,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([（#u.join("；")）],size:12pt,font:zh-kai,a:center,sticky:true);v(7pt)}
  if has(s("abstract")){row([#text(font:zh-sans,weight:"bold")[摘　要：] #s("abstract")],size:9pt,font:zh-fangsong)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关 键 词：] #meta.keywords_list.join("；")],size:9pt,font:zh-fangsong)}
  if has(f("clc")) or has(f("document_code")) {
    row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[文献标识码：]#f("document_code")]}],size:9pt)
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{v(9pt)}

  set heading(numbering:"1.1",supplement:[节])
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:1):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and it.body in ([引言],[前言]){
      counter(heading).update(0)
    }else{it}
  }
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:2):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:3):it=>[#h(-21pt)#text(font:zh-serif,size:10.5pt)[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body　]]
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:4):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:4):set block(above:5.25pt,below:5.25pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:latin-serif.slice(0,3)+zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  if has(s("appendix")){render-appendix(oni-run-in-headings(s("appendix"),levels:(3,)))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt,font:zh-kai)}
  row(f("title_en"),font:latin-serif,size:16pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:12pt,bold:false,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    row([(#eu.join("; "))],font:latin-serif,size:12pt,a:center,sticky:true)
  }
  if has(s("abstract-en")){
    context {
      let short = measure(s("abstract-en"),width:150mm).height < 90pt
      row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt,sticky:short and meta.keywords_en_list.len() > 0)
    }
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}

  if has(s("bibliography")){
    v(8pt)
    row([参考文献：],font:zh-sans,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
  if has(s("graphical-abstract")){
    row([图文摘要],font:zh-strong,size:12pt,bold:true,sticky:true)
    set figure(numbering:none)
    s("graphical-abstract")
  }
}
