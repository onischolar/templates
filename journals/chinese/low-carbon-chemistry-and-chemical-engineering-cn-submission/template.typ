#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let people=if meta.is_blind{()}else{meta.authors}
  let raw=people.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let eng(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let numbers(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or eng(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let contact(a)=has(get("corresponding_index")) and str(people.position(x=>x==a)+1)==str(get("corresponding_index"))
  let names(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){
      [#n#if numbers(a,en:en).len()>0{super(numbers(a,en:en).join(","))}#if contact(a){super("*")}]
    }
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or eng(u)!=none).map(((i,u))=>[
    #(i+1). #if en{eng(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:23.5mm,y:30mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let centered(c,size:10.5pt,font:zh-serif,bold:false,pitch:16pt)=if has(c){
    block(width:100%,above:3pt,below:3pt,sticky:true,{
      set text(size:size,font:font,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:false)
      align(center,c)
    })
  }
  let abstract(c,font:zh-serif,size:9pt)=if has(c){
    block(width:100%,above:2.5pt,below:2.5pt,{
      set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:true)
      align(left,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    if has(get("received")) or has(get("revised")){
      notes.push([#if has(get("received")){[收稿日期：#get("received")。]} #if has(get("revised")){[修回日期：#get("revised")。]}])
    }
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_profile")){notes.push([第一作者：#get("author_profile")])}
    if has(get("corresponding")){notes.push([\*通信作者：#get("corresponding")])}
    else{for a in people.filter(a=>contact(a) and has(a.at("email",default:""))){notes.push([\*通信作者：#a.name，#a.email])}}
  }
  let note-body=if notes.len()>0{
    set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    line(length:30%,stroke:.4pt)
    for n in notes{block(width:100%,n)}
  }
  if notes.len()>0{
    context{
      if measure(note-body,width:163mm).height < 130pt{
        place(bottom,float:true,clearance:7pt,note-body)
      }else{note-body}
    }
  }
  centered(meta.title,size:18pt,font:zh-strong,pitch:25pt)
  centered(names(),size:10.5pt,pitch:16pt)
  if has(addresses()){centered([（#addresses()）],size:9pt,pitch:13pt)}
  if has(slot("abstract")){abstract([#strong[摘 要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{abstract([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("classification")) or has(get("document_code")){
    abstract([#if has(get("classification")){[中图分类号：#get("classification")]} #h(1em) #if has(get("document_code")){[文献标志码：#get("document_code")]}])
  }
  centered(get("title_en"),font:latin-serif,size:13pt,bold:true,pitch:19pt)
  centered(names(en:true),font:latin-serif,size:10pt,pitch:15.5pt)
  if has(addresses(en:true)){centered([( #addresses(en:true) )],font:latin-serif,size:9pt,pitch:13.5pt)}
  if has(slot("abstract-en")){abstract([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:9pt)}
  if meta.keywords_en_list.len()>0{abstract([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold",top-edge:14pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold",top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation:set text(size:9pt)
  {
    show heading.where(level:1,numbering:"1.1"):h=>if h.body in ([引言],[前言],[绪论],[Introduction]){
      counter(heading).update(0)
    }else{h}
    slot("body")
  }
  if not meta.is_blind and has(slot("acknowledgements")){abstract([致谢：#slot("acknowledgements")])}
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
  if has(slot("symbols")){heading(numbering:none)[符号说明];slot("symbols")}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    centered([参考文献],size:10.5pt,font:zh-strong)
    render-bib(slot("bibliography"),size:9pt,leading:3.75pt,hanging-indent:1.5em)
  }
}
