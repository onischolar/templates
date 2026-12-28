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
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:3pt,align(left,text(size:7.5pt,parts.note)))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{h(1em)})
  let addresses(en:false)={
    let known=units.filter(u=>not en or eng(u)!=none)
    let rows=known.map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{[（#rows.join("；")）]}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:center,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:8pt,below:8pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(4pt,16.4pt-size),spacing:calc.max(4pt,16.4pt-size),justify:a==left)
      align(a,c)
    })
  }
  v(14mm)
  row(meta.title,size:22pt,font:zh-strong,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:22pt,font:zh-strong,sticky:true)}
  row(names(),font:zh-fangsong,size:14pt,sticky:true)
  row(addresses(),size:10pt,sticky:true)
  block(width:100%,inset:(x:8mm),{
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:true)
    if has(s("abstract")){[#strong[摘#h(.5em)要: ]#s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[#strong[关键词: ]#meta.keywords_list.join("; ")];parbreak()}
    if has(p("clc")) or has(p("document_code")){
      [#if has(p("clc")){[#strong[中图分类号: ]#p("clc")]}#if has(p("document_code")){h(2em);[#strong[文献标志码: ]#p("document_code")]}]
    }
  })
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  if not meta.is_blind and (has(p("received")) or has(p("revised")) or has(p("funding")) or has(p("author_bio")) or has(p("correspondence")) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("received")) or has(p("revised")){[#if has(p("received")){[收稿日期: #p("received")]}#if has(p("revised")){h(.5em);[改回日期: #p("revised")]}];linebreak()}
      if has(p("funding")){[项目资助: #p("funding")];linebreak()}
      if has(p("author_bio")){[第一作者简介: #p("author_bio")];linebreak()}
      if has(p("correspondence")) or emails.len()>0{[通信作者简介: #p("correspondence")#if emails.len()>0{h(.5em);emails.join("；")}]}
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10pt,weight:"bold")
  show heading:it=>{
    let intro=it.level==1 and counter(heading).get().first()==1 and it.body in ([引言],[Introduction])
    if intro{block(width:100%,sticky:true,[0#h(.5em)#it.body]);counter(heading).update(0)}
    else{block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}#it.body])}
  }
  set figure(numbering:"1",gap:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(font:latin-serif.slice(0,3)+zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:7.4pt,spacing:7.4pt,justify:false)
  set figure.caption(separator:h(.8em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],a:left)}
  let manual=s("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if has(manual) or refs.len()>0{
    row([参考文献(References):],size:10pt,font:zh-strong,bold:true,a:left)
    if has(manual){render-bib(manual,size:9pt,leading:5pt,entry-spacing:5pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:1em)
    }else{
      let sorted=refs.filter(e=>e.lang=="zh").sorted(key:e=>e.at("order",default:e.index))+refs.filter(e=>e.lang!="zh").sorted(key:e=>e.at("order",default:e.index))
      render-bib(oni-bib-default(mode:"hanging",entries:sorted),size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:1em)
    }
  }
  row(p("title_en"),font:latin-serif,size:16pt,bold:true,sticky:true)
  row(names(en:true),font:latin-serif,size:11pt,bold:true,sticky:true)
  row(emph(addresses(en:true)),font:latin-serif,size:10pt,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9.5pt,a:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9.5pt,a:left)}
  if has(s("appendix")){render-appendix(s("appendix"))}
}
